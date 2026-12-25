# Martlet specification

This document defines the Martlet language. Each section gives the grammar of a construct, then explains how to use it.

## Notation

| Notation     | Meaning                                                |
| ------------ | ------------------------------------------------------ |
| `"a"`        | The exact text `a`                                     |
| `"a"…"z"`    | Any one ASCII character from `a` to `z`                |
| `x y`        | `x` followed immediately by `y`                        |
| `x \| y`     | Either `x` or `y`                                      |
| `x*`         | `x` repeated zero or more times                        |
| `x except y` | Any text that matches `x` but does not match `y`       |
| `<text>`     | Whatever the text between the angle brackets describes |

A character is a Unicode extended grapheme cluster, which is what a reader sees as one character. It can be made of several code points. For example, a letter followed by a combining accent is one character, and so is a carriage return followed by a line feed.

## Source files

```text
source-file = (whitespace | line-comment)*
```

A Martlet source file has the extension `.martlet` and is encoded as UTF-8, without a byte order mark.

In this version of Martlet, a source file contains only whitespace and line comments. An empty file is valid. Anything else is an error, including an [identifier](#identifiers) outside a comment.

This is a complete source file:

```text
// Nothing is declared here yet.

    // Comments can be indented.
```

## Whitespace

```text
whitespace = <a character whose first code point has the Unicode property White_Space>
newline    = <a line feed, carriage return, carriage return followed by line feed,
              vertical tab, form feed, U+0085, U+2028 or U+2029>
```

Whitespace includes spaces, tabs and newlines. Every newline is also whitespace. Outside comments, whitespace can appear anywhere in a source file and in any amount, and indentation has no meaning.

Invisible characters that Unicode does not class as whitespace, such as the zero-width space U+200B, are errors outside comments.

## Line comments

```text
line-comment = "//" (character except newline)*
character    = <any character>
```

A line comment starts with `//` and continues to the end of the line or the end of the file. It can start anywhere on a line, and it can contain any text. The compiler ignores it.

```text
// This is a comment.
//This is too.
/// So is this, and the third slash has no special meaning.
// A comment can contain // more slashes, or any Unicode text: café, 日本語.
```

To write a comment over several lines, start each line with `//`. There are no block comments, so `/* text */` is an error. A single `/` is also an error.

## Identifiers

An identifier is a name written in source code, such as the name of a function or a variable. This section defines which names are valid, but no construct uses them yet, so identifiers cannot appear in a source file in this version of Martlet.

```text
identifier           = identifier-head identifier-character*
identifier-head      = "a"…"z" | "A"…"Z" | "_"
identifier-character = identifier-head | "0"…"9"
```

An identifier starts with an ASCII letter or an underscore. Any number of ASCII letters, digits and underscores can follow. There is no limit on its length.

These are all identifiers:

```text
x
total
bitwiseOr
Integer32
_storage
snake_case
_
```

These are not:

| Text        | Reason                                         |
| ----------- | ---------------------------------------------- |
| `2nd`       | It starts with a digit.                        |
| `file-name` | It contains a hyphen.                          |
| `two words` | It contains a space, so it is two identifiers. |
| `café`      | It contains `é`, which is not an ASCII letter. |

Identifiers are case-sensitive, so `total`, `Total` and `TOTAL` are three different names.

An identifier extends as far as possible. `returnValue` is therefore one identifier, not `return` followed by `Value`.
