//
//  MessageSegmenter.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 04.12.2026.
//

/// The pipeline step that divides a message into segments, choosing
/// the encoding mode that the options leave unspecified and the character
/// set of byte mode.
enum MessageSegmenter {
    static func segmentation(
        for message: String,
        options: QROptions
    ) throws -> QRSegmentation {
        let automaticSegmentation = automaticSegmentation(for: message)
        let segmentation: QRSegmentation

        if let mode = options.encodingMode {
            guard let requestedSegmentation = Self.segmentation(for: message, in: mode) else {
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
        for message: String
    ) -> QRSegmentation {
        let segment =
            automaticEncodingModes.lazy
            .compactMap { Self.segment(for: message, in: $0) }
            .first ?? byteSegment(for: message)

        return QRSegmentation(segments: [segment])
    }

    /// Returns the message as one segment in the given mode, or `nil`
    /// if the mode cannot encode the message.
    static func segmentation(
        for message: String,
        in mode: QREncodingMode
    ) -> QRSegmentation? {
        segment(for: message, in: mode).map { QRSegmentation(segments: [$0]) }
    }

    static func segment(
        for message: String,
        in mode: QREncodingMode
    ) -> QRSegment? {
        switch mode {
        case .numeric: NumericEncoder.canEncode(message) ? QRSegment(.numeric(message)) : nil
        case .alphanumeric:
            AlphanumericEncoder.canEncode(message) ? QRSegment(.alphanumeric(message)) : nil
        case .byte: byteSegment(for: message)
        case .kanji: KanjiEncoder.canEncode(message) ? QRSegment(.kanji(message)) : nil
        }
    }
}

// MARK: - Character Set

private extension MessageSegmenter {
    /// Returns the message as bytes in the default character set if it can
    /// represent every character, or in UTF-8 after an ECI header otherwise.
    static func byteSegment(
        for message: String
    ) -> QRSegment {
        if let bytes = QRCharacterSet.default.bytes(for: message) {
            return QRSegment(.byte(bytes))
        }

        // Never nil: UTF-8 represents every character
        let bytes = QRCharacterSet.utf8.bytes(for: message)!

        return QRSegment(.byte(bytes), eci: .utf8)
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
