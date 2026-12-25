import OrderedCollections
import Semantics
import Syntax
import Tokens

@usableFromInline
internal final class _ModuleAnalyzer {

  @usableFromInline
  internal let _syntacticModule: SyntacticModule

  @usableFromInline
  internal weak let _analyzer: _Analyzer?

  @usableFromInline
  internal var _enumerationAnalyzersForNames =
    [:] as OrderedDictionary<Identifier, _EnumerationAnalyzer>

  @usableFromInline
  internal var _protocolAnalyzersForNames = [:] as OrderedDictionary<Identifier, _ProtocolAnalyzer>

  @usableFromInline
  internal var _structureAnalyzersForNames =
    [:] as OrderedDictionary<Identifier, _StructureAnalyzer>

  @inlinable
  internal init(for module: SyntacticModule, in analyzer: _Analyzer) {
    self._syntacticModule = module
    self._analyzer = analyzer
  }

  @inlinable
  internal func makeSubAnalyzers() throws(SemanticAnalysisError) {
    guard let _analyzer else {
      preconditionFailure("The analyzer has been deallocated")
    }
    for declaration in _syntacticModule.declarations {
      switch declaration.kind {
      case .enumeration(let name, _):
        guard !_hasDeclaration(named: name) else {
          throw .invalidRedeclaration(of: name, at: declaration.location)
        }
        let enumerationAnalyzer = _EnumerationAnalyzer(for: declaration)
        _enumerationAnalyzersForNames[name] = enumerationAnalyzer
        if declaration.accessLevel == .public {
          guard !_analyzer._hasDeclaration(named: name) else {
            throw .invalidRedeclaration(of: name, at: declaration.location)
          }
          _analyzer._publicEnumerationAnalyzersForNames[name] = enumerationAnalyzer
        } else {
          guard !_analyzer._hasPublicDeclaration(named: name) else {
            throw .invalidRedeclaration(of: name, at: declaration.location)
          }
          _analyzer._privateNames.insert(name)
        }
      case .protocol(let name):
        guard !_hasDeclaration(named: name) else {
          throw .invalidRedeclaration(of: name, at: declaration.location)
        }
        let protocolAnalyzer = _ProtocolAnalyzer(for: declaration)
        _protocolAnalyzersForNames[name] = protocolAnalyzer
        if declaration.accessLevel == .public {
          guard !_analyzer._hasDeclaration(named: name) else {
            throw .invalidRedeclaration(of: name, at: declaration.location)
          }
          _analyzer._publicProtocolAnalyzersForNames[name] = protocolAnalyzer
        } else {
          guard !_analyzer._hasPublicDeclaration(named: name) else {
            throw .invalidRedeclaration(of: name, at: declaration.location)
          }
          _analyzer._privateNames.insert(name)
        }
      case .structure(let name, _):
        guard !_hasDeclaration(named: name) else {
          throw .invalidRedeclaration(of: name, at: declaration.location)
        }
        let structureAnalyzer = _StructureAnalyzer(for: declaration)
        _structureAnalyzersForNames[name] = structureAnalyzer
        if declaration.accessLevel == .public {
          guard !_analyzer._hasDeclaration(named: name) else {
            throw .invalidRedeclaration(of: name, at: declaration.location)
          }
          _analyzer._publicStructureAnalyzersForNames[name] = structureAnalyzer
        } else {
          guard !_analyzer._hasPublicDeclaration(named: name) else {
            throw .invalidRedeclaration(of: name, at: declaration.location)
          }
          _analyzer._privateNames.insert(name)
        }
      }
    }
  }

  @inlinable
  internal func declareSemanticDeclarations() {
    for enumerationAnalyzer in _enumerationAnalyzersForNames.values {
      enumerationAnalyzer.declareSemanticEnumeration()
    }
    for protocolAnalyzer in _protocolAnalyzersForNames.values {
      protocolAnalyzer.declareSemanticProtocol()
    }
    for structureAnalyzer in _structureAnalyzersForNames.values {
      structureAnalyzer.declareSemanticStructure()
    }
  }

  @inlinable
  internal var semanticEnumerations: [SemanticEnumeration] {
    _enumerationAnalyzersForNames.values.compactMap(\.semanticEnumeration)
  }

  @inlinable
  internal var semanticProtocols: [SemanticProtocol] {
    _protocolAnalyzersForNames.values.compactMap(\.semanticProtocol)
  }

  @inlinable
  internal var semanticStructures: [SemanticStructure] {
    _structureAnalyzersForNames.values.compactMap(\.semanticStructure)
  }

  @inlinable
  internal func _hasDeclaration(named name: Identifier) -> Bool {
    _enumerationAnalyzersForNames.keys.contains(name)
      || _protocolAnalyzersForNames.keys.contains(name)
      || _structureAnalyzersForNames.keys.contains(name)
  }
}
