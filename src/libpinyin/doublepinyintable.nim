##
##  libpinyin - Library to deal with pinyin.
##  Ported from doublepinyintable.py
##

import std/[strutils, tables, algorithm]
import ./[doublepinyin, fullpinyin]

proc genShengmuTable*(scheme: string): string =
  let sheng = ShuangpinSchemas[scheme][0]
  var entries: seq[string] = @[]
  for c in "abcdefghijklmnopqrstuvwxyz;":
    let key = $c
    var sh = "NULL"
    if key in sheng:
      sh = "\"" & sheng[key] & "\""
    entries.add("{" & alignLeft(sh, 5) & "} /* " & key.toUpperAscii & " */")
  return entries.join(",\n")

proc genYunmuTable*(scheme: string): string =
  let yun = ShuangpinSchemas[scheme][1]
  var entries: seq[string] = @[]
  for c in "abcdefghijklmnopqrstuvwxyz;":
    let key = $c
    var y1 = "NULL"
    var y2 = "NULL"
    if key in yun:
      let y = yun[key]
      if y.len >= 1:
        y1 = "\"" & y[0] & "\""
      if y.len >= 2:
        y2 = "\"" & y[1] & "\""
    entries.add("{{" & alignLeft(y1, 7) & ", " & alignLeft(y2, 7) & "}} /* " & key.toUpperAscii & " */")
  return entries.join(",\n")

proc genFallbackTable2*(scheme: string): string =
  let yun = ShuangpinSchemas[scheme][1]
  var entries: seq[string] = @[]
  for yunmu in sorted(fullpinyin.yunmuList(), system.cmp[string]):
    if yunmu notin fullpinyin.pinyinList():
      continue
    let char1 = $yunmu[0]
    var char2: string = ""
    for k, v in yun.pairs:
      if v.len == 1:
        if yunmu == v[0]:
          char2 = k
      elif v.len >= 2:
        if yunmu == v[0] or yunmu == v[1]:
          char2 = k
    assert char2.len > 0
    let index = char1 & char2
    entries.add("{\"" & index & "\", \"" & yunmu & "\"}")
  entries.add("{NULL, NULL}")
  return entries.join(",\n")

proc genFallbackTable3*(scheme: string): string =
  let yun = ShuangpinSchemas[scheme][1]
  var entries: seq[string] = @[]
  for yunmu in sorted(fullpinyin.yunmuList(), system.cmp[string]):
    if yunmu notin fullpinyin.pinyinList():
      continue
    if yunmu.len == 2:
      entries.add("{\"" & yunmu & "\", \"" & yunmu & "\"}")
      continue
    let char1 = $yunmu[0]
    var char2: string = ""
    for k, v in yun.pairs:
      if v.len == 1:
        if yunmu == v[0]:
          char2 = k
      elif v.len >= 2:
        if yunmu == v[0] or yunmu == v[1]:
          char2 = k
    assert char2.len > 0
    let index = char1 & char2
    entries.add("{\"" & index & "\", \"" & yunmu & "\"}")
  entries.add("{NULL, NULL}")
  return entries.join(",\n")
