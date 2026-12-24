//
//  DataEncoder.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 15.08.2026.
//

/// The pipeline step that encodes the segmentation of a QR code into
/// the data codewords of its symbol, followed by a terminator and padding
/// up to the data capacity.
enum DataEncoder {
    static func encode(
        _ segmentation: QRSegmentation,
        using configuration: QRConfiguration
    ) -> [UInt8] {
        let capacity = configuration.dataBitCapacity

        var buffer = BitBuffer(minimumCapacity: capacity)

        buffer.append(contentsOf: segmentation.bits(in: configuration.version))

        precondition(
            buffer.count <= capacity,
            "Segmentation exceeds the data capacity of the configuration"
        )

        appendTerminator(to: &buffer, capacity: capacity)
        appendPadding(to: &buffer, capacity: capacity)

        return buffer.bytes
    }
}

// MARK: - Terminator and Padding

private extension DataEncoder {
    /// The number of zero bits in the terminator, which is shortened
    /// when the data capacity has less room left.
    static let terminatorBitCount = 4

    /// The pad codewords, which alternate to fill the remaining data capacity.
    static let padCodewords: [UInt8] = [0xEC, 0x11]

    static func appendTerminator(
        to buffer: inout BitBuffer,
        capacity: Int
    ) {
        let remainingBitCount = capacity - buffer.count
        let bitCount = min(terminatorBitCount, remainingBitCount)

        buffer.append(0, bitCount: bitCount)
    }

    /// Appends zero bits up to the next codeword boundary,
    /// then pad codewords up to the data capacity.
    static func appendPadding(
        to buffer: inout BitBuffer,
        capacity: Int
    ) {
        let alignmentBitCount = (8 - buffer.count % 8) % 8

        buffer.append(0, bitCount: alignmentBitCount)

        let remainingBitCount = capacity - buffer.count
        let padCodewordCount = remainingBitCount / 8

        for index in 0..<padCodewordCount {
            buffer.append(padCodewords[index % padCodewords.count])
        }
    }
}
