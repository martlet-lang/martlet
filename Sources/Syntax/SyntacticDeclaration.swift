import Tokens

public struct SyntacticDeclaration: Sendable {

  public enum Kind: Hashable, Sendable {
    case enumeration(Identifier, isExternal: Bool)
    case `protocol`(Identifier)
    case structure(Identifier, isExternal: Bool)
  }

  public let kind: Kind

  public let accessLevel: AccessLevel

  public let location: SourceLocation?

  @inlinable
  internal init(_kind: Kind, accessLevel: AccessLevel, at location: SourceLocation?) {
    self.kind = _kind
    self.accessLevel = accessLevel
    self.location = location
  }

  @inlinable
  public static func enumeration(
    _ name: Identifier, accessLevel: AccessLevel, isExternal: Bool = false,
    at location: SourceLocation? = nil
  ) -> SyntacticDeclaration {
    SyntacticDeclaration(
      _kind: .enumeration(name, isExternal: isExternal), accessLevel: accessLevel, at: location)
  }

  @inlinable
  public static func `protocol`(
    _ name: Identifier, accessLevel: AccessLevel, at location: SourceLocation? = nil
  ) -> SyntacticDeclaration {
    SyntacticDeclaration(_kind: .protocol(name), accessLevel: accessLevel, at: location)
  }

  @inlinable
  public static func structure(
    _ name: Identifier, accessLevel: AccessLevel, isExternal: Bool = false,
    at location: SourceLocation? = nil
  ) -> SyntacticDeclaration {
    SyntacticDeclaration(
      _kind: .structure(name, isExternal: isExternal), accessLevel: accessLevel, at: location)
  }
}

extension SyntacticDeclaration: Equatable {

  @inlinable
  public static func == (lhs: SyntacticDeclaration, rhs: SyntacticDeclaration) -> Bool {
    lhs.kind == rhs.kind && lhs.accessLevel == rhs.accessLevel
  }
}

extension SyntacticDeclaration: Hashable {

  @inlinable
  public func hash(into hasher: inout Hasher) {
    hasher.combine(kind)
    hasher.combine(accessLevel)
  }
}
