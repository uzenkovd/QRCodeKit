//
//  ShiftJISTests.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 15.12.2026.
//

import Testing

@testable import QRCodeKit

@Suite
struct ShiftJISTests {
    // MARK: - doubleByteCode(for:)

    @Test(
        arguments: [
            ("\u{3000}", 0x8140),  // first position of the table
            ("×", 0x817E),  // last trail byte before 0x7F
            ("÷", 0x8180),  // first trail byte after 0x7F
            ("滌", 0x9FFC),  // last lead byte before 0xA0–0xDF
            ("漾", 0xE040),  // first lead byte after 0xA0–0xDF
            ("熙", 0xEAA4),  // last character of JIS X 0208
        ] as [(Unicode.Scalar, UInt16)]
    )
    func doubleByteCodeOfCharacterInTable(
        scalar: Unicode.Scalar,
        expectedCode: UInt16
    ) {
        #expect(ShiftJIS.doubleByteCode(for: scalar) == expectedCode)
    }

    @Test(
        arguments: [
            ("‖", "∥"),
            ("−", "－"),
            ("〜", "～"),
        ] as [(Unicode.Scalar, Unicode.Scalar)]
    )
    func variantHasCodeOfCharacterInTable(
        variant: Unicode.Scalar,
        character: Unicode.Scalar
    ) {
        let code = ShiftJIS.doubleByteCode(for: character)

        #expect(code != nil)
        #expect(ShiftJIS.doubleByteCode(for: variant) == code)
    }

    @Test(arguments: ["①", "\\", "A", "¢", "🙂"] as [Unicode.Scalar])
    func noDoubleByteCodeForCharacterOutsideJISX0208(
        scalar: Unicode.Scalar
    ) {
        #expect(ShiftJIS.doubleByteCode(for: scalar) == nil)
    }
}
