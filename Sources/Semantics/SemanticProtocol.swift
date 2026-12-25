import Syntax
import Tokens

public final class SemanticProtocol {

  public let name: Identifier

  public let accessLevel: AccessLevel

  public let location: SourceLocation?

  @usableFromInline
  internal var _container: _Container?

  @inlinable
  public init(_ name: Identifier, accessLevel: AccessLevel, at location: SourceLocation?) {
    self.name = name
    self.accessLevel = accessLevel
    self.location = location
  }
}

extension SemanticProtocol: Equatable {

  @inlinable
  public static func == (lhs: SemanticProtocol, rhs: SemanticProtocol) -> Bool { lhs === rhs }
}

extension SemanticProtocol: Hashable {

  @inlinable
  public func hash(into hasher: inout Hasher) {
    hasher.combine(ObjectIdentifier(self))
  }
}

extension SemanticProtocol: CustomReflectable {

  @inlinable
  public var customMirror: Mirror {
    Mirror(
      self, children: ["name": name, "accessLevel": accessLevel, "location": location as Any],
      displayStyle: .class)
  }
}
