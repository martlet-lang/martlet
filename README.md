# Compiler for Martlet

Martlet is a verification-aware imperative language. This compiler uses [LLVM](https://llvm.org) to compile it to LLVM IR, assembly or object files.

Version 1.0.0 supports only source files that contain nothing but whitespace and line comments, which start with `//`.

## Installation

This package links LLVM through [llvm-swift](https://github.com/martlet-lang/llvm-swift), whose README explains how to install it.

## Usage

```sh
swift run martlet-compiler main.martlet --output main.o
```

The extension of each output path selects its format: `ll` for LLVM IR, `s` for assembly or `o` for an object file.
