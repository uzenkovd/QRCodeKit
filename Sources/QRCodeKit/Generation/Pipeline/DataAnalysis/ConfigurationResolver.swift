//
//  ConfigurationResolver.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 12.09.2026.
//

/// The pipeline step that resolves the configuration of a QR code
/// from its segmentation and the requested options, choosing what
/// the options leave unspecified.
enum ConfigurationResolver {
    static func resolve(
        for segmentation: QRSegmentation,
        options: QROptions
    ) throws -> QRConfiguration {
        switch (options.version, options.errorCorrectionLevel) {
        case let (version?, level?):
            let configuration = QRConfiguration(version: version, errorCorrectionLevel: level)

            guard configuration.canFit(segmentation) else {
                throw QRCodeError.messageDoesNotFitQRConfiguration
            }

            return configuration

        case let (nil, level?):
            guard
                let configuration = smallestConfiguration(fitting: segmentation, level: level)
            else {
                throw QRCodeError.messageDoesNotFitErrorCorrectionLevel
            }

            return configuration

        case let (version?, nil):
            guard
                let configuration = strongestConfiguration(fitting: segmentation, version: version)
            else {
                throw QRCodeError.messageDoesNotFitVersion
            }

            return configuration

        case (nil, nil):
            return automaticConfiguration(fitting: segmentation)
        }
    }
}

// MARK: - Version and Error Correction Level

private extension ConfigurationResolver {
    /// Returns the configuration with the smallest version that fits
    /// the segmentation at the given level, or `nil` if no version fits it.
    static func smallestConfiguration(
        fitting segmentation: QRSegmentation,
        level: QRErrorCorrectionLevel
    ) -> QRConfiguration? {
        let candidates = QRVersion.allCases.lazy.map { version in
            QRConfiguration(version: version, errorCorrectionLevel: level)
        }

        return candidates.first { $0.canFit(segmentation) }
    }

    /// Returns the configuration with the strongest level that fits
    /// the segmentation in the given version, or `nil` if no level fits it.
    static func strongestConfiguration(
        fitting segmentation: QRSegmentation,
        version: QRVersion
    ) -> QRConfiguration? {
        let candidates = QRErrorCorrectionLevel.descendingOrder.lazy.map { level in
            QRConfiguration(version: version, errorCorrectionLevel: level)
        }

        return candidates.first { $0.canFit(segmentation) }
    }

    /// Returns the configuration with the smallest version that fits the
    /// segmentation at the default level, or below it if necessary, raised
    /// to the strongest level that still fits that version.
    static func automaticConfiguration(
        fitting segmentation: QRSegmentation
    ) -> QRConfiguration {
        let levelsFromDefault = QRErrorCorrectionLevel.descendingOrder
            .drop(while: { $0 != .default })

        for level in levelsFromDefault {
            let smallest = smallestConfiguration(fitting: segmentation, level: level)

            if let smallest {
                let strongest = strongestConfiguration(
                    fitting: segmentation,
                    version: smallest.version
                )

                return strongest ?? smallest
            }
        }

        // The segmenter guarantees that the segmentation fits the largest configuration
        preconditionFailure("Segmentation exceeds the largest configuration")
    }
}
