import ArgumentParser
import LLVM
import Lexing
import SystemPackage

@main
struct MartletCommand: ParsableCommand {

  @Argument(
    help: ArgumentHelp("The paths to the source files.", valueName: "source-path"),
    completion: .file(extensions: ["martlet"]), transform: FilePath.init(_:))
  var sourcePaths: [FilePath]

  @Option(
    name: [.short, .customLong("output")],
    help: ArgumentHelp(
      "The paths where the output files are written, as LLVM IR ('ll'), assembly ('s') or an object file ('o').",
      valueName: "path"), completion: .file(extensions: ["ll", "s", "o"]),
    transform: FilePath.init(_:))
  var outputPaths: [FilePath]

  @Option(help: "The target triple.")
  var triple = llvmDefaultTargetTriple

  func run() throws {
    llvmInitializeTargetInfos()
    llvmInitializeTargets()
    llvmInitializeTargetMachineCodes()
    llvmInitializeAssemblyPrinters()
    let target: LLVMTarget
    do {
      target = try LLVMTarget(from: triple)
    } catch {
      throw StringError("Failed to find a target for '\(triple)': \(error)")
    }
    let targetMachine = LLVMTargetMachine(target: target, triple: triple)
    let contentsOfSourceFiles = try sourcePaths.map { path in
      do {
        return try readSourceFile(at: path)
      } catch {
        throw StringError("Failed to read '\(path)': \(error)")
      }
    }
    for (path, contents) in zip(sourcePaths, contentsOfSourceFiles) {
      try lex(contents, at: path)
    }
    let llvmModule = LLVMModule(
      triple: triple, dataLayout: targetMachine.makeDataLayout(), in: LLVMContext())
    for path in outputPaths {
      do {
        switch path.extension {
        case "ll":
          try llvmModule.writeIR(to: path)
        case "s":
          try targetMachine.write(llvmModule, to: path, as: .assembly)
        case "o":
          try targetMachine.write(llvmModule, to: path, as: .object)
        default:
          preconditionFailure(
            "The validated output path '\(path)' does not have extension \"ll\", \"s\" or \"o\"")
        }
      } catch {
        throw StringError("Failed to write '\(path)': \(error)")
      }
    }
  }

  func readSourceFile(at path: FilePath) throws -> String {
    let descriptor = try FileDescriptor.open(path, .readOnly)
    return try descriptor.closeAfter {
      var codeUnits = [] as [UInt8]
      var isAtEnd = false
      repeat {
        guard let fileSize = Int(exactly: try descriptor.stat().size) else {
          throw StringError("File is larger than \(Int.max) bytes")
        }
        if codeUnits.count < fileSize {
          codeUnits.reserveCapacity(fileSize)
          try codeUnits.append(addingCapacity: codeUnits.capacity - codeUnits.count) { span in
            try unsafe span.withUnsafeMutableBufferPointer { buffer, initializedCount in
              initializedCount = try unsafe descriptor.read(
                into: UnsafeMutableRawBufferPointer(buffer))
              if initializedCount == 0 {
                isAtEnd = true
              }
            }
          }
        } else {
          isAtEnd = true
        }
      } while !isAtEnd
      do throws(UTF8.ValidationError) {
        return String(copying: try UTF8Span(validating: codeUnits.span))
      } catch {
        let message =
          switch error.kind {
          case .invalidNonSurrogateCodePointByte:
            "UTF-8 validation failed: Invalid non-surrogate code point byte"
          case .overlongEncodingByte:
            "UTF-8 validation failed: Overlong encoding byte"
          case .surrogateCodePointByte:
            "UTF-8 validation failed: Surrogate code point byte"
          case .truncatedScalar:
            "UTF-8 validation failed: Truncated scalar"
          case .unexpectedContinuationByte:
            "UTF-8 validation failed: Unexpected continuation byte"
          default:
            "UTF-8 validation failed"
          }
        throw StringError(message)
      }
    }
  }

  func validate() throws {
    for path in sourcePaths {
      guard let `extension` = path.extension else {
        throw ValidationError(
          "Expected '\(path)' to have extension 'martlet', but it has no extension")
      }
      guard `extension` == "martlet" else {
        throw ValidationError(
          "Expected '\(path)' to have extension 'martlet', but it has extension '\(`extension`)'")
      }
    }
    guard !outputPaths.isEmpty else {
      throw ValidationError("Expected at least one output path")
    }
    for path in outputPaths {
      guard let `extension` = path.extension else {
        throw ValidationError(
          "Expected '\(path)' to have extension 'll', 's' or 'o', but it has no extension")
      }
      guard ["ll", "s", "o"].contains(`extension`) else {
        throw ValidationError(
          "Expected '\(path)' to have extension 'll', 's' or 'o', but it has extension '\(`extension`)'"
        )
      }
    }
  }

  static var configuration: CommandConfiguration {
    CommandConfiguration(
      commandName: "martlet",
      abstract: "Compiler for Martlet, a verification-aware imperative language.", version: "1.0.0",
      helpNames: .long)
  }
}

struct StringError: Error, CustomStringConvertible {

  var message: String

  init(_ message: String) {
    self.message = message
  }

  var description: String { message }
}
