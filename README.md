# libpinyin

[![CI](https://github.com/Nim-NLP/libpinyin/actions/workflows/ci.yml/badge.svg)](https://github.com/Nim-NLP/libpinyin/actions/workflows/ci.yml)

A Nim port of the [libpinyin](https://github.com/libpinyin/libpinyin) code-generation scripts (`scripts2/`). It provides runtime access to pinyin/zhuyin linguistic data and can generate the same C lookup tables used by the upstream C++ library.

## Features

- **Full pinyin** syllable dictionary (410 syllables)
- **Zhuyin (bopomofo)** mappings and enums
- **Double pinyin** (shuangpin) support for 6 schemas: MSPY, ZRM, ABC, ZGPY, PYJJ, XHE
- **Bopomofo keyboard layouts**: STANDARD, HSU, ETEN, ETEN26, IBM, DACHEN-CP26, DVORAK variants
- **Pinyin ↔ Zhuyin ↔ Luoma pinyin** bidirectional lookups
- **Chewing key decomposition** (initial, middle, final)
- **C header generation** from `.h.in` templates (for rebuilding upstream tables)
- Lazy initialization — no CPU spike on `import`

## Installation

```bash
nimble install libpinyin
```

## Usage

### Runtime lookups

```nim
import libpinyin

# Pinyin → Zhuyin
echo toZhuyin("zhong")        # ㄓㄨㄥ
echo toZhuyin("zhong") == ""  # false

# Zhuyin → Pinyin
echo toPinyin("ㄓㄨㄥ")       # zhong

# Luoma (romanization) lookup
echo toLuomaPinyin("ㄓㄨㄥ")  # jhong

# Chewing decomposition
let (initial, middle, final) = getChewing("zhong")
# initial = "CHEWING_ZH"
# middle  = "CHEWING_ZERO_MIDDLE"
# final   = "PINYIN_ONG"

# Validity checks
echo isValidPinyin("qiong")   # true
echo isValidShengmu("zh")     # true
echo isValidYunmu("iong")     # true

# Double pinyin
echo doublePinyinToShengmu("MSPY", "v")   # zh
echo doublePinyinToYunmu("MSPY", "j")     # @["an"]
```

### Generate C headers

The upstream `libpinyin` build uses Python scripts to expand `.h.in` templates into C headers. This port can do the same:

```bash
# Using nimble task
nimble generateheader

# Or directly
nim c -r --path:src src/libpinyin/generateheader.nim template.h.in
```

Example:

```bash
./src/libpinyin/generateheader /path/to/pinyin_parser_table.h.in > pinyin_parser_table.h
```

## Performance

Release-build benchmarks on a typical laptop:

| Operation | Time |
|-----------|------|
| `initFullPinyinTable()` (one-time lazy init) | ~10 ms |
| `toZhuyin()` | ~38 ns/op |
| `Table` lookup | ~16 ns/op |
| `getChewing()` | ~515 ns/op |
| `genContentTable()` | ~77 µs |
| `genPinyinIndex()` | ~4.4 ms |

## Project Structure

```
src/libpinyin/
├── fullpinyin.nim         # Pinyin / shengmu / yunmu dictionaries
├── chewing.nim            # Zhuyin enums and ASCII maps
├── bopomofo.nim           # Bopomofo symbols & keyboard layouts
├── doublepinyin.nim       # Double-pinyin schemas
├── pyzymap.nim            # Pinyin ↔ Zhuyin ↔ Luoma mappings
├── options.nim            # Correction rules & fuzzy options
├── utils.nim              # Unicode-aware permutation helper
├── fullpinyintable.nim    # Full-pinyin table generation
├── doublepinyintable.nim  # Double-pinyin table generation
├── bopomofotable.nim      # Bopomofo table generation
├── specialtable.nim       # Divided / resplit table generation
├── zhuyin.nim             # Valid-zhuyin table generation
└── generateheader.nim     # CLI header generator
```

## Testing

```bash
nimble test
```

## License

MIT
