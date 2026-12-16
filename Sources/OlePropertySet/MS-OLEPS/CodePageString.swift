//
//  CodePageString.swift
//  
//
//  Created by Hugh Bellamy on 03/11/2020.
//

import DataStream

/// [MS-OLEPS] 2.5 CodePageString
/// The CodePageString packet represents a string whose encoding depends on the value of the property set's CodePage property.
internal struct CodePageString {
    /// Size (4 bytes): The size in bytes of the Characters field, including the null terminator, but not including padding (if
    /// any). If the property set's CodePage property has the value CP_WINUNICODE (0x04B0), then the value MUST be a multiple of 2.
    public let size: UInt32

    /// Characters (variable): If Size is zero, this field MUST be zero bytes in length. If the property set's CodePage property
    /// has the value CP_WINUNICODE (0x04B0), then the value MUST be a null-terminated array of 16-bit Unicode characters,
    /// followed by zero padding to a multiple of 4 bytes. Otherwise, the value MUST be a null-terminated array of 8-bit
    /// characters from the code page identified by the CodePage property, followed by zero padding to a multiple of 4 bytes.
    /// The string represented by this field MAY contain embedded or additional trailing null characters and an OLEPS
    /// implementation MUST be able to handle such strings. However, the manner in which strings with embedded or additional
    /// trailing null characters are presented by the implementation to an application is implementation-specific.
    ///
    /// This reader ends the string at the first null character, as Windows does.
    public let characters: String

    public init(dataStream: inout DataStream, codePage: UInt16?, isVariant: Bool) throws {
        self.size = try dataStream.read(endianess: .littleEndian)
        if codePage == CP_WINUNICODE && size % 2 != 0 {
            throw PropertySetError.corrupted
        }

        let startPosition = dataStream.position
        if codePage == CP_WINUNICODE {
            self.characters = try dataStream.readUnicodeText(characterCount: size / 2)
        } else {
            self.characters = try dataStream.readText(count: size, codePage: codePage)
        }

        if !isVariant {
            try dataStream.readPadding(fromStart: startPosition)
        }
    }
}
