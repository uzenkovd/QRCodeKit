//
//  MessageSegmenter.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 04.12.2026.
//

/// The pipeline step that divides a message into segments, choosing
/// the encoding mode that the options leave unspecified.
enum MessageSegmenter {
    static func segmentation(
        for message: String,
        options: QROptions
    ) throws -> QRSegmentation {
        guard let automaticSegmentation = automaticSegmentation(for: message) else {
            throw QRCodeError.unsupportedMessage
        }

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
    /// The encoding modes in the order they are tried when none is requested.
    static let automaticEncodingModes: [QREncodingMode] = [
        .numeric,
        .alphanumeric,
        .kanji,
        .byte,
    ]

    /// Returns the segmentation in the first automatic encoding mode that
    /// can encode the message, or `nil` if no mode can encode it.
    static func automaticSegmentation(
        for message: String
    ) -> QRSegmentation? {
        automaticEncodingModes.lazy
            .compactMap { segmentation(for: message, in: $0) }
            .first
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
        case .numeric: NumericEncoder.canEncode(message) ? .numeric(message) : nil
        case .alphanumeric: AlphanumericEncoder.canEncode(message) ? .alphanumeric(message) : nil
        case .byte: QRCharacterSet.default.bytes(for: message).map(QRSegment.byte)
        case .kanji: KanjiEncoder.canEncode(message) ? .kanji(message) : nil
        }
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
