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

        #expect(segmentation == QRSegmentation(segments: [expectedSegment]))
    }

    @Test
    func usesRequestedEncodingMode() throws {
        let options = QROptions(encodingMode: .byte)

        let segmentation = try MessageSegmenter.segmentation(for: "12345", options: options)

        #expect(segmentation == QRSegmentation(segments: [.byte(Array("12345".utf8))]))
    }

    @Test
    func throwsWrongEncodingModeWhenRequestedModeCannotEncodeMessage() {
        let options = QROptions(encodingMode: .numeric)

        #expect(throws: QRCodeError.wrongEncodingModeForMessage) {
            try MessageSegmenter.segmentation(for: "ABC", options: options)
        }
    }

    // MARK: - Character Set

    @Test(arguments: ["Привіт", "Café 🙂"])
    func encodesTextOutsideDefaultCharacterSetInUTF8(
        message: String
    ) throws {
        let segmentation = try MessageSegmenter.segmentation(for: message, options: QROptions())

        let expectedSegmentation = QRSegmentation(
            eciHeader: ECIHeader(characterSet: .utf8),
            segments: [.byte(Array(message.utf8))]
        )

        #expect(segmentation == expectedSegmentation)
    }

    @Test
    func encodesJapaneseTextInShiftJISWhenShorterThanUTF8() throws {
        let segmentation = try MessageSegmenter.segmentation(for: "東京 2026", options: QROptions())

        let expectedSegmentation = QRSegmentation(
            eciHeader: ECIHeader(characterSet: .shiftJIS),
            segments: [.byte([0x93, 0x8C, 0x8B, 0x9E, 0x20, 0x32, 0x30, 0x32, 0x36])]
        )

        #expect(segmentation == expectedSegmentation)
    }

    @Test
    func encodesTextInUTF8WhenShiftJISIsNotShorter() throws {
        // Cyrillic letters take two bytes in both character sets
        let options = QROptions(encodingMode: .byte)

        let segmentation = try MessageSegmenter.segmentation(for: "Добро", options: options)

        let expectedSegmentation = QRSegmentation(
            eciHeader: ECIHeader(characterSet: .utf8),
            segments: [.byte(Array("Добро".utf8))]
        )

        #expect(segmentation == expectedSegmentation)
    }

    @Test
    func encodesRequestedByteModeInShiftJISWhenShorter() throws {
        let options = QROptions(encodingMode: .byte)

        let segmentation = try MessageSegmenter.segmentation(for: "日本語", options: options)

        let expectedSegmentation = QRSegmentation(
            eciHeader: ECIHeader(characterSet: .shiftJIS),
            segments: [.byte([0x93, 0xFA, 0x96, 0x7B, 0x8C, 0xEA])]
        )

        #expect(segmentation == expectedSegmentation)
    }

    @Test
    func omitsECIHeaderWhenNotAllowed() throws {
        let options = QROptions(allowsECI: false)

        let segmentation = try MessageSegmenter.segmentation(for: "Привіт", options: options)

        let expectedSegmentation = QRSegmentation(segments: [.byte(Array("Привіт".utf8))])

        #expect(segmentation == expectedSegmentation)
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

    @Test
    func fitsUTF8TextInCapacityLeftAfterECIHeader() {
        // 2952 bytes, the most that fit in 40-L after the header
        let message = String(repeating: "і", count: 1476)

        #expect(throws: Never.self) {
            try MessageSegmenter.segmentation(for: message, options: QROptions())
        }
    }

    @Test
    func throwsMessageIsTooLongWhenECIHeaderLeavesNoRoom() {
        // 2953 bytes, which fit in 40-L only without the header
        let message = String(repeating: "і", count: 1476) + "a"

        #expect(throws: QRCodeError.messageIsTooLong) {
            try MessageSegmenter.segmentation(for: message, options: QROptions())
        }
    }
}
