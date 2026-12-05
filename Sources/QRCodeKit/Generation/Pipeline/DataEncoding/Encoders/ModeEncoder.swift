//
//  ModeEncoder.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 23.11.2026.
//

/// A type that packs the input of one encoding mode into data bits:
/// the part of a segment after the mode indicator and the character count
/// indicator.
protocol ModeEncoder {
    /// The data that the mode encodes: text, or bytes in byte mode.
    associatedtype Input

    /// Returns a Boolean value indicating whether the mode can encode
    /// the input.
    static func canEncode(_ input: Input) -> Bool

    /// Returns the value of the character count indicator for an encodable
    /// input. Depending on the mode, it counts characters, bytes
    /// or double-byte characters.
    static func characterCount(for input: Input) -> Int

    /// Returns the number of data bits for the given number of characters.
    static func bitCount(forCharacterCount characterCount: Int) -> Int

    /// Returns the data bits of an encodable input.
    static func encode(_ input: Input) -> BitBuffer
}
