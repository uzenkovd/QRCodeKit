//
//  QREncodingModeTests.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 26.08.2026.
//

import Testing

@testable import QRCodeKit

@Suite
struct QREncodingModeTests {
    @Test(
        arguments: [
            (.numeric, 0b0001),
            (.alphanumeric, 0b0010),
            (.byte, 0b0100),
            (.kanji, 0b1000),
        ] as [(QREncodingMode, UInt32)]
    )
    func indicator(
        mode: QREncodingMode,
        expectedIndicator: UInt32
    ) {
        #expect(mode.indicator == expectedIndicator)
    }
}
