//
//  QRCharacterSetTests.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 29.11.2026.
//

import Testing

@testable import QRCodeKit

@Suite
struct QRCharacterSetTests {
    // MARK: - default

    @Test
    func defaultIsLatin1() {
        #expect(QRCharacterSet.default == .latin1)
    }

    // MARK: - eciAssignmentNumber

    @Test(
        arguments: [
            (.latin1, 3),
            (.shiftJIS, 20),
            (.utf8, 26),
        ] as [(QRCharacterSet, Int)]
    )
    func eciAssignmentNumber(
        characterSet: QRCharacterSet,
        expectedNumber: Int
    ) {
        #expect(characterSet.eciAssignmentNumber == expectedNumber)
    }

    // MARK: - bytes(for:)

    @Test(
        arguments: [
            ("", []),
            ("Café", [0x43, 0x61, 0x66, 0xE9]),
            ("ÿ", [0xFF]),  // last character of ISO/IEC 8859-1
        ] as [(String, [UInt8])]
    )
    func latin1Bytes(
        message: String,
        expectedBytes: [UInt8]
    ) {
        #expect(QRCharacterSet.latin1.bytes(for: message) == expectedBytes)
    }

    @Test(arguments: ["Привет", "€", "🙂"])
    func latin1CannotRepresentOtherCharacters(
        message: String
    ) {
        #expect(QRCharacterSet.latin1.bytes(for: message) == nil)
    }

    @Test
    func shiftJISBytes() {
        #expect(QRCharacterSet.shiftJIS.bytes(for: "東A") == [0x93, 0x8C, 0x41])
    }

    @Test(
        arguments: [
            ("", []),
            ("Café", [0x43, 0x61, 0x66, 0xC3, 0xA9]),
            ("П", [0xD0, 0x9F]),
            ("🙂", [0xF0, 0x9F, 0x99, 0x82]),
        ] as [(String, [UInt8])]
    )
    func utf8Bytes(
        message: String,
        expectedBytes: [UInt8]
    ) {
        #expect(QRCharacterSet.utf8.bytes(for: message) == expectedBytes)
    }
}
