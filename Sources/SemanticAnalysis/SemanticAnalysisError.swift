import SystemPackage
import Tokens

public struct SemanticAnalysisError: Hashable, Error {

  public enum Kind: Hashable, Sendable {
    case invalidRedeclaration(of: Identifier)
  }

  public let kind: Kind

  public let location: SourceLocation?

  @inlinable
  internal init(_kind: Kind, at location: SourceLocation?) {
    self.kind = _kind
    self.location = location
  }

  @inlinable
  public static func invalidRedeclaration(of name: Identifier, at location: SourceLocation?)
    -> SemanticAnalysisError
  {
    SemanticAnalysisError(_kind: .invalidRedeclaration(of: name), at: location)
  }
}

extension SemanticAnalysisError: CustomStringConvertible {

  @inlinable
  public var description: String {
    let kindDescription =
      switch kind {
      case .invalidRedeclaration(of: let name):
        "Invalid redeclaration of '\(name)'"
      }
    return if let location {
      "\(kindDescription) at line \(location.line), column \(location.column) in \(location.path)"
    } else { kindDescription }
  }
}

extension SemanticAnalysisError: CustomDebugStringConvertible {

  @inlinable
  public var debugDescription: String {
    let kindDescription = String(reflecting: kind)
    let locationDescription = String(reflecting: location)
    return
      "SemanticAnalysis.SemanticAnalysisError(kind: \(kindDescription), location: \(locationDescription))"
  }
}
