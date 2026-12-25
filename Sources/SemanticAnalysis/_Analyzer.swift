import Semantics
import Syntax
import Tokens

@usableFromInline
internal final class _Analyzer {

  @usableFromInline
  internal var _moduleAnalyzers = [] as [_ModuleAnalyzer]

  @usableFromInline
  internal var _publicEnumerationAnalyzersForNames = [:] as [Identifier: _EnumerationAnalyzer]

  @usableFromInline
  internal var _publicProtocolAnalyzersForNames = [:] as [Identifier: _ProtocolAnalyzer]

  @usableFromInline
  internal var _publicStructureAnalyzersForNames = [:] as [Identifier: _StructureAnalyzer]

  @usableFromInline
  internal var _privateNames = [] as Set<Identifier>

  @inlinable
  internal init(for modules: [SyntacticModule]) {
    let modules = [_syntacticStandardLibrary] + modules
    self._moduleAnalyzers = modules.map { module in _ModuleAnalyzer(for: module, in: self) }
  }

  @inlinable
  internal func analyzeModules() throws(SemanticAnalysisError) {
    for moduleAnalyzer in _moduleAnalyzers {
      try moduleAnalyzer.makeSubAnalyzers()
    }
    for moduleAnalyzer in _moduleAnalyzers {
      moduleAnalyzer.declareSemanticDeclarations()
    }
  }

  @inlinable
  internal var semanticEnumerations: [SemanticEnumeration] {
    _moduleAnalyzers.flatMap(\.semanticEnumerations)
  }

  @inlinable
  internal var semanticProtocols: [SemanticProtocol] {
    _moduleAnalyzers.flatMap(\.semanticProtocols)
  }

  @inlinable
  internal var semanticStructures: [SemanticStructure] {
    _moduleAnalyzers.flatMap(\.semanticStructures)
  }

  @inlinable
  internal func _hasDeclaration(named name: Identifier) -> Bool {
    _privateNames.contains(name) || _hasPublicDeclaration(named: name)
  }

  @inlinable
  internal func _hasPublicDeclaration(named name: Identifier) -> Bool {
    _publicEnumerationAnalyzersForNames.keys.contains(name)
      || _publicProtocolAnalyzersForNames.keys.contains(name)
      || _publicStructureAnalyzersForNames.keys.contains(name)
  }
}
