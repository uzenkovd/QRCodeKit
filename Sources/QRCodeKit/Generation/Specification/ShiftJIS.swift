//
//  ShiftJIS.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 15.12.2026.
//

/// The Shift JIS encoding, which represents the characters of JIS X 0201
/// in one byte and the characters of JIS X 0208 in two.
enum ShiftJIS {
    /// Returns the bytes of the message in Shift JIS, or `nil` if Shift JIS
    /// cannot represent a character unambiguously.
    static func bytes(
        for message: String
    ) -> [UInt8]? {
        var bytes: [UInt8] = []

        for scalar in message.unicodeScalars {
            if let byte = singleByte(for: scalar) {
                bytes.append(byte)
            } else if let code = doubleByteCode(for: scalar) {
                bytes.append(UInt8(code >> 8))
                bytes.append(UInt8(code & 0xFF))
            } else {
                return nil
            }
        }

        return bytes
    }

    /// Returns the double-byte Shift JIS code of the character, or `nil`
    /// if JIS X 0208 does not contain the character.
    static func doubleByteCode(
        for scalar: Unicode.Scalar
    ) -> UInt16? {
        doubleByteCodes[scalar]
    }
}

// MARK: - JIS X 0201

private extension ShiftJIS {
    /// Returns the byte of a character that Shift JIS represents in one byte,
    /// or `nil` for any other character.
    ///
    /// JIS X 0201 assigns bytes 0x5C and 0x7E to `¥` and `‾`, but many decoders
    /// read them as `\` and `~`, so none of these characters gets a byte.
    static func singleByte(
        for scalar: Unicode.Scalar
    ) -> UInt8? {
        switch scalar.value {
        case 0x5C, 0x7E: nil
        case 0x00...0x7F: UInt8(scalar.value)
        case 0xFF61...0xFF9F: UInt8(scalar.value - 0xFF61 + 0xA1)
        default: nil
        }
    }
}

// MARK: - JIS X 0208

private extension ShiftJIS {
    /// Variants of characters in the table that other mappings of JIS X 0208
    /// use for the same positions. Variants in ISO/IEC 8859-1 are left out,
    /// because byte mode encodes them in fewer bits.
    static let variants: [Unicode.Scalar: Unicode.Scalar] = [
        "\u{2016}": "\u{2225}",  // DOUBLE VERTICAL LINE: PARALLEL TO
        "\u{2212}": "\u{FF0D}",  // MINUS SIGN: FULLWIDTH HYPHEN-MINUS
        "\u{301C}": "\u{FF5E}",  // WAVE DASH: FULLWIDTH TILDE
    ]

    /// The double-byte codes of the characters of JIS X 0208 and their variants.
    static let doubleByteCodes: [Unicode.Scalar: UInt16] = {
        var codes: [Unicode.Scalar: UInt16] = [:]

        for (index, scalarValue) in JISX0208.scalarValues.enumerated() where scalarValue != 0 {
            // Never nil: JIS X 0208 contains no surrogate code points
            let scalar = Unicode.Scalar(scalarValue)!

            codes[scalar] = doubleByteCode(forIndex: index)
        }

        for (variant, character) in variants {
            codes[variant] = codes[character]
        }

        return codes
    }()

    /// Returns the double-byte code of the character at the index of the table.
    /// Each lead byte covers two rows of 94 cells.
    static func doubleByteCode(
        forIndex index: Int
    ) -> UInt16 {
        let (lead, trail) = index.quotientAndRemainder(dividingBy: 188)
        let leadByte = lead + (lead < 0x1F ? 0x81 : 0xC1)
        let trailByte = trail + (trail < 0x3F ? 0x40 : 0x41)

        return UInt16(leadByte << 8 | trailByte)
    }
}
