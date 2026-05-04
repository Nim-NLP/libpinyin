##
##  libpinyin - Library to deal with pinyin.
##  Ported from chewing.py
##

import std/[tables, strutils]
export tables

type
  ChewingPair* = tuple[name: string, symbol: string]

const
  AsciiChewingInitialList* = [
    ("CHEWING_ZERO_INITIAL", ""),
    ("CHEWING_B", "ㄅ"),
    ("CHEWING_C", "ㄘ"),
    ("CHEWING_CH", "ㄔ"),
    ("CHEWING_D", "ㄉ"),
    ("CHEWING_F", "ㄈ"),
    ("CHEWING_H", "ㄏ"),
    ("CHEWING_G", "ㄍ"),
    ("CHEWING_K", "ㄎ"),
    ("CHEWING_J", "ㄐ"),
    ("CHEWING_M", "ㄇ"),
    ("CHEWING_N", "ㄋ"),
    ("CHEWING_L", "ㄌ"),
    ("CHEWING_R", "ㄖ"),
    ("CHEWING_P", "ㄆ"),
    ("CHEWING_Q", "ㄑ"),
    ("CHEWING_S", "ㄙ"),
    ("CHEWING_SH", "ㄕ"),
    ("CHEWING_T", "ㄊ"),
    ("PINYIN_W", ""),
    ("CHEWING_X", "ㄒ"),
    ("PINYIN_Y", ""),
    ("CHEWING_Z", "ㄗ"),
    ("CHEWING_ZH", "ㄓ"),
  ]

  AsciiChewingMiddleList* = [
    ("CHEWING_ZERO_MIDDLE", ""),
    ("CHEWING_I", "ㄧ"),
    ("CHEWING_U", "ㄨ"),
    ("CHEWING_V", "ㄩ"),
  ]

  AsciiChewingFinalList* = [
    ("CHEWING_ZERO_FINAL", ""),
    ("CHEWING_A", "ㄚ"),
    ("CHEWING_AI", "ㄞ"),
    ("CHEWING_AN", "ㄢ"),
    ("CHEWING_ANG", "ㄤ"),
    ("CHEWING_AO", "ㄠ"),
    ("CHEWING_E", "ㄝ"),
    ("INVALID_EA", ""),
    ("CHEWING_EI", "ㄟ"),
    ("CHEWING_EN", "ㄣ"),
    ("CHEWING_ENG", "ㄥ"),
    ("CHEWING_ER", "ㄦ"),
    ("CHEWING_NG", "ㄫ"),
    ("CHEWING_O", "ㄛ"),
    ("PINYIN_ONG", ""),
    ("CHEWING_OU", "ㄡ"),
    ("PINYIN_IN", ""),
    ("PINYIN_ING", ""),
  ]

  AsciiChewingToneList* = [
    ("CHEWING_ZERO_TONE", ""),
    ("CHEWING_1", " "),
    ("CHEWING_2", "ˊ"),
    ("CHEWING_3", "ˇ"),
    ("CHEWING_4", "ˋ"),
    ("CHEWING_5", "˙"),
  ]

let
  AsciiChewingInitialMap* = block:
    var t = initTable[string, string]()
    for (k, v) in AsciiChewingInitialList:
      if v.len > 0:
        t[k] = v
    t

  ChewingAsciiInitialMap* = block:
    var t = initTable[string, string]()
    for (k, v) in AsciiChewingInitialList:
      if v.len > 0:
        t[v] = k
    t

  AsciiChewingMiddleMap* = block:
    var t = initTable[string, string]()
    for (k, v) in AsciiChewingMiddleList:
      if v.len > 0:
        t[k] = v
    t

  ChewingAsciiMiddleMap* = block:
    var t = initTable[string, string]()
    for (k, v) in AsciiChewingMiddleList:
      if v.len > 0:
        t[v] = k
    t

  AsciiChewingFinalMap* = block:
    var t = initTable[string, string]()
    for (k, v) in AsciiChewingFinalList:
      if v.len > 0:
        t[k] = v
    t

  ChewingAsciiFinalMap* = block:
    var t = initTable[string, string]()
    for (k, v) in AsciiChewingFinalList:
      if v.len > 0:
        t[v] = k
    t

  AsciiChewingToneMap* = block:
    var t = initTable[string, string]()
    for (k, v) in AsciiChewingToneList:
      if v.len > 0:
        t[k] = v
    t

  ChewingAsciiToneMap* = block:
    var t = initTable[string, string]()
    for (k, v) in AsciiChewingToneList:
      if v.len > 0:
        t[v] = k
    t

  ChewingInitialList* = block:
    var r = newSeq[string]()
    for (k, _) in AsciiChewingInitialList:
      r.add(k)
    r

  ChewingMiddleList* = block:
    var r = newSeq[string]()
    for (k, _) in AsciiChewingMiddleList:
      r.add(k)
    r

  ChewingFinalList* = block:
    var r = newSeq[string]()
    for (k, _) in AsciiChewingFinalList:
      r.add(k)
    r

  ChewingToneList* = block:
    var r = newSeq[string]()
    for (k, _) in AsciiChewingToneList:
      r.add(k)
    r

proc genEntries*(items: seq[string]; lastEnum, numEnum: string): string =
  var entries: seq[string] = @[]
  for i, item in items:
    entries.add("$1 = $2" % [item, $i])
  entries.add("$1 = $2" % [lastEnum, items[^1]])
  entries.add("$1 = $2 + 1" % [numEnum, lastEnum])
  return entries.join(",\n")

proc genInitials*(): string =
  genEntries(ChewingInitialList, "CHEWING_LAST_INITIAL", "CHEWING_NUMBER_OF_INITIALS")

proc genMiddles*(): string =
  genEntries(ChewingMiddleList, "CHEWING_LAST_MIDDLE", "CHEWING_NUMBER_OF_MIDDLES")

proc genFinals*(): string =
  genEntries(ChewingFinalList, "CHEWING_LAST_FINAL", "CHEWING_NUMBER_OF_FINALS")

proc genTones*(): string =
  genEntries(ChewingToneList, "CHEWING_LAST_TONE", "CHEWING_NUMBER_OF_TONES")
