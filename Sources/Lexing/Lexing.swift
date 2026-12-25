import SystemPackage

@inlinable
public func lex(_ text: String, at path: FilePath) throws(LexingError) {
  let lines = text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline)
  for (lineNumber, line) in zip(1..., lines) {
    var columnNumber = 1
    var unlexedText = line
    while let character = unlexedText.first, !unlexedText.hasPrefix("//") {
      guard character.isWhitespace else {
        throw .unexpectedCharacter(
          character, at: SourceLocation(path: path, line: lineNumber, column: columnNumber))
      }
      columnNumber += 1
      unlexedText.removeFirst()
    }
  }
}
