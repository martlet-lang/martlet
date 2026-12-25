# Compiler for Martlet

Martlet is a verification-aware imperative language. This compiler uses [LLVM](https://llvm.org) to compile it to LLVM IR, assembly or object files.

Version 1.1.0 supports only type declarations with no members, and line comments, which start with `//`:

```
public external structure Point {}

private enumeration Direction {}

public protocol Shape {}
```

Every type is either `public` or `private`. Enumerations and structures can also be `external`.

Each declaration must start on a new line. Two types in the same file can't share a name, and a public type can't share its name with any type in another file. The standard library declares the public types `Integer`, `Integer32`, `IntegerLiteral` and `UnsignedInteger64`, so source files can't use those names for their own types.

## Installation

This package links LLVM through [llvm-swift](https://github.com/martlet-lang/llvm-swift), whose README explains how to install it.

## Usage

```sh
swift run martlet-compiler main.martlet --output main.o
```

The extension of each output path selects its format: `ll` for LLVM IR, `s` for assembly or `o` for an object file.
