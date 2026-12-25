@usableFromInline
internal enum _Container: Hashable {
  case module(Weak<SemanticModule>)
}

extension _Container {

  @inlinable
  internal init(_ module: SemanticModule) {
    self = .module(Weak(module))
  }
}
