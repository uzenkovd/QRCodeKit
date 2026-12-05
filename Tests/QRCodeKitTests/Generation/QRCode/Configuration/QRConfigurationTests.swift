//
//  QRConfigurationTests.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 24.11.2026.
//

import Testing

@testable import QRCodeKit

@Suite
struct QRConfigurationTests {
    // MARK: - largest

    @Test
    func largestHasLargestDataCapacity() {
        let capacities = QRVersion.allCases.flatMap { version in
            QRErrorCorrectionLevel.allCases.map { level in
                QRConfiguration(version, level).dataBitCapacity
            }
        }

        #expect(QRConfiguration.largest.dataBitCapacity == capacities.max())
    }

    // MARK: - dataBitCapacity

    @Test(
        arguments: [
            (.v1, .Q, 13),
            (.v40, .L, 2956),
        ] as [(QRVersion, QRErrorCorrectionLevel, Int)]
    )
    func dataBitCapacityCountsBitsOfDataCodewords(
        version: QRVersion,
        level: QRErrorCorrectionLevel,
        dataCodewordCount: Int
    ) {
        let configuration = QRConfiguration(version, level)

        #expect(configuration.dataBitCapacity == dataCodewordCount * 8)
    }

    // MARK: - canFit(_:)

    @Test(arguments: QRVersion.allCases, QRErrorCorrectionLevel.allCases)
    func canFitMatchesCharacterCapacityTable(
        version: QRVersion,
        level: QRErrorCorrectionLevel
    ) {
        let configuration = QRConfiguration(version, level)

        for mode in QREncodingMode.allCases {
            let capacity = CharacterCapacityTable.capacity(for: version, level: level, mode: mode)

            #expect(configuration.canFit(QRSegmentation(mode, characterCount: capacity)))
            #expect(!configuration.canFit(QRSegmentation(mode, characterCount: capacity + 1)))
        }
    }
}
