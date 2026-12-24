//
//  QRSegmentationTests.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 05.12.2026.
//

import Testing

@testable import QRCodeKit

@Suite
struct QRSegmentationTests {
    private let segments: [QRSegment] = [.numeric("123"), .byte([0x61])]

    // MARK: - bitCount(in:)

    @Test
    func bitCountSumsSegments() {
        let segmentation = QRSegmentation(segments: segments)

        // (4 + 10 + 10) + (4 + 8 + 8)
        #expect(segmentation.bitCount(in: .v1) == 44)
    }

    @Test
    func bitCountIncludesECIHeader() {
        let segmentation = QRSegmentation(
            eciHeader: ECIHeader(characterSet: .utf8),
            segments: segments
        )

        // (4 + 8) + (4 + 10 + 10) + (4 + 8 + 8)
        #expect(segmentation.bitCount(in: .v1) == 56)
    }

    // MARK: - bits(in:)

    @Test
    func bitsAreSegmentsInOrder() {
        let segmentation = QRSegmentation(segments: segments)

        let numericBits = "0001" + "0000000011" + "0001111011"
        let byteBits = "0100" + "00000001" + "01100001"

        #expect(segmentation.bits(in: .v1).bitString == numericBits + byteBits)
    }

    @Test
    func bitsStartWithECIHeader() {
        let segmentation = QRSegmentation(
            eciHeader: ECIHeader(characterSet: .utf8),
            segments: segments
        )

        let headerBits = "0111" + "00011010"
        let numericBits = "0001" + "0000000011" + "0001111011"
        let byteBits = "0100" + "00000001" + "01100001"

        #expect(segmentation.bits(in: .v1).bitString == headerBits + numericBits + byteBits)
    }
}
