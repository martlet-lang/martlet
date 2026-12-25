import Semantics
import Syntax
import Tokens

@usableFromInline
internal final class _EnumerationAnalyzer {

  @usableFromInline
  internal let _syntacticEnumeration: SyntacticDeclaration

  @usableFromInline
  internal var _semanticEnumeration: SemanticEnumeration?

  @inlinable
  internal init(for declaration: SyntacticDeclaration) {
    guard case .enumeration = declaration.kind else {
      preconditionFailure("The declaration is not an enumeration")
    }
    self._syntacticEnumeration = declaration
  }

  @inlinable
  internal func declareSemanticEnumeration() {
    guard case .enumeration(let name, let isExternal) = _syntacticEnumeration.kind else {
      preconditionFailure("The declaration is not an enumeration")
    }
    precondition(_semanticEnumeration == nil, "The enumeration \"\(name)\" is already declared")
    _semanticEnumeration = SemanticEnumeration(
      name, accessLevel: _syntacticEnumeration.accessLevel, isExternal: isExternal,
      at: _syntacticEnumeration.location)
  }

  @inlinable
  internal var semanticEnumeration: SemanticEnumeration? { _semanticEnumeration }
}
