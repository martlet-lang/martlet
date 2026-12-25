import Semantics
import Syntax

extension SemanticModule {

  @inlinable
  public convenience init(analyzing modules: [SyntacticModule]) throws(SemanticAnalysisError) {
    let analyzer = _Analyzer(for: modules)
    try analyzer.analyzeModules()
    self.init()
    self.enumerations = analyzer.semanticEnumerations
    self.protocols = analyzer.semanticProtocols
    self.structures = analyzer.semanticStructures
  }
}
