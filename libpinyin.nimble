# Package

version       = "0.1.0"
author        = "bung87"
description   = "Nim port of libpinyin code generation scripts"
license       = "MIT"
srcDir        = "src"

# Dependencies

requires "nim >= 2.2.0"

task generateheader, "Generate C header from template":
  exec "nim c -r --path:src src/libpinyin/generateheader.nim"

