//
//  ECIDesignatorTests.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 07.12.2026.
//

import Testing

@testable import QRCodeKit

@Suite
struct ECIDesignatorTests {
    @Test(
        arguments: [
            (3, "0" + "0000011"),
            (26, "0" + "0011010"),
            (127, "0" + "1111111"),
            (128, "10" + "00000010000000"),
            (16383, "10" + "11111111111111"),
            (16384, "110" + "000000100000000000000"),
            (999999, "110" + "011110100001000111111"),
        ] as [(Int, String)]
    )
    func bits(
        assignmentNumber: Int,
        expectedBits: String
    ) {
        #expect(ECIDesignator.bits(for: assignmentNumber).bitString == expectedBits)
    }
}
