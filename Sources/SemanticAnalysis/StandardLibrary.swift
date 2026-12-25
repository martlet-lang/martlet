import Syntax
import Tokens

@inlinable
internal var _syntacticStandardLibrary: SyntacticModule {
  SyntacticModule {
    SyntacticDeclaration.structure("Integer32", accessLevel: .public, isExternal: true)
    SyntacticDeclaration.structure("UnsignedInteger64", accessLevel: .public, isExternal: true)
    SyntacticDeclaration.protocol("Integer", accessLevel: .public)
    SyntacticDeclaration.structure("IntegerLiteral", accessLevel: .public)
  }
}
