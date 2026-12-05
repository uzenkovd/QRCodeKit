//
//  ByteEncoder.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 14.09.2026.
//

/// The encoder of byte mode, which packs each byte into 8 bits.
enum ByteEncoder: ModeEncoder {
    static func canEncode(
        _ bytes: [UInt8]
    ) -> Bool {
        // Byte mode encodes any sequence of bytes
        true
    }

    static func characterCount(
        for bytes: [UInt8]
    ) -> Int {
        bytes.count
    }

    static func bitCount(
        forCharacterCount characterCount: Int
    ) -> Int {
        characterCount * UInt8.bitWidth
    }

    static func encode(
        _ bytes: [UInt8]
    ) -> BitBuffer {
        BitBuffer(bytes)
    }
}
