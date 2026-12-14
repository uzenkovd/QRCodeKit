//
//  QRSegmentTests.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 05.12.2026.
//

import Testing

@testable import QRCodeKit

@Suite
struct QRSegmentTests {
    // MARK: - encodingMode

    @Test(
        arguments: [
            (.numeric("1"), .numeric),
            (.alphanumeric("A"), .alphanumeric),
            (.byte([0x61], .latin1), .byte),
            (.kanji("漢"), .kanji),
        ] as [(QRSegment.Content, QREncodingMode)]
    )
    func encodingModeMatchesContent(
        content: QRSegment.Content,
        expectedMode: QREncodingMode
    ) {
        #expect(QRSegment(content).encodingMode == expectedMode)
    }

    // MARK: - characterCount

    @Test(
        arguments: [
            (.numeric("123"), 3),
            (.alphanumeric("AB"), 2),
            (.byte([0x0D, 0x0A], .latin1), 2),
            (.kanji("漢字"), 2),
        ] as [(QRSegment.Content, Int)]
    )
    func characterCountCountsCharactersOrBytes(
        content: QRSegment.Content,
        expectedCount: Int
    ) {
        #expect(QRSegment(content).characterCount == expectedCount)
    }

    // MARK: - bitCount(in:)

    @Test(arguments: [QRVersion.v1, .v10, .v27])
    func bitCountMatchesAppendedBitCount(
        version: QRVersion
    ) {
        let segments = [
            QRSegment(.numeric("12345")),
            QRSegment(.alphanumeric("AB")),
            QRSegment(.byte([0x61], .latin1)),
            QRSegment(.kanji("漢")),
            QRSegment(.byte([0x61], .utf8), eci: .utf8),
        ]

        for segment in segments {
            var buffer = BitBuffer()
            segment.append(to: &buffer, version: version)

            #expect(segment.bitCount(in: version) == buffer.count)
        }
    }

    // MARK: - append(to:version:)

    @Test(
        arguments: [
            (.numeric("1"), "0001" + "0000000001" + "0001"),
            (.alphanumeric("A"), "0010" + "000000001" + "001010"),
            (.byte([0x61], .latin1), "0100" + "00000001" + "01100001"),
            (.kanji("漢"), "1000" + "00000001" + "0011100111111"),
        ] as [(QRSegment.Content, String)]
    )
    func appendModeIndicatorCharacterCountIndicatorAndData(
        content: QRSegment.Content,
        expectedBits: String
    ) {
        var buffer = BitBuffer()
        QRSegment(content).append(to: &buffer, version: .v1)

        #expect(buffer.bitString == expectedBits)
    }

    @Test
    func appendECIHeaderBeforeModeIndicator() {
        var buffer = BitBuffer()
        QRSegment(.byte([0x61], .utf8), eci: .utf8).append(to: &buffer, version: .v1)

        #expect(buffer.bitString == "0111" + "00011010" + "0100" + "00000001" + "01100001")
    }

    @Test
    func appendECIHeaderBeforeAnyEncodingMode() {
        var buffer = BitBuffer()
        QRSegment(.numeric("1"), eci: .utf8).append(to: &buffer, version: .v1)

        #expect(buffer.bitString == "0111" + "00011010" + "0001" + "0000000001" + "0001")
    }

    @Test
    func appendNoECIHeaderForUndeclaredCharacterSet() {
        var buffer = BitBuffer()
        QRSegment(.byte([0x61], .utf8)).append(to: &buffer, version: .v1)

        #expect(buffer.bitString == "0100" + "00000001" + "01100001")
    }

    @Test(
        arguments: [
            (.v9, "0100" + "00000001"),
            (.v10, "0100" + "0000000000000001"),
        ] as [(QRVersion, String)]
    )
    func characterCountIndicatorWidensWithVersion(
        version: QRVersion,
        expectedIndicators: String
    ) {
        var buffer = BitBuffer()
        QRSegment(.byte([0x61], .latin1)).append(to: &buffer, version: version)

        #expect(buffer.bitString.hasPrefix(expectedIndicators))
    }
}
