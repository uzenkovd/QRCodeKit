//
//  ECIHeader.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 23.12.2026.
//

/// The header that declares the character set of the segments after it.
struct ECIHeader: Equatable {
    let characterSet: QRCharacterSet
}

// MARK: - Bit Stream

extension ECIHeader {
    /// The number of bits in the header, which is the same in every version.
    var bitCount: Int {
        QREncodingMode.indicatorBitCount + Self.designatorBitCount
    }

    /// The bits of the header: the ECI mode indicator and the ECI designator.
    var bits: BitBuffer {
        let assignmentNumber = characterSet.eciAssignmentNumber

        precondition(
            (0...127).contains(assignmentNumber),
            "ECI assignment number does not fit in a one-codeword designator"
        )

        var buffer = BitBuffer(minimumCapacity: bitCount)

        buffer.append(Self.modeIndicator, bitCount: QREncodingMode.indicatorBitCount)
        buffer.append(UInt32(assignmentNumber), bitCount: Self.designatorBitCount)

        return buffer
    }
}

// MARK: - Mode Indicator and Designator

private extension ECIHeader {
    /// The mode indicator that starts an ECI header.
    static let modeIndicator: UInt32 = 0b0111

    /// The number of bits in the ECI designator, which is one codeword
    /// for assignment numbers up to 127.
    static let designatorBitCount = 8
}
