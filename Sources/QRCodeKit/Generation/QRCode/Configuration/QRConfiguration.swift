//
//  QRConfiguration.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 11.09.2026.
//

/// The parameters of the symbol that a QR code is generated with,
/// resolved from its segmentation and the requested ``QROptions``.
struct QRConfiguration: Equatable {
    let version: QRVersion
    let errorCorrectionLevel: QRErrorCorrectionLevel
}

// MARK: - Capacity

extension QRConfiguration {
    /// The configuration with the largest data capacity.
    static let largest = QRConfiguration(version: .max, errorCorrectionLevel: .min)

    /// The number of bits in the data codewords of the symbol.
    var dataBitCapacity: Int {
        errorCorrectionLayout.totalDataCodewordCount * UInt8.bitWidth
    }

    /// Returns a Boolean value indicating whether the segmentation fits
    /// in the data codewords of the symbol.
    func canFit(
        _ segmentation: QRSegmentation
    ) -> Bool {
        segmentation.bitCount(in: version) <= dataBitCapacity
    }
}

// MARK: - Error Correction

extension QRConfiguration {
    /// The division of the symbol's codewords into error correction blocks.
    var errorCorrectionLayout: ErrorCorrectionLayout {
        ErrorCorrectionBlocks.layout(for: version, level: errorCorrectionLevel)
    }
}
