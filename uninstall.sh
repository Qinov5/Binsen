#!/bin/zsh
# Binsen · 卸载（保留 iCloud 里的 Binsen 文件夹、提醒事项列表和已有便笺）
# 没有下载项目时：curl -fsSL https://raw.githubusercontent.com/Qinov5/Binsen/main/uninstall.sh | zsh
ID=io.github.qinov5.binsen
launchctl bootout "gui/$(id -u)/$ID" 2>/dev/null
pkill -x Binsen 2>/dev/null
rm -f "$HOME/Library/LaunchAgents/$ID.plist"
rm -rf "$HOME/Applications/Binsen.app"
defaults delete "$ID" 2>/dev/null
UI=${BINSEN_LANG:-$(defaults read -g AppleLanguages 2>/dev/null | sed -n '2p' | tr -d ' ",')}
if [[ $UI == zh* ]]; then
  print "已卸载。iCloud 云盘 › 快捷指令 › Binsen 文件夹和提醒事项里的「Binsen」列表都保留未动。"
else
  print "Uninstalled. The iCloud Drive › Shortcuts › Binsen folder and the Binsen Reminders list were left untouched."
fi
