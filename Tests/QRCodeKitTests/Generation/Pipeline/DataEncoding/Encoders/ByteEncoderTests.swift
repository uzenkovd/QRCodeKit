//
//  ByteEncoderTests.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 15.09.2026.
//

import Testing

@testable import QRCodeKit

@Suite
struct ByteEncoderTests {
    // MARK: - canEncode(_:)

    @Test(
        arguments: [
            [],
            [0x00],
            [0x61, 0xFF],
        ] as [[UInt8]]
    )
    func canEncodeAnyBytes(
        bytes: [UInt8]
    ) {
        #expect(ByteEncoder.canEncode(bytes))
    }

    // MARK: - characterCount(for:)

    @Test(
        arguments: [
            [],
            [0x61],
            [0x0D, 0x0A],
        ] as [[UInt8]]
    )
    func characterCountIsByteCount(
        bytes: [UInt8]
    ) {
        #expect(ByteEncoder.characterCount(for: bytes) == bytes.count)
    }

    // MARK: - bitCount(forCharacterCount:)

    @Test(arguments: 0...3)
    func bitCountMatchesEncodedBitCount(
        characterCount: Int
    ) {
        let bytes = [UInt8](repeating: 0x61, count: characterCount)
        let encodedBitCount = ByteEncoder.encode(bytes).count

        #expect(ByteEncoder.bitCount(forCharacterCount: characterCount) == encodedBitCount)
    }

    // MARK: - encode(_:)

    @Test(
        arguments: [
            ([], ""),
            ([0x61], "01100001"),
            ([0x0D, 0x0A], "00001101" + "00001010"),
        ] as [([UInt8], String)]
    )
    func encodeEachByteInEightBits(
        bytes: [UInt8],
        expectedBits: String
    ) {
        #expect(ByteEncoder.encode(bytes).bitString == expectedBits)
    }
}
