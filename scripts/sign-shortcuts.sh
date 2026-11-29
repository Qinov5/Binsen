#!/bin/zsh
# Binsen · 在 Mac 上生成并签名 iPhone 快捷指令（签名只能在 Mac 上做）
#   zsh scripts/sign-shortcuts.sh              签名简体中文以外的全部语言，输出到 shortcuts/<语言>/Binsen.shortcut
#   zsh scripts/sign-shortcuts.sh en ja        只签这几种
#   zsh scripts/sign-shortcuts.sh zh-Hans      重签简体中文版（覆盖 shortcuts/Binsen.shortcut，老链接不变）
# 文件名一直叫 Binsen.shortcut：导入后捷径的名字就是文件名。
set -eu
setopt pipefail

ROOT=${0:A:h:h}
BUILD="$ROOT/build/shortcuts"
command -v shortcuts >/dev/null || { print "要在 macOS 12 或更新的 Mac 上运行（用 shortcuts 命令签名）"; exit 1 }

langs=("$@")
(( $#langs )) || langs=(zh-Hant en ja es)    # 和 scripts/shortcuts.py 里的 STRINGS 对应，简体中文默认不重签

python3 "$ROOT/scripts/shortcuts.py" "$BUILD" $langs
for lang in $langs; do
  if [[ $lang == zh-Hans ]]; then
    dest="$ROOT/shortcuts/Binsen.shortcut"
  else
    dest="$ROOT/shortcuts/$lang/Binsen.shortcut"
  fi
  mkdir -p "${dest:h}" "$BUILD/unsigned/$lang"
  plutil -convert binary1 -o "$BUILD/unsigned/$lang/Binsen.shortcut" "$BUILD/$lang/Binsen.plist"
  shortcuts sign --mode anyone --input "$BUILD/unsigned/$lang/Binsen.shortcut" --output "$dest"
  print "✓ ${dest#$ROOT/}"
done
