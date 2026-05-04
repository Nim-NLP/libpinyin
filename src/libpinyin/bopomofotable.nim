##
##  libpinyin - Library to deal with pinyin.
##  Ported from bopomofotable.py
##

import std/[algorithm, strutils, tables]
import ./bopomofo

proc escapeChar(ch: char): string =
  if ch == '\'' or ch == '\\':
    result = "\\" & $ch
  else:
    result = $ch
  result = "'" & result & "'"

proc genSymbols(keys: seq[string]; symbols: seq[string]): string =
  var items: seq[tuple[key, symbol: string]] = @[]
  for i, key in keys:
    items.add((key, symbols[i]))
  items.sort(proc(a, b: auto): int = cmp(a.key, b.key))
  var entries: seq[string] = @[]
  for (key, sym) in items:
    let k = escapeChar(key[0])
    let s = "\"" & sym & "\""
    entries.add("{" & alignLeft(k, 5) & ", " & s & "}")
  entries.add("{'\\0', NULL}")
  return entries.join(",\n")

proc genChewingSymbols*(scheme: string): string =
  let (begin, ending) = BopomofoSymbolRange
  let keys = BopomofoKeyboards[scheme][begin..<ending]
  let symbols = BopomofoSymbols[begin..<ending]
  return genSymbols(keys, symbols)

proc genChewingInitials*(scheme: string): string =
  let (begin, ending) = BopomofoInitialRange
  let keys = BopomofoKeyboards[scheme][begin..<ending]
  let symbols = BopomofoSymbols[begin..<ending]
  return genSymbols(keys, symbols)

proc genChewingMiddles*(scheme: string): string =
  let (begin, ending) = BopomofoMiddleRange
  let keys = BopomofoKeyboards[scheme][begin..<ending]
  let symbols = BopomofoSymbols[begin..<ending]
  return genSymbols(keys, symbols)

proc genChewingFinals*(scheme: string): string =
  let (begin, ending) = BopomofoFinalRange
  let keys = BopomofoKeyboards[scheme][begin..<ending]
  let symbols = BopomofoSymbols[begin..<ending]
  return genSymbols(keys, symbols)

proc genChewingTones*(scheme: string): string =
  let (begin, ending) = BopomofoToneRange
  let keys = BopomofoKeyboards[scheme][begin..<ending]
  var items: seq[tuple[key: string, tone: int]] = @[]
  for i, key in keys:
    items.add((key, i + 1))
  items.sort(proc(a, b: auto): int = cmp(a.key, b.key))
  var entries: seq[string] = @[]
  for (key, tone) in items:
    let k = escapeChar(key[0])
    entries.add("{" & alignLeft(k, 5) & ", " & $tone & "}")
  entries.add("{'\\0', 0}")
  return entries.join(",\n")
