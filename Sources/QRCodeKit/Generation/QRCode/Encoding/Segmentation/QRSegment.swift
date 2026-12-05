//
//  QRSegment.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 03.12.2026.
//

/// A part of the data bit stream that is encoded in one encoding mode.
enum QRSegment: Equatable {
    /// Digits 0–9.
    case numeric(String)

    /// Characters of alphanumeric mode.
    case alphanumeric(String)

    /// Bytes of characters in a character set.
    case byte([UInt8])

    /// Double-byte Shift JIS characters.
    case kanji(String)
}

// MARK: - Encoding

extension QRSegment {
    var encodingMode: QREncodingMode {
        switch self {
        case .numeric: .numeric
        case .alphanumeric: .alphanumeric
        case .byte: .byte
        case .kanji: .kanji
        }
    }

    /// The value of the character count indicator.
    var characterCount: Int {
        switch self {
        case .numeric(let text): NumericEncoder.characterCount(for: text)
        case .alphanumeric(let text): AlphanumericEncoder.characterCount(for: text)
        case .byte(let bytes): ByteEncoder.characterCount(for: bytes)
        case .kanji(let text): KanjiEncoder.characterCount(for: text)
        }
    }

    /// Returns the number of bits in the segment in a symbol
    /// of the given version.
    func bitCount(
        in version: QRVersion
    ) -> Int {
        QREncodingMode.indicatorBitCount
            + characterCountIndicatorBitCount(in: version)
            + dataBitCount
    }

    /// Appends the mode indicator, the character count indicator
    /// and the data bits of the segment.
    func append(
        to buffer: inout BitBuffer,
        version: QRVersion
    ) {
        buffer.append(encodingMode.indicator, bitCount: QREncodingMode.indicatorBitCount)
        buffer.append(
            UInt32(characterCount),
            bitCount: characterCountIndicatorBitCount(in: version)
        )
        buffer.append(contentsOf: dataBits)
    }
}

private extension QRSegment {
    func characterCountIndicatorBitCount(
        in version: QRVersion
    ) -> Int {
        CharacterCountIndicator.bitCount(for: version, mode: encodingMode)
    }

    var dataBitCount: Int {
        switch self {
        case .numeric: NumericEncoder.bitCount(forCharacterCount: characterCount)
        case .alphanumeric: AlphanumericEncoder.bitCount(forCharacterCount: characterCount)
        case .byte: ByteEncoder.bitCount(forCharacterCount: characterCount)
        case .kanji: KanjiEncoder.bitCount(forCharacterCount: characterCount)
        }
    }

    var dataBits: BitBuffer {
        switch self {
        case .numeric(let text): NumericEncoder.encode(text)
        case .alphanumeric(let text): AlphanumericEncoder.encode(text)
        case .byte(let bytes): ByteEncoder.encode(bytes)
        case .kanji(let text): KanjiEncoder.encode(text)
        }
    }
}
