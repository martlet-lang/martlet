import SystemPackage
import Tokens

extension TokenizedSourceFile {

  @inlinable
  public init(lexing text: String, at path: FilePath) throws(LexingError) {
    var tokens = [] as [Token]
    let lines = text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline)
    for (lineNumber, line) in zip(1..., lines) {
      var columnNumber = 1
      var unlexedText = line
      var isAtStartOfLine = true
      while let character = unlexedText.first, !unlexedText.hasPrefix("//") {
        if character.isWhitespace {
          columnNumber += 1
          unlexedText.removeFirst()
        } else {
          let token: Token
          let location = SourceLocation(path: path, line: lineNumber, column: columnNumber)
          if let match = unlexedText.prefixMatch(of: /[a-zA-Z_][a-zA-Z_0-9]*/) {
            token =
              switch match.output {
              case "enumeration":
                .enumerationKeyword(isAtStartOfLine: isAtStartOfLine, at: location)
              case "external":
                .externalKeyword(isAtStartOfLine: isAtStartOfLine, at: location)
              case "private":
                .privateKeyword(isAtStartOfLine: isAtStartOfLine, at: location)
              case "protocol":
                .protocolKeyword(isAtStartOfLine: isAtStartOfLine, at: location)
              case "public":
                .publicKeyword(isAtStartOfLine: isAtStartOfLine, at: location)
              case "structure":
                .structureKeyword(isAtStartOfLine: isAtStartOfLine, at: location)
              default:
                .identifier(match.output, isAtStartOfLine: isAtStartOfLine, at: location)
              }
          } else {
            token =
              switch character {
              case "{":
                .openingBrace(isAtStartOfLine: isAtStartOfLine, at: location)
              case "}":
                .closingBrace(isAtStartOfLine: isAtStartOfLine, at: location)
              default:
                throw .unexpectedCharacter(character, at: location)
              }
          }
          columnNumber += token.text.count
          unlexedText.trimPrefix(token.text)
          isAtStartOfLine = false
          tokens.append(token)
        }
      }
    }
    self.init(
      tokens: tokens,
      endingAt: SourceLocation(
        path: path, line: lines.count, column: unsafe lines.last.unsafelyUnwrapped.count + 1))
  }
}
