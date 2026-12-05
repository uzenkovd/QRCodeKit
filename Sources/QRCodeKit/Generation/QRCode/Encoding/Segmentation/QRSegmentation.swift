//
//  QRSegmentation.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 03.12.2026.
//

/// The division of a message into segments, in the order
/// in which they appear in the data bit stream.
struct QRSegmentation: Equatable {
    let segments: [QRSegment]
}

// MARK: - Bit Stream

extension QRSegmentation {
    /// Returns the number of bits in the segments in a symbol
    /// of the given version.
    func bitCount(
        in version: QRVersion
    ) -> Int {
        segments.reduce(0) { total, segment in
            total + segment.bitCount(in: version)
        }
    }

    /// Appends the segments in order.
    func append(
        to buffer: inout BitBuffer,
        version: QRVersion
    ) {
        for segment in segments {
            segment.append(to: &buffer, version: version)
        }
    }
}
