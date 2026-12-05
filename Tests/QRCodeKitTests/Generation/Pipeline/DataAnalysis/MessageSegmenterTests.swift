//
//  MessageSegmenterTests.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 05.12.2026.
//

import Testing

@testable import QRCodeKit

@Suite
struct MessageSegmenterTests {
    // MARK: - Encoding Mode

    @Test(
        arguments: [
            ("0123456789", .numeric("0123456789")),
            ("HELLO WORLD", .alphanumeric("HELLO WORLD")),
            ("Café", .byte([0x43, 0x61, 0x66, 0xE9])),
            ("日本語", .kanji("日本語")),
        ] as [(String, QRSegment)]
    )
    func usesAutomaticEncodingModeWhenNoneIsRequested(
        message: String,
        expectedSegment: QRSegment
    ) throws {
        let segmentation = try MessageSegmenter.segmentation(for: message, options: QROptions())

        #expect(segmentation.segments == [expectedSegment])
    }

    @Test
    func usesRequestedEncodingMode() throws {
        let options = QROptions(encodingMode: .byte)

        let segmentation = try MessageSegmenter.segmentation(for: "12345", options: options)

        #expect(segmentation.segments == [.byte(Array("12345".utf8))])
    }

    @Test
    func throwsUnsupportedMessageWhenNoModeCanEncodeMessage() {
        #expect(throws: QRCodeError.unsupportedMessage) {
            try MessageSegmenter.segmentation(for: "🙂", options: QROptions())
        }
    }

    @Test
    func throwsWrongEncodingModeWhenRequestedModeCannotEncodeMessage() {
        let options = QROptions(encodingMode: .numeric)

        #expect(throws: QRCodeError.wrongEncodingModeForMessage) {
            try MessageSegmenter.segmentation(for: "ABC", options: options)
        }
    }

    // MARK: - Capacity

    @Test
    func throwsMessageDoesNotFitEncodingModeWhenAutomaticModeFits() {
        let capacity = CharacterCapacityTable.capacity(for: .v40, level: .L, mode: .byte)
        let message = String(repeating: "A", count: capacity + 1)
        let options = QROptions(encodingMode: .byte)

        #expect(throws: QRCodeError.messageDoesNotFitEncodingMode) {
            try MessageSegmenter.segmentation(for: message, options: options)
        }
    }

    @Test
    func throwsMessageIsTooLongWhenAutomaticModeCannotFit() {
        let capacity = CharacterCapacityTable.capacity(for: .v40, level: .L, mode: .alphanumeric)
        let message = String(repeating: "A", count: capacity + 1)

        #expect(throws: QRCodeError.messageIsTooLong) {
            try MessageSegmenter.segmentation(for: message, options: QROptions())
        }
    }

    @Test
    func throwsMessageIsTooLongWhenRequestedModeIsAutomaticMode() {
        let capacity = CharacterCapacityTable.capacity(for: .v40, level: .L, mode: .alphanumeric)
        let message = String(repeating: "A", count: capacity + 1)
        let options = QROptions(encodingMode: .alphanumeric)

        #expect(throws: QRCodeError.messageIsTooLong) {
            try MessageSegmenter.segmentation(for: message, options: options)
        }
    }
}
