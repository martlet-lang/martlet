public final class SemanticModule {

  @usableFromInline
  internal var _enumerations = [] as [SemanticEnumeration]

  @usableFromInline
  internal var _protocols = [] as [SemanticProtocol]

  @usableFromInline
  internal var _structures = [] as [SemanticStructure]

  @inlinable
  public init() {}

  @inlinable
  public var enumerations: [SemanticEnumeration] {
    get { _enumerations }
    set {
      for enumeration in _enumerations {
        enumeration._container = nil
      }
      for enumeration in newValue {
        precondition(
          enumeration._container == nil, "An enumeration is already declared in a module")
        enumeration._container = _Container(self)
      }
      _enumerations = newValue
    }
  }

  @inlinable
  public var protocols: [SemanticProtocol] {
    get { _protocols }
    set {
      for `protocol` in _protocols {
        `protocol`._container = nil
      }
      for `protocol` in newValue {
        precondition(`protocol`._container == nil, "A protocol is already declared in a module")
        `protocol`._container = _Container(self)
      }
      _protocols = newValue
    }
  }

  @inlinable
  public var structures: [SemanticStructure] {
    get { _structures }
    set {
      for structure in _structures {
        structure._container = nil
      }
      for structure in newValue {
        precondition(structure._container == nil, "A structure is already declared in a module")
        structure._container = _Container(self)
      }
      _structures = newValue
    }
  }
}

extension SemanticModule: Equatable {

  @inlinable
  public static func == (lhs: SemanticModule, rhs: SemanticModule) -> Bool { lhs === rhs }
}

extension SemanticModule: Hashable {

  @inlinable
  public func hash(into hasher: inout Hasher) {
    hasher.combine(ObjectIdentifier(self))
  }
}

extension SemanticModule: CustomReflectable {

  @inlinable
  public var customMirror: Mirror {
    Mirror(
      self,
      children: ["enumerations": enumerations, "protocols": protocols, "structures": structures],
      displayStyle: .class)
  }
}
