public struct Token: Sendable {

  public enum Kind: Hashable, Sendable {
    case identifier(Identifier)
    case enumerationKeyword
    case externalKeyword
    case privateKeyword
    case protocolKeyword
    case publicKeyword
    case structureKeyword
    case openingBrace
    case closingBrace
  }

  public let kind: Kind

  public let isAtStartOfLine: Bool

  public let location: SourceLocation

  @inlinable
  internal init(_kind: Kind, isAtStartOfLine: Bool, at location: SourceLocation) {
    self.kind = _kind
    self.isAtStartOfLine = isAtStartOfLine
    self.location = location
  }

  @inlinable
  public static func identifier(
    _ text: Substring, isAtStartOfLine: Bool, at location: SourceLocation
  ) -> Token {
    Token(_kind: .identifier(Identifier(text)), isAtStartOfLine: isAtStartOfLine, at: location)
  }

  @inlinable
  public static func enumerationKeyword(isAtStartOfLine: Bool, at location: SourceLocation) -> Token
  {
    Token(_kind: .enumerationKeyword, isAtStartOfLine: isAtStartOfLine, at: location)
  }

  @inlinable
  public static func externalKeyword(isAtStartOfLine: Bool, at location: SourceLocation) -> Token {
    Token(_kind: .externalKeyword, isAtStartOfLine: isAtStartOfLine, at: location)
  }

  @inlinable
  public static func privateKeyword(isAtStartOfLine: Bool, at location: SourceLocation) -> Token {
    Token(_kind: .privateKeyword, isAtStartOfLine: isAtStartOfLine, at: location)
  }

  @inlinable
  public static func protocolKeyword(isAtStartOfLine: Bool, at location: SourceLocation) -> Token {
    Token(_kind: .protocolKeyword, isAtStartOfLine: isAtStartOfLine, at: location)
  }

  @inlinable
  public static func publicKeyword(isAtStartOfLine: Bool, at location: SourceLocation) -> Token {
    Token(_kind: .publicKeyword, isAtStartOfLine: isAtStartOfLine, at: location)
  }

  @inlinable
  public static func structureKeyword(isAtStartOfLine: Bool, at location: SourceLocation) -> Token {
    Token(_kind: .structureKeyword, isAtStartOfLine: isAtStartOfLine, at: location)
  }

  @inlinable
  public static func openingBrace(isAtStartOfLine: Bool, at location: SourceLocation) -> Token {
    Token(_kind: .openingBrace, isAtStartOfLine: isAtStartOfLine, at: location)
  }

  @inlinable
  public static func closingBrace(isAtStartOfLine: Bool, at location: SourceLocation) -> Token {
    Token(_kind: .closingBrace, isAtStartOfLine: isAtStartOfLine, at: location)
  }

  @inlinable
  public var text: String {
    switch kind {
    case .identifier(let identifier):
      identifier.text
    case .enumerationKeyword:
      "enumeration"
    case .externalKeyword:
      "external"
    case .privateKeyword:
      "private"
    case .protocolKeyword:
      "protocol"
    case .publicKeyword:
      "public"
    case .structureKeyword:
      "structure"
    case .openingBrace:
      "{"
    case .closingBrace:
      "}"
    }
  }
}

extension Token: Equatable {

  @inlinable
  public static func == (lhs: Token, rhs: Token) -> Bool {
    lhs.kind == rhs.kind && lhs.isAtStartOfLine == rhs.isAtStartOfLine
  }
}

extension Token: Hashable {

  @inlinable
  public func hash(into hasher: inout Hasher) {
    hasher.combine(kind)
    hasher.combine(isAtStartOfLine)
  }
}
