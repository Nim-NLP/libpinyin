import unittest, std/strutils
import libpinyin

test "pinyin dict contains expected entries":
  check PinyinDict["zhong"] == 401
  check ShengmuDict["zh"] == 15
  check YunmuDict["ang"] == 4

test "chewing maps are populated":
  check ChewingAsciiInitialMap["ㄅ"] == "CHEWING_B"
  check AsciiChewingInitialMap["CHEWING_B"] == "ㄅ"

test "zhuyin pinyin map works":
  check ZhuyinPinyinMap["ㄓㄨㄥ"] == "zhong"
  check PinyinZhuyinMap["zhong"] == "ㄓㄨㄥ"

test "double pinyin schemas exist":
  check "MSPY" in ShuangpinSchemas
  check "ZRM" in ShuangpinSchemas

test "shuffle_all generates permutations":
  let perms = shuffleAll("abc")
  check perms.len == 5
  check "abc" notin perms

test "fullpinyintable content_table is populated":
  initFullPinyinTable()
  check contentTable.len > 0
  check contentTable[0].pinyin == ""

test "getChewing returns correct components":
  let (initial, middle, final) = getChewing("zhong")
  check initial == "CHEWING_ZH"
  check middle == "CHEWING_ZERO_MIDDLE"
  check final == "PINYIN_ONG"

test "getChewing handles y/w initials":
  let (i1, m1, f1) = getChewing("ya")
  check i1 == "PINYIN_Y"
  let (i2, m2, f2) = getChewing("wu")
  check i2 == "PINYIN_W"

test "getShengYun splits pinyin":
  check getShengYun("zhong") == ("zh", "ong")
  check getShengYun("a") == ("", "a")

test "genInitials produces enum string":
  let s = genInitials()
  check "CHEWING_ZERO_INITIAL = 0" in s
  check "CHEWING_NUMBER_OF_INITIALS" in s

test "genContentTable produces C array entries":
  let s = genContentTable()
  check "ChewingKey(" in s

test "bopomofo keyboards loaded":
  check "STANDARD" in BopomofoKeyboards
  check BopomofoKeyboards["STANDARD"].len == 42
