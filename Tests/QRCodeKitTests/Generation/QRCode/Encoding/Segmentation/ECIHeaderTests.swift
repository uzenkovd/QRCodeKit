//
//  ECIHeaderTests.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 24.12.2026.
//

import Testing

@testable import QRCodeKit

@Suite
struct ECIHeaderTests {
    @Test(
        arguments: [
            (.latin1, "0111" + "00000011"),
            (.shiftJIS, "0111" + "00010100"),
            (.utf8, "0111" + "00011010"),
        ] as [(QRCharacterSet, String)]
    )
    func bitsAreModeIndicatorAndDesignator(
        characterSet: QRCharacterSet,
        expectedBits: String
    ) {
        let header = ECIHeader(characterSet: characterSet)

        #expect(header.bits.bitString == expectedBits)
    }

    @Test
    func bitCountMatchesBits() {
        let header = ECIHeader(characterSet: .utf8)

        #expect(header.bitCount == header.bits.count)
    }
}
