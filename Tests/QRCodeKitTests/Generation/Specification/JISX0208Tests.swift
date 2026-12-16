//
//  JISX0208Tests.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 15.12.2026.
//

import Testing

@testable import QRCodeKit

@Suite
struct JISX0208Tests {
    @Test
    func tableHoldsEveryCharacterOfJISX0208() {
        #expect(JISX0208.scalarValues.count == 94 * 94)
        #expect(JISX0208.scalarValues.filter { $0 != 0 }.count == 6879)
    }
}
