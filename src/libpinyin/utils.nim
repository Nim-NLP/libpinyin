##
##  libpinyin - Library to deal with pinyin.
##  Ported from utils.py
##

import std/[sequtils, unicode, strutils]

proc shuffleRecur*(instr: seq[string]): seq[seq[string]] =
  if instr.len == 1:
    return @[instr]
  result = @[]
  for i in 0 ..< instr.len:
    let ch = instr[i]
    var recur = instr[0..<i] & instr[i+1..^1]
    for s in shuffleRecur(recur):
      result.add(ch & s)

proc shuffleAll*(instr: string): seq[string] =
  let runes = instr.toRunes.mapIt($it)
  result = @[]
  for output in shuffleRecur(runes):
    let s = output.join("")
    if s == instr:
      continue
    result.add(s)
