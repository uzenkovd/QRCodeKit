//
//  MessageSegmenter.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 04.12.2026.
//

/// The pipeline step that divides a message into segments, choosing
/// the encoding mode that the options leave unspecified, the character set
/// of byte mode and whether an ECI header declares it.
enum MessageSegmenter {
    static func segmentation(
        for message: String,
        options: QROptions
    ) throws -> QRSegmentation {
        let automaticSegmentation = automaticSegmentation(
            for: message,
            allowsECI: options.allowsECI
        )
        let segmentation: QRSegmentation

        if let mode = options.encodingMode {
            let requestedSegmentation = Self.segmentation(
                for: message,
                in: mode,
                allowsECI: options.allowsECI
            )

            guard let requestedSegmentation else {
                throw QRCodeError.wrongEncodingModeForMessage
            }

            segmentation = requestedSegmentation
        } else {
            segmentation = automaticSegmentation
        }

        guard QRConfiguration.largest.canFit(segmentation) else {
            throw lengthError(automaticSegmentation: automaticSegmentation)
        }

        return segmentation
    }
}

// MARK: - Encoding Mode

private extension MessageSegmenter {
    /// The encoding modes that are tried in order before byte mode,
    /// which can encode any message.
    static let automaticEncodingModes: [QREncodingMode] = [
        .numeric,
        .alphanumeric,
        .kanji,
    ]

    /// Returns the message as one segment in the first automatic encoding
    /// mode that can encode it, or in byte mode if none can.
    static func automaticSegmentation(
        for message: String,
        allowsECI: Bool
    ) -> QRSegmentation {
        let segment =
            automaticEncodingModes.lazy
            .compactMap { Self.segment(for: message, in: $0, allowsECI: allowsECI) }
            .first ?? byteSegment(for: message, allowsECI: allowsECI)

        return QRSegmentation(segments: [segment])
    }

    /// Returns the message as one segment in the given mode, or `nil`
    /// if the mode cannot encode the message.
    static func segmentation(
        for message: String,
        in mode: QREncodingMode,
        allowsECI: Bool
    ) -> QRSegmentation? {
        segment(for: message, in: mode, allowsECI: allowsECI).map {
            QRSegmentation(segments: [$0])
        }
    }

    static func segment(
        for message: String,
        in mode: QREncodingMode,
        allowsECI: Bool
    ) -> QRSegment? {
        switch mode {
        case .numeric: NumericEncoder.canEncode(message) ? QRSegment(.numeric(message)) : nil
        case .alphanumeric:
            AlphanumericEncoder.canEncode(message) ? QRSegment(.alphanumeric(message)) : nil
        case .byte: byteSegment(for: message, allowsECI: allowsECI)
        case .kanji: KanjiEncoder.canEncode(message) ? QRSegment(.kanji(message)) : nil
        }
    }
}

// MARK: - Character Set

private extension MessageSegmenter {
    /// Returns the message as bytes in the default character set if it can
    /// represent every character, or otherwise in Shift JIS or UTF-8,
    /// declared with an ECI header if `allowsECI` is `true`.
    static func byteSegment(
        for message: String,
        allowsECI: Bool
    ) -> QRSegment {
        if let bytes = QRCharacterSet.default.bytes(for: message) {
            return QRSegment(.byte(bytes, .default))
        }

        let (bytes, characterSet) = shiftJISOrUTF8Bytes(for: message)

        return QRSegment(.byte(bytes, characterSet), eci: allowsECI ? characterSet : nil)
    }

    /// Returns the message in Shift JIS if it takes fewer bytes than in UTF-8,
    /// and in UTF-8 otherwise, since every decoder reads UTF-8.
    static func shiftJISOrUTF8Bytes(
        for message: String
    ) -> (bytes: [UInt8], characterSet: QRCharacterSet) {
        // Never nil: UTF-8 represents every character
        let utf8Bytes = QRCharacterSet.utf8.bytes(for: message)!

        guard
            let shiftJISBytes = QRCharacterSet.shiftJIS.bytes(for: message),
            shiftJISBytes.count < utf8Bytes.count
        else {
            return (utf8Bytes, .utf8)
        }

        return (shiftJISBytes, .shiftJIS)
    }
}

// MARK: - Capacity

private extension MessageSegmenter {
    /// Returns the error for a segmentation that does not fit within
    /// the largest configuration, depending on whether the automatic
    /// segmentation fits.
    static func lengthError(
        automaticSegmentation: QRSegmentation
    ) -> QRCodeError {
        if QRConfiguration.largest.canFit(automaticSegmentation) {
            return .messageDoesNotFitEncodingMode
        }

        return .messageIsTooLong
    }
}
