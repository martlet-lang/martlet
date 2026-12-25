import Semantics
import Syntax
import Tokens

@usableFromInline
internal final class _StructureAnalyzer {

  @usableFromInline
  internal let _syntacticStructure: SyntacticDeclaration

  @usableFromInline
  internal var _semanticStructure: SemanticStructure?

  @inlinable
  internal init(for declaration: SyntacticDeclaration) {
    guard case .structure = declaration.kind else {
      preconditionFailure("The declaration is not a structure")
    }
    self._syntacticStructure = declaration
  }

  @inlinable
  internal func declareSemanticStructure() {
    guard case .structure(let name, let isExternal) = _syntacticStructure.kind else {
      preconditionFailure("The declaration is not a structure")
    }
    precondition(_semanticStructure == nil, "The structure \"\(name)\" is already declared")
    _semanticStructure = SemanticStructure(
      name, accessLevel: _syntacticStructure.accessLevel, isExternal: isExternal,
      at: _syntacticStructure.location)
  }

  @inlinable
  internal var semanticStructure: SemanticStructure? { _semanticStructure }
}
