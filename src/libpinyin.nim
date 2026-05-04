##
##  libpinyin
##  A Nim port of libpinyin data and code generation scripts.
##
##  This module provides runtime access to pinyin/zhuyin linguistic data
##  and table generation utilities for building C header files.
##

import libpinyin/[fullpinyin, chewing, bopomofo, doublepinyin, pyzymap, options, utils]
import libpinyin/[fullpinyintable, doublepinyintable, bopomofotable, specialtable, zhuyin]

export fullpinyin, chewing, bopomofo, doublepinyin, pyzymap, options, utils
export fullpinyintable, doublepinyintable, bopomofotable, specialtable, zhuyin

proc toZhuyin*(pinyin: string): string =
  ## Convert a pinyin syllable to its zhuyin (bopomofo) representation.
  ## Returns empty string if the pinyin is not found.
  if pinyin in PinyinZhuyinMap:
    result = PinyinZhuyinMap[pinyin]
  else:
    result = ""

proc toPinyin*(zhuyin: string): string =
  ## Convert a zhuyin (bopomofo) string to its pinyin representation.
  ## Returns empty string if the zhuyin is not found.
  if zhuyin in ZhuyinPinyinMap:
    result = ZhuyinPinyinMap[zhuyin]
  else:
    result = ""

proc toLuomaPinyin*(zhuyin: string): string =
  ## Convert a zhuyin string to Luoma (romanization) pinyin.
  ## Returns empty string if not found.
  if zhuyin in ZhuyinLuomaPinyinMap:
    result = ZhuyinLuomaPinyinMap[zhuyin]
  else:
    result = ""

proc toSecondaryZhuyin*(zhuyin: string): string =
  ## Convert a zhuyin string to secondary zhuyin representation.
  ## Returns empty string if not found.
  if zhuyin in ZhuyinSecondaryZhuyinMap:
    result = ZhuyinSecondaryZhuyinMap[zhuyin]
  else:
    result = ""

proc isValidPinyin*(s: string): bool =
  ## Check whether `s` is a known full pinyin syllable.
  result = s in PinyinDict

proc isValidShengmu*(s: string): bool =
  ## Check whether `s` is a known shengmu (initial).
  result = s in ShengmuDict

proc isValidYunmu*(s: string): bool =
  ## Check whether `s` is a known yunmu (final).
  result = s in YunmuDict

proc doublePinyinToShengmu*(scheme, key: string): string =
  ## Look up the shengmu for a given double-pinyin scheme and key.
  ## Returns empty string if not found.
  if scheme in ShuangpinSchemas:
    let sheng = ShuangpinSchemas[scheme][0]
    if key in sheng:
      return sheng[key]
  return ""

proc doublePinyinToYunmu*(scheme, key: string): seq[string] =
  ## Look up the yunmu(s) for a given double-pinyin scheme and key.
  ## Returns an empty sequence if not found.
  if scheme in ShuangpinSchemas:
    let yun = ShuangpinSchemas[scheme][1]
    if key in yun:
      return yun[key]
  return @[]
