//
//  DataEncoderTests.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 20.08.2026.
//

import Testing

@testable import QRCodeKit

@Suite
struct DataEncoderTests {
    // MARK: - Standard Example

    @Test
    func encodeAnnexIExample() {
        let segmentation = QRSegmentation(segments: [QRSegment(.numeric(AnnexIExample.message))])
        let configuration = QRConfiguration(
            AnnexIExample.version,
            AnnexIExample.errorCorrectionLevel
        )

        let codewords = DataEncoder.encode(segmentation, using: configuration)

        #expect(codewords == AnnexIExample.dataCodewords)
    }

    // MARK: - Terminator and Padding

    @Test
    func appendTerminatorAlignmentAndPadCodewords() {
        let segmentation = QRSegmentation(segments: [QRSegment(.numeric("1"))])

        let codewords = DataEncoder.encode(segmentation, using: QRConfiguration(.v1, .H))

        #expect(codewords.prefix(3).bitString == "0001" + "0000000001" + "0001" + "0000" + "00")
        #expect(codewords.dropFirst(3) == [0xEC, 0x11, 0xEC, 0x11, 0xEC, 0x11])
    }

    @Test
    func shortenTerminatorAtEndOfCapacity() {
        let message = "ABCDEFGHIJKLMNOP"  // 101 of the 104 data bits of 1-Q
        let segmentation = QRSegmentation(segments: [QRSegment(.alphanumeric(message))])
        let dataBits = AlphanumericEncoder.encode(message).bitString

        let codewords = DataEncoder.encode(segmentation, using: QRConfiguration(.v1, .Q))

        #expect(codewords.bitString == "0010" + "000010000" + dataBits + "000")
    }

    @Test
    func omitTerminatorAtExactCapacity() {
        let message = "1234567890123456789012345678901234"  // all 128 data bits of 1-M
        let segmentation = QRSegmentation(segments: [QRSegment(.numeric(message))])
        let dataBits = NumericEncoder.encode(message).bitString

        let codewords = DataEncoder.encode(segmentation, using: QRConfiguration(.v1, .M))

        #expect(codewords.bitString == "0001" + "0000100010" + dataBits)
    }
}
