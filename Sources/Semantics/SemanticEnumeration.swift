import Syntax
import Tokens

public final class SemanticEnumeration {

  public let name: Identifier

  public let accessLevel: AccessLevel

  public let isExternal: Bool

  public let location: SourceLocation?

  @usableFromInline
  internal var _container: _Container?

  @inlinable
  public init(
    _ name: Identifier, accessLevel: AccessLevel, isExternal: Bool, at location: SourceLocation?
  ) {
    self.name = name
    self.accessLevel = accessLevel
    self.isExternal = isExternal
    self.location = location
  }
}

extension SemanticEnumeration: Equatable {

  @inlinable
  public static func == (lhs: SemanticEnumeration, rhs: SemanticEnumeration) -> Bool { lhs === rhs }
}

extension SemanticEnumeration: Hashable {

  @inlinable
  public func hash(into hasher: inout Hasher) {
    hasher.combine(ObjectIdentifier(self))
  }
}

extension SemanticEnumeration: CustomReflectable {

  @inlinable
  public var customMirror: Mirror {
    Mirror(
      self,
      children: [
        "name": name, "accessLevel": accessLevel, "isExternal": isExternal,
        "location": location as Any,
      ], displayStyle: .class)
  }
}
