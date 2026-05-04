##
##  libpinyin - Library to deal with pinyin.
##  Ported from zhuyin.py
##

import std/[strutils, sequtils, tables, os, unicode]
export tables
import ./[chewing, pyzymap, fullpinyintable]

var
  zhuyinMaps*: Table[string, Table[string, Table[string, Table[string, bool]]]]

proc addValidZhuyin*(key: tuple[initial, middle, final, tone: string]) =
  var (initial, middle, final, tone) = key
  if initial notin zhuyinMaps:
    zhuyinMaps[initial] = initTable[string, Table[string, Table[string, bool]]]()
  var maps = zhuyinMaps[initial]

  if middle notin maps:
    maps[middle] = initTable[string, Table[string, bool]]()
  var maps2 = maps[middle]

  if final notin maps2:
    maps2[final] = initTable[string, bool]()
  var maps3 = maps2[final]

  if tone notin maps3:
    maps3[tone] = true

  maps2[final] = maps3
  maps[middle] = maps2
  zhuyinMaps[initial] = maps

proc computeZeroTone*() =
  for initial, middleMaps in zhuyinMaps.mpairs:
    for middle, finalMaps in middleMaps.mpairs:
      for final, toneMaps in finalMaps.mpairs:
        if toneMaps.len > 0:
          toneMaps["CHEWING_ZERO_TONE"] = true

proc isValidZhuyin*(key: tuple[initial, middle, final, tone: string]): bool =
  let (initial, middle, final, tone) = key
  if initial notin zhuyinMaps:
    return false
  let maps = zhuyinMaps[initial]
  if middle notin maps:
    return false
  let maps2 = maps[middle]
  if final notin maps2:
    return false
  let maps3 = maps2[final]
  return tone in maps3

proc ensureZhuyinInit()

proc genZhuyinTable*(): string =
  ensureZhuyinInit()
  var chewings = newSeq[string]()
  for x in fullpinyintable.contentTable:
    chewings.add(x.chewingKey)

  var entries: seq[string] = @[]
  for initial in ChewingInitialList:
    for middle in ChewingMiddleList:
      for final in ChewingFinalList:
        var zhuyin = ""
        let chewingkey = "ChewingKey(" & initial & ", " & middle & ", " & final & ")"
        var index = -1
        for i, c in chewings:
          if c == chewingkey:
            index = i
            break
        if index >= 0:
          zhuyin = fullpinyintable.contentTable[index].zhuyin
        else:
          zhuyin = chewingkey

        for tone in ChewingToneList:
          var line = ""
          if tone == "CHEWING_ZERO_TONE":
            line = "/* " & zhuyin & " */" & "\n"
          let key = (initial, middle, final, tone)
          if isValidZhuyin(key):
            line &= "TRUE"
          else:
            line &= "FALSE"
          entries.add(line)
  return entries.join(",\n")

proc getZhuyinKey*(zhuyin: string): tuple[initial, middle, final, tone: string] =
  var tone = "CHEWING_1"
  var z = zhuyin
  let runes = toRunes(z)
  if runes.len > 0:
    let lastChar = $runes[^1]
    if lastChar in ChewingAsciiToneMap:
      tone = ChewingAsciiToneMap[lastChar]
      z = toRunes(z)[0..^2].mapIt($it).join("")
  let pinyin = ZhuyinPinyinMap[z]
  let (initial, middle, final) = fullpinyintable.getChewing(pinyin)
  return (initial, middle, final, tone)

proc loadTable*(filename: string) =
  if not fileExists(filename):
    return
  for line in lines(filename):
    let parts = line.splitWhitespace(maxsplit = 1)
    if parts.len < 2: continue
    let zhuyins = parts[0]
    for zhuyin in zhuyins.split("'"):
      let key = getZhuyinKey(zhuyin)
      addValidZhuyin(key)

proc initZhuyin*(tsiTableFile = "tsi.table") =
  zhuyinMaps.clear()
  loadTable(tsiTableFile)
  computeZeroTone()

proc ensureZhuyinInit() =
  if zhuyinMaps.len == 0:
    initZhuyin()
