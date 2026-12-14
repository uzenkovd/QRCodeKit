//
//  QRSegment.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 03.12.2026.
//

/// A part of the data bit stream that is encoded in one encoding mode,
/// optionally preceded by an ECI header.
struct QRSegment: Equatable {
    let content: Content

    /// The character set that an ECI header before the segment puts
    /// in effect from that point on, or `nil` if the segment has no ECI header.
    let eci: QRCharacterSet?

    init(
        _ content: Content,
        eci: QRCharacterSet? = nil
    ) {
        self.content = content
        self.eci = eci
    }
}

// MARK: - Content

extension QRSegment {
    /// The characters or bytes of a segment in its encoding mode.
    enum Content: Equatable {
        /// Digits 0–9.
        case numeric(String)

        /// Characters of alphanumeric mode.
        case alphanumeric(String)

        /// Bytes that represent characters in the given character set.
        case byte([UInt8], QRCharacterSet)

        /// Double-byte Shift JIS characters.
        case kanji(String)
    }
}

// MARK: - Encoding

extension QRSegment {
    var encodingMode: QREncodingMode {
        switch content {
        case .numeric: .numeric
        case .alphanumeric: .alphanumeric
        case .byte: .byte
        case .kanji: .kanji
        }
    }

    /// The value of the character count indicator.
    var characterCount: Int {
        switch content {
        case .numeric(let text): NumericEncoder.characterCount(for: text)
        case .alphanumeric(let text): AlphanumericEncoder.characterCount(for: text)
        case .byte(let bytes, _): ByteEncoder.characterCount(for: bytes)
        case .kanji(let text): KanjiEncoder.characterCount(for: text)
        }
    }

    /// Returns the number of bits in the segment, including its ECI header
    /// if it has one, in a symbol of the given version.
    func bitCount(
        in version: QRVersion
    ) -> Int {
        eciHeader.count
            + QREncodingMode.indicatorBitCount
            + characterCountIndicatorBitCount(in: version)
            + dataBitCount
    }

    /// Appends the segment: its ECI header if it has one, the mode
    /// indicator, the character count indicator and the data bits.
    func append(
        to buffer: inout BitBuffer,
        version: QRVersion
    ) {
        buffer.append(contentsOf: eciHeader)
        buffer.append(encodingMode.indicator, bitCount: QREncodingMode.indicatorBitCount)
        buffer.append(
            UInt32(characterCount),
            bitCount: characterCountIndicatorBitCount(in: version)
        )
        buffer.append(contentsOf: dataBits)
    }
}

// MARK: - ECI Header

private extension QRSegment {
    /// The mode indicator that starts an ECI header.
    static let eciModeIndicator: UInt32 = 0b0111

    /// The ECI mode indicator followed by the ECI designator,
    /// or no bits if the segment has no ECI header.
    var eciHeader: BitBuffer {
        var header = BitBuffer()

        if let eci {
            header.append(Self.eciModeIndicator, bitCount: QREncodingMode.indicatorBitCount)
            header.append(contentsOf: ECIDesignator.bits(for: eci.eciAssignmentNumber))
        }

        return header
    }
}

// MARK: - Data

private extension QRSegment {
    var dataBitCount: Int {
        switch content {
        case .numeric: NumericEncoder.bitCount(forCharacterCount: characterCount)
        case .alphanumeric: AlphanumericEncoder.bitCount(forCharacterCount: characterCount)
        case .byte: ByteEncoder.bitCount(forCharacterCount: characterCount)
        case .kanji: KanjiEncoder.bitCount(forCharacterCount: characterCount)
        }
    }

    var dataBits: BitBuffer {
        switch content {
        case .numeric(let text): NumericEncoder.encode(text)
        case .alphanumeric(let text): AlphanumericEncoder.encode(text)
        case .byte(let bytes, _): ByteEncoder.encode(bytes)
        case .kanji(let text): KanjiEncoder.encode(text)
        }
    }

    func characterCountIndicatorBitCount(
        in version: QRVersion
    ) -> Int {
        CharacterCountIndicator.bitCount(for: version, mode: encodingMode)
    }
}
