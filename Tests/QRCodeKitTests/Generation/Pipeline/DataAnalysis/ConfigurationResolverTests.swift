//
//  ConfigurationResolverTests.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 13.09.2026.
//

import Testing

@testable import QRCodeKit

@Suite
struct ConfigurationResolverTests {
    // MARK: - Requested Version and Error Correction Level

    @Test
    func usesRequestedVersionAndLevel() throws {
        let segmentation = QRSegmentation(.alphanumeric, characterCount: 10)
        let options = QROptions(version: .v2, errorCorrectionLevel: .M)

        let configuration = try ConfigurationResolver.resolve(for: segmentation, options: options)

        #expect(configuration == QRConfiguration(.v2, .M))
    }

    @Test
    func throwsMessageDoesNotFitQRConfigurationWhenRequestedOneCannotFit() {
        let capacity = CharacterCapacityTable.capacity(for: .v1, level: .M, mode: .alphanumeric)
        let segmentation = QRSegmentation(.alphanumeric, characterCount: capacity + 1)
        let options = QROptions(version: .v1, errorCorrectionLevel: .M)

        #expect(throws: QRCodeError.messageDoesNotFitQRConfiguration) {
            try ConfigurationResolver.resolve(for: segmentation, options: options)
        }
    }

    @Test
    func usesSmallestVersionForRequestedLevel() throws {
        let capacity = CharacterCapacityTable.capacity(for: .v1, level: .M, mode: .alphanumeric)
        let segmentation = QRSegmentation(.alphanumeric, characterCount: capacity + 1)
        let options = QROptions(errorCorrectionLevel: .M)

        let configuration = try ConfigurationResolver.resolve(for: segmentation, options: options)

        #expect(configuration == QRConfiguration(.v2, .M))
    }

    @Test
    func throwsMessageDoesNotFitErrorCorrectionLevelWhenNoVersionCanFit() {
        let capacity = CharacterCapacityTable.capacity(for: .v40, level: .Q, mode: .alphanumeric)
        let segmentation = QRSegmentation(.alphanumeric, characterCount: capacity + 1)
        let options = QROptions(errorCorrectionLevel: .Q)

        #expect(throws: QRCodeError.messageDoesNotFitErrorCorrectionLevel) {
            try ConfigurationResolver.resolve(for: segmentation, options: options)
        }
    }

    @Test
    func usesStrongestLevelForRequestedVersion() throws {
        let capacity = CharacterCapacityTable.capacity(for: .v1, level: .H, mode: .alphanumeric)
        let segmentation = QRSegmentation(.alphanumeric, characterCount: capacity + 1)
        let options = QROptions(version: .v1)

        let configuration = try ConfigurationResolver.resolve(for: segmentation, options: options)

        #expect(configuration == QRConfiguration(.v1, .Q))
    }

    @Test
    func throwsMessageDoesNotFitVersionWhenNoLevelCanFit() {
        let capacity = CharacterCapacityTable.capacity(for: .v1, level: .L, mode: .alphanumeric)
        let segmentation = QRSegmentation(.alphanumeric, characterCount: capacity + 1)
        let options = QROptions(version: .v1)

        #expect(throws: QRCodeError.messageDoesNotFitVersion) {
            try ConfigurationResolver.resolve(for: segmentation, options: options)
        }
    }

    // MARK: - Automatic Version and Error Correction Level

    @Test
    func raisesLevelWithinSmallestVersion() throws {
        let capacity = CharacterCapacityTable.capacity(for: .v1, level: .H, mode: .alphanumeric)
        let segmentation = QRSegmentation(.alphanumeric, characterCount: capacity)

        let configuration = try ConfigurationResolver.resolve(
            for: segmentation,
            options: QROptions()
        )

        #expect(configuration == QRConfiguration(.v1, .H))
    }

    @Test
    func prefersDefaultLevelOverSmallerVersion() throws {
        let capacity = CharacterCapacityTable.capacity(for: .v1, level: .M, mode: .alphanumeric)
        let segmentation = QRSegmentation(.alphanumeric, characterCount: capacity + 1)

        let configuration = try ConfigurationResolver.resolve(
            for: segmentation,
            options: QROptions()
        )

        #expect(configuration == QRConfiguration(.v2, .Q))
    }

    @Test
    func fallsBelowDefaultLevelWhenNoVersionFitsIt() throws {
        let capacity = CharacterCapacityTable.capacity(for: .v40, level: .M, mode: .alphanumeric)
        let segmentation = QRSegmentation(.alphanumeric, characterCount: capacity + 1)

        let configuration = try ConfigurationResolver.resolve(
            for: segmentation,
            options: QROptions()
        )

        #expect(configuration == QRConfiguration(.v36, .L))
    }
}
