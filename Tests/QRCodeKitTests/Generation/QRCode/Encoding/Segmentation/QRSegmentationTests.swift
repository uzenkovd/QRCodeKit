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
    private let segmentation = QRSegmentation(
        segments: [
            QRSegment(.numeric("123")),
            QRSegment(.byte([0x61], .latin1)),
        ]
    )

    // MARK: - bitCount(in:)

    @Test
    func bitCountSumsSegments() {
        // (4 + 10 + 10) + (4 + 8 + 8)
        #expect(segmentation.bitCount(in: .v1) == 44)
    }

    // MARK: - append(to:version:)

    @Test
    func appendSegmentsInOrder() {
        var buffer = BitBuffer()
        segmentation.append(to: &buffer, version: .v1)

        let numericBits = "0001" + "0000000011" + "0001111011"
        let byteBits = "0100" + "00000001" + "01100001"

        #expect(buffer.bitString == numericBits + byteBits)
    }
}
