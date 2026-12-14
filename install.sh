#!/bin/zsh
# Binsen · 安装、更新、设为自启、端到端自检（可重复运行，用于更新）
#
#   一行安装，不用 Xcode，也不用编译（下载打包好的版本）：
#     curl -fsSL https://raw.githubusercontent.com/Qinov5/Binsen/main/install.sh | zsh
#   在项目目录里从源码编译安装：
#     zsh install.sh
#   在项目目录里也想用打包好的版本：
#     zsh install.sh --download
#   用 Homebrew 安装时，由 binsen setup 运行本脚本：
#     brew tap qinov5/binsen https://github.com/Qinov5/Binsen
#     brew install qinov5/binsen/binsen && binsen setup
#
#   提示语言跟随系统：系统首选语言是中文就显示中文，其他显示英文。也可以指定：
#     curl -fsSL https://raw.githubusercontent.com/Qinov5/Binsen/main/install.sh | BINSEN_LANG=en zsh

HERE=${0:A:h}

# 整个流程放在函数里：通过 curl 管道运行时，要等脚本完整下载后才开始执行
main() {
set -eu
setopt pipefail

NAME=Binsen
ID=io.github.qinov5.binsen
REPO=Qinov5/Binsen
APP="$HOME/Applications/$NAME.app"
BIN="$APP/Contents/MacOS/$NAME"
SHORTCUTS_ICLOUD="$HOME/Library/Mobile Documents/iCloud~is~workflow~my~workflows/Documents"
INBOX="$SHORTCUTS_ICLOUD/Binsen"
AGENT="$HOME/Library/LaunchAgents/$ID.plist"
DOMAIN="gui/$(id -u)"
LOG="$HOME/Library/Logs/Binsen.log"
MAJOR=$(sw_vers -productVersion | cut -d. -f1)
WORK=""

# 提示语言：BINSEN_LANG 优先，否则看系统首选语言（AppleLanguages 第一项）；中文显示中文，其他一律英文
UI=${BINSEN_LANG:-$(defaults read -g AppleLanguages 2>/dev/null | sed -n '2p' | tr -d ' ",' || true)}
if [[ $UI == zh* ]]; then UI=zh; else UI=en; fi
t() { if [[ $UI == zh ]]; then print -rn -- "$1"; else print -rn -- "$2"; fi }

# 提示里让用户「重新运行」的命令：通过 binsen setup 运行（Homebrew 安装）时写成 binsen setup
if [[ -n ${BINSEN_RERUN:-} ]]; then
  RERUN_ZH="重新运行 $BINSEN_RERUN"; RERUN_EN="run $BINSEN_RERUN again"; DOWNLOAD_CMD="$BINSEN_RERUN --download"
else
  RERUN_ZH="重跑本脚本"; RERUN_EN="run this script again"; DOWNLOAD_CMD="zsh install.sh --download"
fi

step() { print -P "\n%B$1%b" }
ok()   { print -P "%F{green}✓%f $1" }
warn() { print -P "%F{yellow}!%f $1" }
fail() { print -P "%F{red}✗%f $1"; exit 1 }

# 看刚才那张便笺是不是直接写进去的（能控制「便笺」），焦点有没有还给终端
check_paste_path() {
  if tail -15 "$LOG" 2>/dev/null | grep -q -e "已通过便笺菜单新建并写入" -e "已写进便笺启动时自带的空白便笺"; then
    ok "$(t "已直接写进便笺：不抢焦点，也不会多出空白便笺" "Wrote straight into Stickies: no focus stealing, no extra blank note")"
  else
    warn "$(t "Binsen 还不能控制「便笺」，所以用了备用方式（会把便笺调到前台，便笺没打开时可能多一张空白便笺）。" \
             "Binsen can't control Stickies yet, so it used the fallback (Stickies comes to the front, and you may get an extra blank note if Stickies wasn't open).")"
    print -r -- "$(t "  授权方法：在弹出的窗口里点 Choose Apps，只添加「便笺 / Stickies」，右边选 At Any Time；" \
                     "  To allow it: in the prompt, click Choose Apps, add only Stickies, and choose At Any Time;")"
    print -r -- "$(t "  或到 系统设置 → 隐私与安全性 → System & App Protection Override（旧版系统叫「辅助功能」）里给 Binsen 授权。授权后$RERUN_ZH。" \
                     "  or allow Binsen in System Settings → Privacy & Security → System & App Protection Override (Accessibility on older macOS). Then $RERUN_EN.")"
    open "x-apple.systempreferences:com.apple.preference.security" 2>/dev/null || true
  fi
  sleep 2.5
  local front
  front=$(lsappinfo info -only bundleid "$(lsappinfo front)" 2>/dev/null || true)
  if [[ "$front" == *com.apple.Stickies* ]]; then
    warn "$(t "焦点停在了便笺上，没能还给终端。授权 Binsen 控制「便笺」后就不会再抢焦点。日志：$LOG" \
             "Focus stayed on Stickies instead of returning to Terminal. This stops once Binsen is allowed to control Stickies. Log: $LOG")"
  else
    ok "$(t "焦点已还给终端" "Focus returned to Terminal")"
  fi
}

step "$(t "1/6 准备 Binsen.app" "1/6 Preparing Binsen.app")"
if [[ -f "$HERE/Sources/main.swift" && " $* " != *" --download "* ]]; then
  # 从源码编译
  xcrun --find swiftc >/dev/null 2>&1 || fail "$(t "找不到 Swift 编译器。先运行 xcode-select --install，或者改用打包好的版本：$DOWNLOAD_CMD" \
                                                 "Swift compiler not found. Run xcode-select --install first, or use the prebuilt app: $DOWNLOAD_CMD")"
  # 编译到临时目录：通过 Homebrew 运行时，项目文件在 Homebrew 的目录里，不往那里写东西
  WORK=$(mktemp -d "${TMPDIR:-/tmp}/binsen.XXXXXX")
  BUILD="$WORK/$NAME.app"
  mkdir -p "$BUILD/Contents/MacOS" "$BUILD/Contents/Resources"
  xcrun swiftc -O -swift-version 5 -o "$BUILD/Contents/MacOS/$NAME" "$HERE/Sources/main.swift"
  cp "$HERE/Info.plist" "$BUILD/Contents/Info.plist"
  # 系统权限弹窗里的说明文字（英文写在 Info.plist 里，其他语言在 Resources/*.lproj）
  cp -R "$HERE/Resources/." "$BUILD/Contents/Resources/"
  # 图标：macOS 26 起，边缘不够实的图标会被系统套上灰框，所以新系统用不透明的全出血版（由系统裁成圆角），旧系统用自带圆角和阴影的版本
  if (( MAJOR >= 26 )); then ICON=AppIcon.icns; else ICON=AppIcon-legacy.icns; fi
  cp "$HERE/Icon/$ICON" "$BUILD/Contents/Resources/AppIcon.icns"
  # 有开发者证书就用证书签名：以后更新时「辅助功能」授权不会失效；没有就用临时签名
  # 跳过已吊销的证书（find-identity -v 照样会列出来，后面标着 CSSMERR_TP_CERT_REVOKED）：
  # 用吊销的证书签名，系统重启后会把 Binsen 当成恶意软件移走
  IDENTITY=$(security find-identity -v -p codesigning 2>/dev/null | grep -v CSSMERR | awk -F'"' '/Apple Development|Developer ID Application/ {print $2; exit}')
  if [[ -n "$IDENTITY" ]] && codesign --force --sign "$IDENTITY" --identifier "$ID" "$BUILD" >/dev/null 2>&1; then
    SIGNED=$(t "开发者证书签名，更新后辅助功能授权会保留" "signed with your developer certificate; permissions survive updates")
  else
    codesign --force --sign - --identifier "$ID" "$BUILD" >/dev/null 2>&1
    SIGNED=$(t "临时签名，每次更新后需要重新打开辅助功能开关" "ad-hoc signed; turn Binsen's Accessibility switch back on after each update")
  fi
else
  # 下载 GitHub Releases 里打包好的版本（Apple 芯片和 Intel 通用）
  if (( MAJOR >= 26 )); then ASSET=Binsen.zip; else ASSET=Binsen-legacy.zip; fi
  URL="https://github.com/$REPO/releases/latest/download/$ASSET"
  WORK=$(mktemp -d "${TMPDIR:-/tmp}/binsen.XXXXXX")
  print -r -- "$(t "  下载" "  Downloading") $URL"
  curl -fL --retry 3 --progress-bar -o "$WORK/$ASSET" "$URL" \
    || fail "$(t "下载失败。刚发布的新版本可能还在打包，过几分钟再试；也可以到 https://github.com/$REPO/releases 查看。" \
                 "Download failed. A new release may still be building; try again in a few minutes, or check https://github.com/$REPO/releases")"
  ditto -x -k "$WORK/$ASSET" "$WORK" || fail "$(t "解压失败：" "Couldn't unzip ")$WORK/$ASSET"
  BUILD="$WORK/$NAME.app"
  codesign --verify --deep --strict "$BUILD" >/dev/null 2>&1 || fail "$(t "下载的 Binsen.app 没通过签名校验，已停止安装。" "The downloaded Binsen.app failed signature verification. Installation stopped.")"
  AUTHORITY=$(codesign -dv "$BUILD" 2>&1 | awk -F= '/^Authority=/ {print $2; exit}')
  if [[ -n "$AUTHORITY" ]]; then
    SIGNED="$AUTHORITY"
  else
    SIGNED=$(t "临时签名，每次更新后需要重新打开辅助功能开关" "ad-hoc signed; turn Binsen's Accessibility switch back on after each update")
  fi
fi
ok "$("$BUILD/Contents/MacOS/$NAME" --version 2>/dev/null) · $SIGNED"

step "$(t "2/6 安装到 ~/Applications" "2/6 Installing to ~/Applications")"
launchctl bootout "$DOMAIN/$ID" 2>/dev/null || true
pkill -x "$NAME" 2>/dev/null || true
sleep 0.5
mkdir -p "$HOME/Applications"
rm -rf "$APP"
ditto "$BUILD" "$APP"
[[ -n "$WORK" ]] && rm -rf "$WORK"
# 让访达、启动台和 App 列表换上新图标
touch "$APP"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$APP" >/dev/null 2>&1 || true
ok "$APP"

step "$(t "3/6 准备 iCloud 云盘收件箱（旧版「存储文件」捷径用）" "3/6 Preparing the iCloud Drive inbox (for the older Save File shortcut)")"
FILES_CHANNEL=1
if [[ ! -d "$SHORTCUTS_ICLOUD" ]]; then
  FILES_CHANNEL=0
  warn "$(t "没找到 iCloud 云盘里的「快捷指令」文件夹，先跳过。只影响旧版「存储文件」捷径，提醒事项通道照常可用。" \
           "No Shortcuts folder in iCloud Drive, skipping. This only affects the older Save File shortcut; the Reminders channel works as usual.")"
elif mkdir -p "$INBOX/已处理" 2>/dev/null; then
  ok "$(t "iCloud 云盘 › 快捷指令 › Binsen" "iCloud Drive › Shortcuts › Binsen")"
else
  FILES_CHANNEL=0
  warn "$(t "无法在 iCloud 云盘里创建 $INBOX，先跳过。只影响旧版「存储文件」捷径。" \
           "Couldn't create $INBOX in iCloud Drive, skipping. This only affects the older Save File shortcut.")"
fi

step "$(t "4/6 设为登录后自动运行" "4/6 Starting at login")"
mkdir -p "$HOME/Library/LaunchAgents"
cat > "$AGENT" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key><string>$ID</string>
	<key>Program</key><string>$BIN</string>
	<key>RunAtLoad</key><true/>
	<key>KeepAlive</key><dict><key>SuccessfulExit</key><false/></dict>
	<key>LimitLoadToSessionType</key><string>Aqua</string>
	<key>ProcessType</key><string>Interactive</string>
</dict>
</plist>
PLIST
plutil -lint "$AGENT" >/dev/null || fail "$(t "LaunchAgent 配置无效：" "Invalid LaunchAgent: ")$AGENT"
launchctl bootstrap "$DOMAIN" "$AGENT" 2>/dev/null || { sleep 1; launchctl bootstrap "$DOMAIN" "$AGENT"; }
sleep 1.5
if launchctl print "$DOMAIN/$ID" 2>/dev/null | grep -q "state = running"; then
  ok "$(t "后台已运行（登录后自动启动）" "Running in the background (starts at login)")"
else
  fail "$(t "后台进程没起来。查看：launchctl print $DOMAIN/$ID ；日志：$LOG" \
           "The background process didn't start. Check: launchctl print $DOMAIN/$ID ; log: $LOG")"
fi

step "$(t "5/6 自检：iCloud 云盘通道（模拟 iPhone 存入一个文件）" "5/6 Self-test: iCloud Drive channel (simulating a file from the iPhone)")"
if (( FILES_CHANNEL )); then
  TEST="$INBOX/$(t 安装自检 install-test)-$(date +%H%M%S).txt"
  print -r -- "$(t "Binsen 已接通 ✅" "Binsen is connected ✅")  $(date '+%m-%d %H:%M')" > "$TEST"
  for i in {1..15}; do
    [[ -e "$TEST" ]] || break
    sleep 1
  done

  if [[ -e "$TEST" ]]; then
    print "\n$(t "收件箱 15 秒内没被处理，单独测一下新建便笺…" "The inbox wasn't processed within 15 seconds. Testing note creation on its own…")"
    if "$BIN" --test "$(t "Binsen 自检：新建便笺正常" "Binsen self-test: creating notes works")"; then
      fail "$(t "新建便笺没问题，但后台没处理收件箱，多半是 iCloud 文件夹的访问权限。最近日志：" \
               "Creating notes works, but the background app didn't process the inbox, most likely an iCloud folder access issue. Recent log:")\n$(tail -5 "$LOG" 2>/dev/null)"
    else
      fail "$(t "新建便笺失败。请到 系统设置 → 隐私与安全性 → 辅助功能，允许 Binsen，然后$RERUN_ZH。最近日志：" \
               "Couldn't create a note. Allow Binsen in System Settings → Privacy & Security → Accessibility, then $RERUN_EN. Recent log:")\n$(tail -5 "$LOG" 2>/dev/null)"
    fi
  fi

  ok "$(t "便笺里多了一张「Binsen 已接通 ✅」，这张可以直接删掉。" "A “Binsen is connected ✅” note appeared in Stickies. You can delete it.")"
  check_paste_path
else
  print -r -- "$(t "  跳过：没有 iCloud 云盘收件箱。" "  Skipped: no iCloud Drive inbox.")"
fi

step "$(t "6/6 自检：提醒事项通道" "6/6 Self-test: Reminders channel")"
print -r -- "$(t "  第一次会弹窗请求访问「提醒事项」，请点「允许」（90 秒内）。" "  The first time, macOS asks to let Binsen use Reminders. Click Allow (within 90 seconds).")"
# 日志里只记提醒事项的前 24 个字，所以用一段不超过 24 个字的开头来找
REMIND_KEY=$(t "Binsen 提醒事项通道已接通" "Binsen Reminders channel")
REMIND_TEXT=$(t "Binsen 提醒事项通道已接通 ✅" "Binsen Reminders channel works ✅")
REMIND="$REMIND_TEXT  $(date '+%m-%d %H:%M')"
if "$BIN" --remind "$REMIND" >/dev/null 2>&1; then
  for i in {1..20}; do
    tail -8 "$LOG" 2>/dev/null | grep -q "已贴到便笺：提醒事项「$REMIND_KEY" && break
    sleep 1
  done
  if tail -8 "$LOG" 2>/dev/null | grep -q "已贴到便笺：提醒事项「$REMIND_KEY"; then
    ok "$(t "便笺里又多了一张「$REMIND_TEXT」，也可以删掉。" "Another note, “$REMIND_TEXT”, appeared in Stickies. You can delete it too.")"
    (( FILES_CHANNEL )) || check_paste_path
  else
    warn "$(t "已往提醒事项列表「Binsen」里加了一条，但 20 秒内没贴出来。先看日志：tail -20 $LOG" \
             "Added a reminder to the Binsen list, but it wasn't pasted within 20 seconds. Check the log: tail -20 $LOG")"
  fi
else
  warn "$(t "提醒事项通道还没开：到 系统设置 → 隐私与安全性 → 提醒事项，打开 Binsen，然后$RERUN_ZH。" \
           "The Reminders channel isn't on yet. Turn on Binsen in System Settings → Privacy & Security → Reminders, then $RERUN_EN.")"
  open "x-apple.systempreferences:com.apple.preference.security?Privacy_Reminders" 2>/dev/null || true
fi

print "\n$(t "下一步：在 iPhone 上设置快捷指令，步骤见 https://github.com/$REPO" \
             "Next: add the Binsen shortcut on your iPhone: https://github.com/$REPO/blob/main/README.en.md#3-add-the-iphone-shortcut")"
}

main "$@"
