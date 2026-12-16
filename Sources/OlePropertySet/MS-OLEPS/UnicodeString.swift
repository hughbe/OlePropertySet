//
//  UnicodeString.swift
//  
//
//  Created by Hugh Bellamy on 03/11/2020.
//

import DataStream

/// [MS-OLEPS] 2.7 UnicodeString
/// The UnicodeString packet represents a Unicode string.
internal struct UnicodeString {
    /// Length (4 bytes): The length in 16-bit Unicode characters of the Characters field, including the null terminator, but not
    /// including padding (if any).
    public let length: UInt32

    /// Characters (variable): If Length is zero, this field MUST be zero bytes in length. If Length is nonzero, this field MUST
    /// be a null-terminated array of 16-bit Unicode characters, followed by zero padding to a multiple of 4 bytes. The string
    /// represented by this field SHOULD NOT contain embedded or additional trailing null characters.
    ///
    /// This reader ends the string at the first null character, as Windows does.
    public let characters: String

    public init(dataStream: inout DataStream, isVariant: Bool) throws {
        self.length = try dataStream.read(endianess: .littleEndian)

        let startPosition = dataStream.position
        self.characters = try dataStream.readUnicodeText(characterCount: length)

        if !isVariant {
            try dataStream.readPadding(fromStart: startPosition)
        }
    }
}
