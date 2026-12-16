//
//  GenerateJISX0208Table.swift
//  QRCodeKit
//
//  Created by Dmytro Uzenkov on 15.12.2026.
//
//  Generates Sources/QRCodeKit/Generation/Specification/JISX0208.swift
//  from Scripts/Data/index-jis0208.txt, the unmodified index jis0208 of the
//  WHATWG Encoding Standard (https://encoding.spec.whatwg.org/), which is
//  copyright © WHATWG (Apple, Google, Mozilla, Microsoft) and licensed under
//  CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/).
//
//  Run it from the package root:
//
//      swift Scripts/GenerateJISX0208Table.swift
//

import Foundation

/// The generator of the table of JIS X 0208 characters from the WHATWG
/// index jis0208.
enum JISX0208TableGenerator {
    static let indexPath = "Scripts/Data/index-jis0208.txt"
    static let outputPath = "Sources/QRCodeKit/Generation/Specification/JISX0208.swift"

    static func run() {
        let lines = readIndex().split(separator: "\n")
        let headerLines = lines.filter { $0.hasPrefix("#") }
        let entries =
            lines
            .filter { !$0.hasPrefix("#") }
            .map(entry(from:))
            .filter(isInJISX0208)

        let source = generatedSource(
            for: table(from: entries),
            identifier: headerField("Identifier", in: headerLines),
            date: headerField("Date", in: headerLines)
        )

        do {
            try source.write(toFile: outputPath, atomically: true, encoding: .utf8)
        } catch {
            fail("Cannot write \(outputPath): \(error)")
        }

        print("Wrote \(entries.count) characters to \(outputPath)")
    }
}

// MARK: - JIS X 0208

private extension JISX0208TableGenerator {
    /// The number of rows of JIS X 0208 and the number of cells in each row.
    static let rowLength = 94

    /// The rows of JIS X 0208 itself, without the vendor extensions of the index.
    static let rows: [ClosedRange<Int>] = [1...8, 16...84]

    /// The number of characters in JIS X 0208.
    static let characterCount = 6879
}

// MARK: - Index

private extension JISX0208TableGenerator {
    /// A pointer of the index with the Unicode scalar value of its character.
    struct Entry {
        let pointer: Int
        let scalarValue: UInt32
    }

    static func readIndex() -> String {
        do {
            return try String(contentsOfFile: indexPath, encoding: .utf8)
        } catch {
            fail("Cannot read \(indexPath): \(error)")
        }
    }

    /// Returns the value of a header field, such as `2024-09-18` for `# Date: 2024-09-18`.
    static func headerField(
        _ name: String,
        in lines: [Substring]
    ) -> String {
        let prefix = "# \(name): "

        guard let line = lines.first(where: { $0.hasPrefix(prefix) }) else {
            fail("The index has no \(name) field")
        }

        return String(line.dropFirst(prefix.count))
    }

    /// Returns the entry on a line of the index, which holds the pointer,
    /// the code point in hexadecimal and a description, separated by tabs.
    static func entry(
        from line: Substring
    ) -> Entry {
        let columns = line.split(separator: "\t")

        guard
            columns.count >= 2,
            let pointer = Int(columns[0].trimmingCharacters(in: .whitespaces)),
            columns[1].hasPrefix("0x"),
            let scalarValue = UInt32(columns[1].dropFirst(2), radix: 16)
        else {
            fail("Malformed line in the index: \(line)")
        }

        return Entry(pointer: pointer, scalarValue: scalarValue)
    }

    static func isInJISX0208(
        _ entry: Entry
    ) -> Bool {
        let row = entry.pointer / rowLength + 1

        return rows.contains { $0.contains(row) }
    }
}

// MARK: - Table

private extension JISX0208TableGenerator {
    /// Returns the scalar values of the entries at their pointers, with 0
    /// at unassigned positions, after checking that the entries are exactly
    /// the characters of JIS X 0208.
    static func table(
        from entries: [Entry]
    ) -> [UInt16] {
        guard entries.count == characterCount else {
            fail("Expected \(characterCount) characters, found \(entries.count)")
        }

        var table = [UInt16](repeating: 0, count: rowLength * rowLength)
        var scalarValues: Set<UInt32> = []

        for entry in entries {
            let name = "U+\(String(entry.scalarValue, radix: 16, uppercase: true))"

            guard let value = UInt16(exactly: entry.scalarValue), value != 0 else {
                fail("Character \(name) does not fit the table")
            }

            guard table[entry.pointer] == 0 else {
                fail("Pointer \(entry.pointer) appears twice")
            }

            guard scalarValues.insert(entry.scalarValue).inserted else {
                fail("Character \(name) appears twice")
            }

            table[entry.pointer] = value
        }

        return table
    }
}

// MARK: - Source

private extension JISX0208TableGenerator {
    /// The number of values on each line of the generated table.
    static let valuesPerLine = 10

    static func generatedSource(
        for table: [UInt16],
        identifier: String,
        date: String
    ) -> String {
        var source = header(identifier: identifier, date: date)

        source += """
            /// The character set JIS X 0208.
            enum JISX0208 {
                /// The Unicode scalar values of the characters, indexed by
                /// (row − 1) × 94 + (cell − 1), with 0 at unassigned positions.
                static let scalarValues: [UInt16] = [

            """

        for row in 0..<rowLength {
            let values = table[row * rowLength..<(row + 1) * rowLength]

            source += "        // Row \(row + 1)\n"

            for start in stride(from: 0, to: rowLength, by: valuesPerLine) {
                let line = values.dropFirst(start).prefix(valuesPerLine).map { "\(hex($0))," }

                source += "        " + line.joined(separator: " ") + "\n"
            }
        }

        source += """
                ]
            }

            """

        return source
    }

    static func header(
        identifier: String,
        date: String
    ) -> String {
        """
        // swift-format-ignore-file

        //
        //  JISX0208.swift
        //  QRCodeKit
        //
        //  Generated by Scripts/GenerateJISX0208Table.swift. Do not edit.
        //
        //  The table comes from index jis0208 of the WHATWG Encoding Standard
        //  (https://encoding.spec.whatwg.org/).
        //  Identifier: \(identifier)
        //  Date: \(date)
        //
        //  Copyright © WHATWG (Apple, Google, Mozilla, Microsoft).
        //
        //  Redistribution and use in source and binary forms, with or without
        //  modification, are permitted provided that the following conditions
        //  are met:
        //
        //  1. Redistributions of source code must retain the above copyright
        //     notice, this list of conditions and the following disclaimer.
        //
        //  2. Redistributions in binary form must reproduce the above copyright
        //     notice, this list of conditions and the following disclaimer in
        //     the documentation and/or other materials provided with the
        //     distribution.
        //
        //  3. Neither the name of the copyright holder nor the names of its
        //     contributors may be used to endorse or promote products derived
        //     from this software without specific prior written permission.
        //
        //  THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
        //  "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
        //  LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
        //  A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
        //  HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
        //  SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
        //  LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
        //  DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
        //  THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
        //  (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
        //  OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
        //


        """
    }

    /// Returns the value in hexadecimal with four digits, such as `0x3000`.
    static func hex(
        _ value: UInt16
    ) -> String {
        let digits = String(value, radix: 16, uppercase: true)

        return "0x" + String(repeating: "0", count: 4 - digits.count) + digits
    }
}

// MARK: - Errors

private extension JISX0208TableGenerator {
    static func fail(
        _ message: String
    ) -> Never {
        FileHandle.standardError.write(Data("error: \(message)\n".utf8))
        exit(1)
    }
}

JISX0208TableGenerator.run()
