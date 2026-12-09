//
//  ECIDesignator.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 07.12.2026.
//

/// The ECI designator: an ECI assignment number encoded in one, two
/// or three codewords, depending on its value.
enum ECIDesignator {
    /// Returns the bits of the ECI designator for the assignment number.
    static func bits(
        for assignmentNumber: Int
    ) -> BitBuffer {
        guard
            let form = table.first(where: { $0.numbers.contains(assignmentNumber) })
        else {
            preconditionFailure("ECI assignment number \(assignmentNumber) is out of range")
        }

        var bits = BitBuffer()
        bits.append(form.prefix, bitCount: form.prefixBitCount)
        bits.append(UInt32(assignmentNumber), bitCount: form.numberBitCount)

        return bits
    }
}

// MARK: - Table

private extension ECIDesignator {
    /// A form of the designator: the assignment numbers it encodes, the prefix
    /// that identifies it and the number of bits of the assignment number.
    typealias TableEntry = (
        numbers: ClosedRange<Int>,
        prefix: UInt32,
        prefixBitCount: Int,
        numberBitCount: Int
    )

    static let table: [TableEntry] = [
        (0...127, 0b0, 1, 7),
        (128...16383, 0b10, 2, 14),
        (16384...999999, 0b110, 3, 21),
    ]
}
