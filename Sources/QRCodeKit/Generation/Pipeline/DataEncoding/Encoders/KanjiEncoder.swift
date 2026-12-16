//
//  KanjiEncoder.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 14.09.2026.
//

/// The encoder of kanji mode, which packs each double-byte Shift JIS
/// character into 13 bits.
enum KanjiEncoder: ModeEncoder {
    static func canEncode(
        _ message: String
    ) -> Bool {
        message.unicodeScalars.allSatisfy { value(for: $0) != nil }
    }

    static func characterCount(
        for message: String
    ) -> Int {
        precondition(
            canEncode(message),
            "Message cannot be encoded in kanji mode"
        )

        return message.unicodeScalars.count
    }

    static func bitCount(
        forCharacterCount characterCount: Int
    ) -> Int {
        characterCount * bitCountPerCharacter
    }

    static func encode(
        _ message: String
    ) -> BitBuffer {
        let characterCount = characterCount(for: message)
        let capacity = bitCount(forCharacterCount: characterCount)

        var buffer = BitBuffer(minimumCapacity: capacity)

        for scalar in message.unicodeScalars {
            // Never nil: characterCount(for:) checks that every character is valid
            let value = value(for: scalar)!

            buffer.append(UInt32(value), bitCount: bitCountPerCharacter)
        }

        return buffer
    }
}

// MARK: - Shift JIS

private extension KanjiEncoder {
    static let bitCountPerCharacter = 13

    /// The ranges of double-byte Shift JIS codes that kanji mode encodes,
    /// each with the offset subtracted from its codes.
    static let codeRanges: [(codes: ClosedRange<UInt16>, offset: UInt16)] = [
        (0x8140...0x9FFC, 0x8140),
        (0xE040...0xEBBF, 0xC140),
    ]

    /// Returns the 13-bit value of the character as defined in ISO/IEC 18004,
    /// or `nil` if the character cannot be encoded in kanji mode.
    static func value(
        for scalar: Unicode.Scalar
    ) -> UInt16? {
        guard
            let code = ShiftJIS.doubleByteCode(for: scalar),
            let range = codeRanges.first(where: { $0.codes.contains(code) })
        else {
            return nil
        }

        let adjustedCode = code - range.offset
        let highByte = adjustedCode >> 8
        let lowByte = adjustedCode & 0xFF

        return highByte * 0xC0 + lowByte
    }
}
