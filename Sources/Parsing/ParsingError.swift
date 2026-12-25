import SystemPackage
import Tokens

public struct ParsingError: Hashable, Error {

  public enum Kind: Sendable {
    case unexpectedToken(Token)
    case unexpectedEndOfFile(at: SourceLocation)
  }

  public enum Expectation: Hashable, Sendable {
    case newlineSeparatingConsecutiveDeclarations
    case identifier
    case openingBrace
    case closingBrace
    case declaration
    case externalDeclaration
    case accessLevel
  }

  public let kind: Kind

  public let expectation: Expectation

  @inlinable
  internal init(_kind: Kind, expected expectation: Expectation) {
    self.kind = _kind
    self.expectation = expectation
  }

  @inlinable
  public static func unexpectedToken(_ token: Token, expected expectation: Expectation)
    -> ParsingError
  { ParsingError(_kind: .unexpectedToken(token), expected: expectation) }

  @inlinable
  public static func unexpectedEndOfFile(
    at location: SourceLocation, expected expectation: Expectation
  ) -> ParsingError {
    ParsingError(_kind: .unexpectedEndOfFile(at: location), expected: expectation)
  }
}

extension ParsingError: CustomStringConvertible {

  @inlinable
  public var description: String {
    let expectationDescription =
      switch expectation {
      case .newlineSeparatingConsecutiveDeclarations:
        "a newline that separates consecutive declarations"
      case .identifier:
        "an identifier"
      case .openingBrace:
        "an opening brace '{'"
      case .closingBrace:
        "a closing brace '}'"
      case .declaration:
        "a declaration"
      case .externalDeclaration:
        "an external declaration"
      case .accessLevel:
        "an access level"
      }
    let kindDescription: String
    switch kind {
    case .unexpectedToken(let token):
      let tokenKindDescription =
        switch token.kind {
        case .identifier:
          "the identifier"
        case .enumerationKeyword, .externalKeyword, .privateKeyword, .protocolKeyword,
          .publicKeyword, .structureKeyword:
          "the keyword"
        case .openingBrace:
          "an opening brace"
        case .closingBrace:
          "a closing brace"
        }
      kindDescription = "got \(tokenKindDescription) '\(token.text)'"
    case .unexpectedEndOfFile:
      kindDescription = "reached the end of the file"
    }
    let location =
      switch kind {
      case .unexpectedToken(let token):
        token.location
      case .unexpectedEndOfFile(at: let location):
        location
      }
    let locationDescription = "line \(location.line), column \(location.column) in \(location.path)"
    return "Expected \(expectationDescription), but \(kindDescription) at \(locationDescription)"
  }
}

extension ParsingError: CustomDebugStringConvertible {

  @inlinable
  public var debugDescription: String {
    "Parsing.ParsingError(kind: \(String(reflecting: kind)), expectation: \(String(reflecting: expectation)))"
  }
}

extension ParsingError.Kind: Equatable {

  @inlinable
  public static func == (lhs: ParsingError.Kind, rhs: ParsingError.Kind) -> Bool {
    switch (lhs, rhs) {
    case (.unexpectedToken(let lhToken), .unexpectedToken(let rhToken)):
      lhToken == rhToken && lhToken.location == rhToken.location
    case (.unexpectedEndOfFile(at: let lhLocation), .unexpectedEndOfFile(at: let rhLocation)):
      lhLocation == rhLocation
    default:
      false
    }
  }
}

extension ParsingError.Kind: Hashable {

  @inlinable
  public func hash(into hasher: inout Hasher) {
    switch self {
    case .unexpectedToken(let token):
      hasher.combine(token)
      hasher.combine(token.location)
    case .unexpectedEndOfFile(at: let location):
      hasher.combine(location)
    }
  }
}
