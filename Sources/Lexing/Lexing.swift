import SystemPackage
import Tokens

extension TokenizedSourceFile {

  @inlinable
  public init(lexing text: String, at path: FilePath) throws(LexingError) {
    let lines = text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline)
    for (lineNumber, line) in zip(1..., lines) {
      var columnNumber = 1
      var unlexedText = line
      while let character = unlexedText.first, !unlexedText.hasPrefix("//") {
        if character.isWhitespace {
          columnNumber += 1
          unlexedText.removeFirst()
        } else {
          let location = SourceLocation(path: path, line: lineNumber, column: columnNumber)
          throw .unexpectedCharacter(character, at: location)
        }
      }
    }
    self.init()
  }
}
