//
//  QROptions.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 11.08.2026.
//

public struct QROptions: Hashable, Sendable {
    public var version: QRVersion?
    public var encodingMode: QREncodingMode?

    /// A Boolean value that indicates whether the code can declare
    /// the character set of byte mode with an ECI header.
    ///
    /// When `false`, text outside ISO/IEC 8859-1 is still encoded in UTF-8,
    /// but without the header, for scanners that do not support ECI.
    public var allowsECI: Bool

    public var errorCorrectionLevel: QRErrorCorrectionLevel?
    public var mask: QRMask?

    public init(
        version: QRVersion? = nil,
        encodingMode: QREncodingMode? = nil,
        allowsECI: Bool = true,
        errorCorrectionLevel: QRErrorCorrectionLevel? = nil,
        mask: QRMask? = nil
    ) {
        self.version = version
        self.encodingMode = encodingMode
        self.allowsECI = allowsECI
        self.errorCorrectionLevel = errorCorrectionLevel
        self.mask = mask
    }
}
