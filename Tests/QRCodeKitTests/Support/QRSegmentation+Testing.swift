//
//  QRSegmentation+Testing.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 05.12.2026.
//

@testable import QRCodeKit

extension QRSegmentation {
    /// Creates a segmentation of one segment with the given number
    /// of characters in the given mode.
    init(
        _ mode: QREncodingMode,
        characterCount: Int
    ) {
        let content: QRSegment.Content =
            switch mode {
            case .numeric: .numeric(String(repeating: "1", count: characterCount))
            case .alphanumeric: .alphanumeric(String(repeating: "A", count: characterCount))
            case .byte: .byte([UInt8](repeating: 0x61, count: characterCount), .latin1)
            case .kanji: .kanji(String(repeating: "漢", count: characterCount))
            }

        self.init(segments: [QRSegment(content)])
    }
}
