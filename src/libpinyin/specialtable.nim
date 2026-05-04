##
##  libpinyin - Library to deal with pinyin.
##  Ported from specialtable.py
##

import std/[strutils, algorithm, tables, os]
export tables
import ./[fullpinyin, fullpinyintable]

var
  phraseDict*: Table[string, int]
  dividedList*: seq[tuple[pinyinKey: string; origFreq: int; firstKey, secondKey: string; newFreq: int]]
  resplitList*: seq[tuple[origFirstKey, origSecondKey: string; origFreq: int; newFirstKey, newSecondKey: string; newFreq: int]]

proc loadPhrase*(filename: string) =
  if not fileExists(filename):
    return
  for line in lines(filename):
    let parts = line.splitWhitespace(maxsplit = 1)
    if parts.len < 2: continue
    let pinyinStr = parts[0]
    var freq = parseInt(parts[1])
    if freq == 0: continue
    if "'" in pinyinStr:
      let pair = pinyinStr.split("'", maxsplit = 1)
      let key = pair[0] & "'" & pair[1]
      phraseDict[key] = freq
    else:
      phraseDict[pinyinStr] = freq

proc genAllDivided*(): seq[tuple[pinyinKey, firstKey, secondKey: string]] =
  let pList = sorted(fullpinyin.pinyinList(), system.cmp[string])
  result = @[]
  for pinyinKey in pList:
    for firstKey in pList:
      if pinyinKey.len <= firstKey.len:
        continue
      if not pinyinKey.startswith(firstKey):
        continue
      let secondKey = pinyinKey[firstKey.len..^1]
      if secondKey in pList:
        result.add((pinyinKey, firstKey, secondKey))

proc filterDivided*(): seq[tuple[pinyinKey: string; origFreq: int; firstKey, secondKey: string; newFreq: int]] =
  result = @[]
  for (pinyinKey, firstKey, secondKey) in genAllDivided():
    let dictKey = firstKey & "'" & secondKey
    if dictKey notin phraseDict:
      continue
    var origFreq = 0
    if pinyinKey in phraseDict:
      origFreq = phraseDict[pinyinKey]
    let newFreq = phraseDict[dictKey]
    result.add((pinyinKey, origFreq, firstKey, secondKey, newFreq))

proc genAllResplit*(): seq[tuple[pinyinKey, yun: string; firstKey, newPinyinKey: string]] =
  let pList = sorted(fullpinyin.pinyinList(), system.cmp[string])
  let yList = sorted(fullpinyin.yunmuList(), system.cmp[string])
  result = @[]
  for pinyinKey in pList:
    if pinyinKey[^1] in ['n', 'g', 'r']:
      for yun in yList:
        if yun notin pList:
          continue
        if pinyinKey[0..^2] notin pList:
          continue
        let newPinyinKey = $pinyinKey[^1] & yun
        if newPinyinKey in pList:
          result.add((pinyinKey, yun, pinyinKey[0..^2], newPinyinKey))

proc filterResplit*(): seq[tuple[origFirstKey, origSecondKey: string; origFreq: int; newFirstKey, newSecondKey: string; newFreq: int]] =
  result = @[]
  for (origFirstKey, origSecondKey, newFirstKey, newSecondKey) in genAllResplit():
    let dictKey = newFirstKey & "'" & newSecondKey
    if dictKey notin phraseDict:
      continue
    var origFreq = 0
    let origDictKey = origFirstKey & "'" & origSecondKey
    if origDictKey in phraseDict:
      origFreq = phraseDict[origDictKey]
    let newFreq = phraseDict[dictKey]
    result.add((newFirstKey, newSecondKey, origFreq, origFirstKey, origSecondKey, newFreq))

proc sortAll*() =
  dividedList.sort(proc(a, b: auto): int = cmp(a.pinyinKey, b.pinyinKey))
  resplitList.sort(proc(a, b: auto): int =
    let c = cmp(a.origFirstKey, b.origFirstKey)
    if c != 0: return c
    return cmp(a.origSecondKey, b.origSecondKey)
  )

proc getChewingKey*(pinyin: string): string =
  for item in fullpinyintable.contentTable:
    if pinyin == item.pinyin:
      return item.chewingKey
  return ""

proc ensureSpecialInit()

proc genDividedTable*(): string =
  ensureSpecialInit()
  var entries: seq[string] = @[]
  for (pinyinKey, origFreq, firstKey, secondKey, newFreq) in dividedList:
    if origFreq >= newFreq:
      assert origFreq > 0, "Expected orig_freq > 0 here."
    let entry = "{\"" & pinyinKey & "\", " & getChewingKey(pinyinKey) & ", " & $origFreq & ", {\"" & firstKey & "\", \"" & secondKey & "\"}, {" & getChewingKey(firstKey) & ", " & getChewingKey(secondKey) & "}, " & $newFreq & "}"
    entries.add(entry)
  return entries.join(",\n")

proc genResplitTable*(): string =
  ensureSpecialInit()
  var entries: seq[string] = @[]
  for (origFirstKey, origSecondKey, origFreq, newFirstKey, newSecondKey, newFreq) in resplitList:
    if origFreq >= newFreq:
      assert origFreq > 0, "Expected orig_freq > 0 here."
    let entry = "{{\"" & origFirstKey & "\", \"" & origSecondKey & "\"}, {" & getChewingKey(origFirstKey) & ", " & getChewingKey(origSecondKey) & "}, " & $origFreq & ", {\"" & newFirstKey & "\", \"" & newSecondKey & "\"}, {" & getChewingKey(newFirstKey) & ", " & getChewingKey(newSecondKey) & "}, " & $newFreq & "}"
    entries.add(entry)
  return entries.join(",\n")

proc initSpecialTable*(pinyinsFile = "pinyins.txt"; specialsFile = "specials.txt") =
  phraseDict.clear()
  dividedList.setLen(0)
  resplitList.setLen(0)
  loadPhrase(pinyinsFile)
  loadPhrase(specialsFile)
  dividedList = filterDivided()
  resplitList = filterResplit()
  sortAll()

proc ensureSpecialInit() =
  if dividedList.len == 0 and resplitList.len == 0:
    initSpecialTable()
