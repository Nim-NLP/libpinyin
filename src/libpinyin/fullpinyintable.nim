##
##  libpinyin - Library to deal with pinyin.
##  Ported from fullpinyintable.py
##

import std/[sequtils, algorithm, strutils, sets, tables, hashes, unicode]
import ./[fullpinyin, chewing, pyzymap, options, utils]

let
  pinyinList = sorted(toSeq(PinyinZhuyinMap.keys), system.cmp[string])
  shengmuListLocal = sorted(fullpinyin.shengmuList(), system.cmp[string])

proc checkPinyinZhuyinMap*() =
  for pinyinKey in fullpinyin.pinyinList():
    if pinyinKey notin pinyinList:
      echo "pinyin ", pinyinKey, " has no chewing mapping"

proc getChewing*(pinyin: string): tuple[initial, middle, final: string] =
  var initial = "CHEWING_ZERO_INITIAL"
  var middle = "CHEWING_ZERO_MIDDLE"
  var final = "CHEWING_ZERO_FINAL"
  assert pinyin.len > 0
  assert pinyin in PinyinZhuyinMap

  if pinyin[0] == 'w':
    initial = "PINYIN_W"
  if pinyin[0] == 'y':
    initial = "PINYIN_Y"

  let zhuyin = PinyinZhuyinMap[pinyin]

  if pinyin in ZhuyinSpecialInitialSetInPinyinForm:
    middle = "CHEWING_I"

  for ch in zhuyin.runes:
    let s = $ch
    if s in ChewingAsciiInitialMap:
      initial = ChewingAsciiInitialMap[s]
    if s in ChewingAsciiMiddleMap:
      middle = ChewingAsciiMiddleMap[s]
    if s in ChewingAsciiFinalMap:
      final = ChewingAsciiFinalMap[s]
    if s == "ㄜ":
      final = "CHEWING_E"

  let postProcessRules = {
    ("CHEWING_U", "CHEWING_ENG"): ("CHEWING_ZERO_MIDDLE", "PINYIN_ONG"),
    ("CHEWING_V", "CHEWING_ENG"): ("CHEWING_I", "PINYIN_ONG"),
    ("CHEWING_I", "CHEWING_EN"): ("CHEWING_ZERO_MIDDLE", "PINYIN_IN"),
    ("CHEWING_I", "CHEWING_ENG"): ("CHEWING_ZERO_MIDDLE", "PINYIN_ING"),
  }.toTable

  if (middle, final) in postProcessRules:
    (middle, final) = postProcessRules[(middle, final)]

  return (initial, middle, final)

iterator genPinyins*(): tuple[correct, wrong, zhuyin: string; flags: seq[string]; chewingKey: tuple[initial, middle, final: string]; distance: int] =
  let distance = 0
  for pinyin in pinyinList:
    var flags: seq[string] = @[]
    if pinyin in PinyinZhuyinMap:
      flags.add("IS_ZHUYIN")
    if pinyin in fullpinyin.pinyinList() or pinyin in fullpinyin.shengmuList():
      flags.add("IS_PINYIN")
    if pinyin in shengmuListLocal:
      flags.add("PINYIN_INCOMPLETE")
    let zhuyin = PinyinZhuyinMap[pinyin]
    if zhuyin in ChewingAsciiInitialMap and pinyin notin ZhuyinSpecialInitialSetInPinyinForm:
      flags.add("ZHUYIN_INCOMPLETE")
    yield (pinyin, pinyin, zhuyin, flags, getChewing(pinyin), distance)

proc getShengmuChewing*(shengmu: string): tuple[initial, middle, final: string] =
  assert shengmu in shengmuListLocal, "Expected shengmu here."
  let chewingKey = "CHEWING_" & shengmu.toUpperAscii
  if chewingKey in AsciiChewingInitialMap:
    result.initial = chewingKey
  else:
    result.initial = "PINYIN_" & shengmu.toUpperAscii
  result.middle = "CHEWING_ZERO_MIDDLE"
  result.final = "CHEWING_ZERO_FINAL"

iterator genShengmu*(): tuple[correct, wrong, zhuyin: string; flags: seq[string]; chewingKey: tuple[initial, middle, final: string]; distance: int] =
  let distance = 0
  for shengmu in shengmuListLocal:
    if shengmu in pinyinList:
      continue
    var flags = @["IS_PINYIN", "PINYIN_INCOMPLETE"]
    let ck = getShengmuChewing(shengmu)
    var chewingInitial = ck.initial
    if chewingInitial in AsciiChewingInitialMap:
      chewingInitial = AsciiChewingInitialMap[chewingInitial]
    yield (shengmu, shengmu, chewingInitial, flags, ck, distance)

iterator genCorrects*(): tuple[correct, wrong, zhuyin: string; flags: seq[string]; chewingKey: tuple[initial, middle, final: string]; distance: int] =
  for (correct, wrong, distance) in AutoCorrect:
    var flags = @["IS_PINYIN", "PINYIN_CORRECT_" & wrong.toUpperAscii & "_" & correct.toUpperAscii]
    for pinyin in pinyinList:
      if pinyin.endswith(correct) and pinyin != correct:
        let zhuyin = PinyinZhuyinMap[pinyin]
        let wrongPinyin = pinyin.replace(correct, wrong)
        yield (pinyin, wrongPinyin, zhuyin, flags, getChewing(pinyin), distance)

iterator genUtoV*(): tuple[correct, wrong, zhuyin: string; flags: seq[string]; chewingKey: tuple[initial, middle, final: string]; distance: int] =
  for (correct, wrong, flag, distance) in AutoCorrectExt:
    var flags = @["IS_PINYIN", "PINYIN_CORRECT_V_U"]
    let pinyin = correct
    let zhuyin = PinyinZhuyinMap[pinyin]
    yield (correct, wrong, zhuyin, flags, getChewing(pinyin), distance)

iterator genFuzzyCorrects*(): tuple[correct, wrong, zhuyin: string; flags: seq[string]; chewingKey: tuple[initial, middle, final: string]; distance: int] =
  for (correct, wrong, flag, distance) in FuzzyCorrects:
    var flags = @["IS_PINYIN", flag]
    let pinyin = correct
    let zhuyin = PinyinZhuyinMap[pinyin]
    yield (correct, wrong, zhuyin, flags, getChewing(pinyin), distance)

iterator genPinyinList*(): tuple[correct, wrong, zhuyin: string; flags: seq[string]; chewingKey: tuple[initial, middle, final: string]; distance: int] =
  for p in genPinyins():
    yield p
  for p in genShengmu():
    yield p
  for p in genCorrects():
    yield p
  for p in genUtoV():
    yield p
  for p in genFuzzyCorrects():
    yield p

# Global tables
var
  contentTable*: seq[tuple[pinyin, zhuyin, luoma, secondary, chewingKey: string]]
  pinyinIndex*: seq[tuple[wrong, flags, correct: string; distance: int]]
  zhuyinIndex*: seq[tuple[zhuyin, flags: string]]
  shuffleZhuyinIndex*: seq[tuple[shuffle, flags, correct: string]]
  luomaPinyinIndex*: seq[tuple[luoma, flags: string]]
  secondaryZhuyinIndex*: seq[tuple[secondary, flags: string]]
  hsuZhuyinIndex*: seq[tuple[wrong, flags, correct: string]]
  eten26ZhuyinIndex*: seq[tuple[wrong, flags, correct: string]]

proc filterPinyinList*() =
  for (correct, wrong, zhuyin, flags, chewingKey, distance) in genPinyinList():
    var luoma: string = ""
    var secondary: string = ""

    if zhuyin in ZhuyinLuomaPinyinMap:
      luoma = ZhuyinLuomaPinyinMap[zhuyin]
    if zhuyin in ZhuyinSecondaryZhuyinMap:
      secondary = ZhuyinSecondaryZhuyinMap[zhuyin]

    let flagsStr = flags.join("|")
    let ckStr = "ChewingKey(" & chewingKey.initial & ", " & chewingKey.middle & ", " & chewingKey.final & ")"

    contentTable.add((correct, zhuyin, luoma, secondary, ckStr))

    if "IS_PINYIN" in flags:
      pinyinIndex.add((wrong, flagsStr, correct, distance))
    if correct != wrong:
      continue
    if luoma.len > 0:
      luomaPinyinIndex.add((luoma, "IS_PINYIN"))
    if secondary.len > 0:
      secondaryZhuyinIndex.add((secondary, "IS_PINYIN"))
    if "IS_ZHUYIN" in flags:
      zhuyinIndex.add((zhuyin, flagsStr))

proc handleRules*(zhuyin: string; corrects: seq[tuple[correct, wrong: string]]): seq[string] =
  result = @[]
  for (correct, wrong) in corrects:
    if '*' notin correct:
      if correct == zhuyin:
        result.add(wrong)
    elif correct.endswith("*"):
      let starts = correct[0..^2]
      if zhuyin.startswith(starts):
        let remained = zhuyin[starts.len..^1]
        let newstr = wrong[0..^2] & remained
        result.add(newstr)

proc handleSpecialRules*(zhuyin: string; corrects: seq[tuple[correct, wrong: string]]): seq[string] =
  result = @[]
  if "ㄧ" in zhuyin: return
  if "ㄨ" in zhuyin: return
  if "ㄩ" in zhuyin: return
  return handleRules(zhuyin, corrects)

proc checkRule*(correct, wrong: string) =
  if '*' notin correct:
    assert '*' notin wrong
  elif correct.endswith("*"):
    assert wrong.endswith("*")
  else:
    assert false, "unknown rule format"

proc checkRules*(rules, specials: seq[tuple[correct, wrong: string]]) =
  for (correct, wrong) in rules:
    checkRule(correct, wrong)
  for (correct, wrong) in specials:
    assert '*' in correct
    checkRule(correct, wrong)

proc populateMoreZhuyinIndex*() =
  for (zhuyin, flags) in zhuyinIndex:
    let correct = zhuyin
    var matches = handleRules(zhuyin, toSeq(HsuCorrect.items))
    matches.add(handleSpecialRules(zhuyin, toSeq(HsuCorrectSpecial.items)))
    for wrong in matches:
      let newflags = flags & "|ZHUYIN_CORRECT_HSU"
      hsuZhuyinIndex.add((wrong, newflags, correct))

    var matches2 = handleRules(zhuyin, toSeq(Eten26Correct.items))
    matches2.add(handleSpecialRules(zhuyin, toSeq(Eten26CorrectSpecial.items)))
    for wrong in matches2:
      let newflags = flags & "|ZHUYIN_CORRECT_ETEN26"
      eten26ZhuyinIndex.add((wrong, newflags, correct))

  var hsuSet = initHashSet[string]()
  for x in hsuZhuyinIndex:
    hsuSet.incl(x.wrong)
  for (zhuyin, flags) in zhuyinIndex:
    if zhuyin notin hsuSet:
      hsuZhuyinIndex.add((zhuyin, flags, zhuyin))

  var etenSet = initHashSet[string]()
  for x in eten26ZhuyinIndex:
    etenSet.incl(x.wrong)
  for (zhuyin, flags) in zhuyinIndex:
    if zhuyin notin etenSet:
      eten26ZhuyinIndex.add((zhuyin, flags, zhuyin))

  var shuffleSet = initHashSet[string]()
  for (zhuyin, flags) in zhuyinIndex:
    let correct = zhuyin
    shuffleZhuyinIndex.add((zhuyin, flags, correct))
    shuffleSet.incl(zhuyin)
    let newflags = flags & "|ZHUYIN_CORRECT_SHUFFLE"
    for shuffle in shuffleAll(zhuyin):
      if shuffle notin shuffleSet:
        shuffleSet.incl(shuffle)
        shuffleZhuyinIndex.add((shuffle, newflags, correct))

proc sortAll*() =
  contentTable = deduplicate(contentTable)
  pinyinIndex = deduplicate(pinyinIndex)
  zhuyinIndex = deduplicate(zhuyinIndex)
  shuffleZhuyinIndex = deduplicate(shuffleZhuyinIndex)
  luomaPinyinIndex = deduplicate(luomaPinyinIndex)
  secondaryZhuyinIndex = deduplicate(secondaryZhuyinIndex)
  hsuZhuyinIndex = deduplicate(hsuZhuyinIndex)
  eten26ZhuyinIndex = deduplicate(eten26ZhuyinIndex)

  contentTable.sort(proc(a, b: auto): int = cmp(a.pinyin, b.pinyin))
  contentTable.insert(("", "", "", "", "ChewingKey()"), 0)
  pinyinIndex.sort(proc(a, b: auto): int = cmp(a.wrong, b.wrong))
  zhuyinIndex.sort(proc(a, b: auto): int = cmp(a.zhuyin, b.zhuyin))
  shuffleZhuyinIndex.sort(proc(a, b: auto): int = cmp(a.shuffle, b.shuffle))
  luomaPinyinIndex.sort(proc(a, b: auto): int = cmp(a.luoma, b.luoma))
  secondaryZhuyinIndex.sort(proc(a, b: auto): int = cmp(a.secondary, b.secondary))
  hsuZhuyinIndex.sort(proc(a, b: auto): int = cmp(a.wrong, b.wrong))
  eten26ZhuyinIndex.sort(proc(a, b: auto): int = cmp(a.wrong, b.wrong))

proc getShengYun*(pinyin: string): tuple[shengmu, yunmu: string] =
  if pinyin.len == 0:
    return ("", "")
  if pinyin == "ng":
    return ("", "ng")
  for i in countdown(min(2, pinyin.len), 1):
    let s = pinyin[0..<i]
    if s in shengmuListLocal:
      return (s, pinyin[i..^1])
  return ("", pinyin)

proc ensureInit()

proc genContentTable*(): string =
  ensureInit()
  var entries: seq[string] = @[]
  for (pinyin, zhuyin, luoma, secondary, chewingKey) in contentTable:
    let (shengmu, yunmu) = getShengYun(pinyin)
    entries.add("{\"" & pinyin & "\", \"" & shengmu & "\", \"" & yunmu & "\", \"" & zhuyin & "\", \"" & luoma & "\", \"" & secondary & "\", " & chewingKey & "}")
  return entries.join(",\n")

proc genPinyinIndex*(): string =
  ensureInit()
  var entries: seq[string] = @[]
  for (wrong, flags, correct, distance) in pinyinIndex:
    var index = -1
    for i, x in contentTable:
      if x.pinyin == correct:
        index = i
        break
    entries.add("{\"" & wrong & "\", " & flags & ", " & $index & ", " & $distance & "}")
  return entries.join(",\n")

proc genLuomaPinyinIndex*(): string =
  ensureInit()
  var entries: seq[string] = @[]
  for (luoma, flags) in luomaPinyinIndex:
    var index = -1
    for i, x in contentTable:
      if x.luoma == luoma:
        index = i
        break
    entries.add("{\"" & luoma & "\", " & flags & ", " & $index & "}")
  return entries.join(",\n")

proc genSecondaryZhuyinIndex*(): string =
  ensureInit()
  var entries: seq[string] = @[]
  for (secondary, flags) in secondaryZhuyinIndex:
    var index = -1
    for i, x in contentTable:
      if x.secondary == secondary:
        index = i
        break
    entries.add("{\"" & secondary & "\", " & flags & ", " & $index & "}")
  return entries.join(",\n")

proc genZhuyinIndex*(): string =
  ensureInit()
  var entries: seq[string] = @[]
  for (shuffle, flags, correct) in shuffleZhuyinIndex:
    let pinyin = ZhuyinPinyinMap[correct]
    var index = -1
    for i, x in contentTable:
      if x.pinyin == pinyin:
        index = i
        break
    entries.add("{\"" & shuffle & "\", " & flags & ", " & $index & "}")
  return entries.join(",\n")

proc genHsuZhuyinIndex*(): string =
  ensureInit()
  var entries: seq[string] = @[]
  for (wrong, flags, correct) in hsuZhuyinIndex:
    let pinyin = ZhuyinPinyinMap[correct]
    var index = -1
    for i, x in contentTable:
      if x.pinyin == pinyin:
        index = i
        break
    entries.add("{\"" & wrong & "\" /* \"" & pinyin & "\" */, " & flags & ", " & $index & "}")
  return entries.join(",\n")

proc genEten26ZhuyinIndex*(): string =
  ensureInit()
  var entries: seq[string] = @[]
  for (wrong, flags, correct) in eten26ZhuyinIndex:
    let pinyin = ZhuyinPinyinMap[correct]
    var index = -1
    for i, x in contentTable:
      if x.pinyin == pinyin:
        index = i
        break
    entries.add("{\"" & wrong & "\" /* \"" & pinyin & "\" */, " & flags & ", " & $index & "}")
  return entries.join(",\n")

proc genTableIndexForChewingKey*(): string =
  ensureInit()
  var chewings = newSeq[string]()
  for x in contentTable:
    chewings.add(x.chewingKey)

  var entries: seq[string] = @[]
  for initial in ChewingInitialList:
    for middle in ChewingMiddleList:
      for final in ChewingFinalList:
        let chewingkey = "ChewingKey(" & initial & ", " & middle & ", " & final & ")"
        var index = -1
        for i, c in chewings:
          if c == chewingkey:
            index = i
            break
        entries.add(alignLeft($index, 7) & " /* " & chewingkey & " */")
  return entries.join(",\n")

proc initFullPinyinTable*() =
  if contentTable.len > 0:
    return
  filterPinyinList()
  checkRules(toSeq(HsuCorrect.items), toSeq(HsuCorrectSpecial.items))
  checkRules(toSeq(Eten26Correct.items), toSeq(Eten26CorrectSpecial.items))
  populateMoreZhuyinIndex()
  sortAll()

proc ensureInit() =
  if contentTable.len == 0:
    initFullPinyinTable()
