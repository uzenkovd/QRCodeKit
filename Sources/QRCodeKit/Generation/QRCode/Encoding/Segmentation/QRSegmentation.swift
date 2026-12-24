//
//  QRSegmentation.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 03.12.2026.
//

/// The division of a message into segments, in the order
/// in which they appear in the data bit stream.
struct QRSegmentation: Equatable {
    /// The header that declares the character set of all segments,
    /// or `nil` if the character set is not declared.
    let eciHeader: ECIHeader?

    let segments: [QRSegment]

    init(
        eciHeader: ECIHeader? = nil,
        segments: [QRSegment]
    ) {
        self.eciHeader = eciHeader
        self.segments = segments
    }
}

// MARK: - Bit Stream

extension QRSegmentation {
    /// Returns the number of bits in the ECI header, if there is one,
    /// and the segments in a symbol of the given version.
    func bitCount(
        in version: QRVersion
    ) -> Int {
        segments.reduce(eciHeader?.bitCount ?? 0) { total, segment in
            total + segment.bitCount(in: version)
        }
    }

    /// Returns the bits of the ECI header, if there is one, and the segments
    /// in order, in a symbol of the given version.
    func bits(
        in version: QRVersion
    ) -> BitBuffer {
        var buffer = BitBuffer(minimumCapacity: bitCount(in: version))

        if let eciHeader {
            buffer.append(contentsOf: eciHeader.bits)
        }

        for segment in segments {
            buffer.append(contentsOf: segment.bits(in: version))
        }

        return buffer
    }
}
