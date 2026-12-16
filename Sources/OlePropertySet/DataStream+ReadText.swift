//
//  DataStream+ReadText.swift
//
//
//  Created by Hugh Bellamy on 16/12/2026.
//

import CodePages
import DataStream

/// [MS-OLEPS] 2.5 CP_WINUNICODE: the code page of a property set whose CodePageString and DictionaryEntry text is UTF-16LE.
internal let CP_WINUNICODE: UInt16 = 0x04B0

internal extension DataStream {
    /// Reads `count` bytes of 8-bit text in `codePage`, ending at the first NUL byte. Bytes that aren't valid in the code page,
    /// and text with no code page, are read as UTF-8 if they are valid UTF-8 and as Windows-1252 otherwise, so this never fails
    /// to decode.
    mutating func readText(count: UInt32, codePage: UInt16?) throws -> String {
        guard UInt64(count) <= UInt64(remainingCount) else {
            throw PropertySetError.corrupted
        }

        let bytes = try readBytes(count: Int(count))
        let end = bytes.firstIndex(of: 0) ?? bytes.endIndex
        return CodePages.decodeLeniently(bytes[..<end], codePage: codePage.map(UInt32.init))
    }

    /// Reads `characterCount` 16-bit characters of UTF-16LE text, ending at the first NUL character. An unpaired surrogate
    /// becomes U+FFFD.
    mutating func readUnicodeText(characterCount: UInt32) throws -> String {
        guard UInt64(characterCount) * 2 <= UInt64(remainingCount) else {
            throw PropertySetError.corrupted
        }

        let bytes = try readBytes(count: Int(characterCount) * 2)
        var end = 0
        while end + 1 < bytes.count && (bytes[end] != 0 || bytes[end + 1] != 0) {
            end += 2
        }

        return CodePages.decodeLeniently(bytes[..<end], codePage: UInt32(CP_WINUNICODE))
    }
}
