##
##  libpinyin - Library to deal with pinyin.
##  Ported from options.py
##

type
  AutoCorrectRule* = tuple[correct: string, wrong: string, distance: int]
  AutoCorrectExtRule* = tuple[correct: string, wrong: string, flag: string, distance: int]
  FuzzyRule* = tuple[a: string, b: string]

const
  AutoCorrect* = [
    ("ng", "gn", 1),
    ("ng", "mg", 1),
    ("iu", "iou", 1),
    ("ui", "uei", 1),
    ("un", "uen", 1),
    ("ve", "ue", 1),
    ("ong", "on", 1),
  ]

  AutoCorrectExt* = [
    ("ju", "jv", "PINYIN_CORRECT_V_U", 1),
    ("qu", "qv", "PINYIN_CORRECT_V_U", 1),
    ("xu", "xv", "PINYIN_CORRECT_V_U", 1),
    ("yu", "yv", "PINYIN_CORRECT_V_U", 1),
    ("jue", "jve", "PINYIN_CORRECT_V_U", 1),
    ("que", "qve", "PINYIN_CORRECT_V_U", 1),
    ("xue", "xve", "PINYIN_CORRECT_V_U", 1),
    ("yue", "yve", "PINYIN_CORRECT_V_U", 1),
    ("juan", "jvan", "PINYIN_CORRECT_V_U", 1),
    ("quan", "qvan", "PINYIN_CORRECT_V_U", 1),
    ("xuan", "xvan", "PINYIN_CORRECT_V_U", 1),
    ("yuan", "yvan", "PINYIN_CORRECT_V_U", 1),
    ("jun", "jvn", "PINYIN_CORRECT_V_U", 1),
    ("qun", "qvn", "PINYIN_CORRECT_V_U", 1),
    ("xun", "xvn", "PINYIN_CORRECT_V_U", 1),
    ("yun", "yvn", "PINYIN_CORRECT_V_U", 1),
  ]

  FuzzyShengmu* = [
    ("c", "ch"), ("ch", "c"),
    ("z", "zh"), ("zh", "z"),
    ("s", "sh"), ("sh", "s"),
    ("l", "n"), ("n", "l"),
    ("f", "h"), ("h", "f"),
    ("l", "r"), ("r", "l"),
    ("k", "g"), ("g", "k"),
  ]

  FuzzyYunmu* = [
    ("an", "ang"), ("ang", "an"),
    ("en", "eng"), ("eng", "en"),
    ("in", "ing"), ("ing", "in"),
  ]

  FuzzyCorrects* = [
    ("shua", "sua", "PINYIN_AMB_S_SH", 1),
    ("zhua", "zua", "PINYIN_AMB_Z_ZH", 1),
  ]

  HsuCorrect* = [
    ("ㄓ", "ㄐ"), ("ㄔ", "ㄑ"), ("ㄕ", "ㄒ"),
    ("ㄛ", "ㄏ"), ("ㄜ", "ㄍ"), ("ㄢ", "ㄇ"),
    ("ㄣ", "ㄋ"), ("ㄤ", "ㄎ"), ("ㄦ", "ㄌ"),
    ("ㄐㄧ*", "ㄍㄧ*"), ("ㄐㄩ*", "ㄍㄩ*"),
    ("ㄓㄨ*", "ㄐㄨ*"), ("ㄔㄨ*", "ㄑㄨ*"), ("ㄕㄨ*", "ㄒㄨ*"),
  ]

  HsuCorrectSpecial* = [
    ("ㄓ*", "ㄐ*"), ("ㄔ*", "ㄑ*"), ("ㄕ*", "ㄒ*"),
  ]

  Eten26Correct* = [
    ("ㄓ", "ㄐ"), ("ㄕ", "ㄒ"), ("ㄡ", "ㄆ"),
    ("ㄢ", "ㄇ"), ("ㄣ", "ㄋ"), ("ㄤ", "ㄊ"),
    ("ㄥ", "ㄌ"), ("ㄦ", "ㄏ"),
    ("ㄓㄨ*", "ㄐㄨ*"), ("ㄕㄨ*", "ㄒㄨ*"),
    ("ㄑㄧ*", "ㄍㄧ*"), ("ㄑㄩ*", "ㄍㄩ*"),
  ]

  Eten26CorrectSpecial* = [
    ("ㄓ*", "ㄐ*"), ("ㄕ*", "ㄒ*"),
  ]

  DachenCp26Switch* = [
    ('q', "ㄅ", "ㄆ"), ('q', "ㄆ", "ㄅ"),
    ('w', "ㄉ", "ㄊ"), ('w', "ㄊ", "ㄉ"),
    ('t', "ㄓ", "ㄔ"), ('t', "ㄔ", "ㄓ"),
    ('i', "ㄛ", "ㄞ"), ('i', "ㄞ", "ㄛ"),
    ('o', "ㄟ", "ㄢ"), ('o', "ㄢ", "ㄟ"),
    ('l', "ㄠ", "ㄤ"), ('l', "ㄤ", "ㄠ"),
    ('p', "ㄣ", "ㄦ"), ('p', "ㄦ", "ㄣ"),
  ]

  DachenCp26SwitchSpecial* = [
    ('b', "ㄖ", "ㄝ"),
    ('n', "ㄙ", "ㄣ"),
    ('u', "ㄧ", "ㄚ"),
    ('u', "ㄚ", "ㄧㄚ"),
    ('u', "ㄧㄚ", ""),
    ('u', "*?", "*ㄚ"),
    ('m', "ㄩ", "ㄡ"),
    ('m', "ㄡ", "ㄩ"),
    ('m', "*?", "*ㄡ"),
  ]
