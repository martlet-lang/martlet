# Martlet

Compiler for Martlet, a verification-aware imperative language. [SPECIFICATION.md](SPECIFICATION.md) defines the language.

## Building

The compiler links [LLVM](https://llvm.org) through [llvm-swift](https://github.com/martlet-lang/llvm-swift), whose README explains how to install it. The package expects `llvm-swift` to be in the same folder as this one.

```sh
swift build
```

## Usage

```sh
martlet main.martlet --output main.o
```

The extension of each output path selects its format: `ll` for LLVM IR, `s` for assembly or `o` for an object file.
