import Syntax
import Tokens

@usableFromInline
internal final class _Parser {

  @usableFromInline
  internal var _unparsedTokens: ArraySlice<Token>

  @usableFromInline
  internal let _endOfFileLocation: SourceLocation

  @inlinable
  internal init(for tokenizedSourceFile: TokenizedSourceFile) {
    self._unparsedTokens = ArraySlice(tokenizedSourceFile.tokens)
    self._endOfFileLocation = tokenizedSourceFile.endLocation
  }

  @inlinable
  internal func parseModule() throws(ParsingError) -> SyntacticModule {
    var declarations = [] as [SyntacticDeclaration]
    while let token = _unparsedTokens.first {
      if !token.isAtStartOfLine, !declarations.isEmpty {
        throw .unexpectedToken(token, expected: .newlineSeparatingConsecutiveDeclarations)
      }
      declarations.append(try _parseDeclaration())
    }
    return SyntacticModule(declarations: declarations)
  }

  @inlinable
  internal func _parseIdentifier() throws(ParsingError) -> Identifier {
    guard let token = _unparsedTokens.popFirst() else {
      throw .unexpectedEndOfFile(at: _endOfFileLocation, expected: .identifier)
    }
    guard case .identifier(let identifier) = token.kind else {
      throw .unexpectedToken(token, expected: .identifier)
    }
    return identifier
  }

  @inlinable
  internal func _parseOpeningBrace() throws(ParsingError) {
    guard let token = _unparsedTokens.popFirst() else {
      throw .unexpectedEndOfFile(at: _endOfFileLocation, expected: .openingBrace)
    }
    guard token.kind == .openingBrace else {
      throw .unexpectedToken(token, expected: .openingBrace)
    }
  }

  @inlinable
  internal func _parseClosingBrace() throws(ParsingError) {
    guard let token = _unparsedTokens.popFirst() else {
      throw .unexpectedEndOfFile(at: _endOfFileLocation, expected: .closingBrace)
    }
    guard token.kind == .closingBrace else {
      throw .unexpectedToken(token, expected: .closingBrace)
    }
  }

  @inlinable
  internal func _parseDeclaration() throws(ParsingError) -> SyntacticDeclaration {
    guard let firstToken = _unparsedTokens.popFirst() else {
      throw .unexpectedEndOfFile(at: _endOfFileLocation, expected: .declaration)
    }
    let accessLevel =
      switch firstToken.kind {
      case .privateKeyword:
        .private
      case .publicKeyword:
        .public
      default:
        throw .unexpectedToken(firstToken, expected: .accessLevel)
      } as AccessLevel
    let isExternal = _unparsedTokens.first?.kind == .externalKeyword
    if isExternal {
      _unparsedTokens.removeFirst()
    }
    guard let token = _unparsedTokens.popFirst() else {
      throw .unexpectedEndOfFile(
        at: _endOfFileLocation, expected: isExternal ? .externalDeclaration : .declaration)
    }
    switch token.kind {
    case .enumerationKeyword:
      let name = try _parseIdentifier()
      try _parseOpeningBrace()
      try _parseClosingBrace()
      return .enumeration(
        name, accessLevel: accessLevel, isExternal: isExternal, at: firstToken.location)
    case .protocolKeyword where !isExternal:
      let name = try _parseIdentifier()
      try _parseOpeningBrace()
      try _parseClosingBrace()
      return .protocol(name, accessLevel: accessLevel, at: firstToken.location)
    case .structureKeyword:
      let name = try _parseIdentifier()
      try _parseOpeningBrace()
      try _parseClosingBrace()
      return .structure(
        name, accessLevel: accessLevel, isExternal: isExternal, at: firstToken.location)
    default:
      throw .unexpectedToken(token, expected: isExternal ? .externalDeclaration : .declaration)
    }
  }
}
