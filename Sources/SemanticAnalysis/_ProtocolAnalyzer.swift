import Semantics
import Syntax
import Tokens

@usableFromInline
internal final class _ProtocolAnalyzer {

  @usableFromInline
  internal let _syntacticProtocol: SyntacticDeclaration

  @usableFromInline
  internal var _semanticProtocol: SemanticProtocol?

  @inlinable
  internal init(for declaration: SyntacticDeclaration) {
    guard case .protocol = declaration.kind else {
      preconditionFailure("The declaration is not a protocol")
    }
    self._syntacticProtocol = declaration
  }

  @inlinable
  internal func declareSemanticProtocol() {
    guard case .protocol(let name) = _syntacticProtocol.kind else {
      preconditionFailure("The declaration is not a protocol")
    }
    precondition(_semanticProtocol == nil, "The protocol \"\(name)\" is already declared")
    _semanticProtocol = SemanticProtocol(
      name, accessLevel: _syntacticProtocol.accessLevel, at: _syntacticProtocol.location)
  }

  @inlinable
  internal var semanticProtocol: SemanticProtocol? { _semanticProtocol }
}
