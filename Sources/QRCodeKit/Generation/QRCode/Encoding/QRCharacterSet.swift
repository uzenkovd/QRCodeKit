//
//  QRCharacterSet.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 29.11.2026.
//

/// A character set that turns the characters of a message into the bytes
/// of byte mode.
enum QRCharacterSet {
    /// ISO/IEC 8859-1 (Latin-1).
    case latin1
}

// MARK: - Default

extension QRCharacterSet {
    /// The character set that decoders assume when a symbol has no ECI.
    static let `default`: QRCharacterSet = .latin1
}

// MARK: - Encoding

extension QRCharacterSet {
    /// Returns the bytes of the message in the character set, or `nil`
    /// if a character is outside the character set.
    func bytes(
        for message: String
    ) -> [UInt8]? {
        switch self {
        case .latin1: latin1Bytes(for: message)
        }
    }
}

private extension QRCharacterSet {
    func latin1Bytes(
        for message: String
    ) -> [UInt8]? {
        var bytes: [UInt8] = []

        // ISO/IEC 8859-1 matches the first 256 Unicode code points
        for scalar in message.unicodeScalars {
            guard let byte = UInt8(exactly: scalar.value) else {
                return nil
            }

            bytes.append(byte)
        }

        return bytes
    }
}
