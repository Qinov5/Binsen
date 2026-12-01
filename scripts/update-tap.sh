#!/bin/zsh
# Binsen · 更新 Homebrew tap（Qinov5/homebrew-tap）里的 binsen formula
#
#   发布新版本（gh release create vX.Y.Z）之后运行：
#     zsh scripts/update-tap.sh            版本号取 Info.plist
#     zsh scripts/update-tap.sh 0.9.0      指定版本
#   tap 仓库还不存在时会先创建（公开仓库）。需要已登录 gh。
#
#   只打印 formula（本地测试用）：
#     zsh scripts/update-tap.sh --print <源码包 URL> <sha256>
#
# formula 只把项目文件放进 Homebrew 的目录，再提供 binsen 命令；
# 编译、签名、安装到 ~/Applications、设为自启和自检都由 binsen setup（也就是 install.sh）完成，
# 因为 Homebrew 安装时在沙盒里，不能写 ~/Library/LaunchAgents，也不能弹权限窗口。
set -eu
setopt pipefail

ROOT=${0:A:h:h}
REPO=Qinov5/Binsen
TAP=Qinov5/homebrew-tap
AUTHOR=(-c user.name=Qinov5 -c user.email=208460358+Qinov5@users.noreply.github.com)

formula() {
  cat <<EOF
# 由 https://github.com/$REPO 的 scripts/update-tap.sh 生成，改动请改那里的模板
class Binsen < Formula
  desc "Paste text from your iPhone into the built-in Stickies app on your Mac"
  homepage "https://github.com/$REPO"
  url "$1"
  sha256 "$2"
  license "MIT"
  head "https://github.com/$REPO.git", branch: "main"

  depends_on macos: :ventura

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"binsen"
  end

  def caveats
    <<~EOS
      To finish installing, and after every upgrade, run:
        binsen setup
      It builds Binsen.app, installs it to ~/Applications, starts it at login
      and runs the self-tests. Run \`binsen\` to see all commands.

      完成安装（以及每次升级后）请运行：binsen setup
    EOS
  end

  test do
    assert_match "Binsen", shell_output("#{bin}/binsen version")
  end
end
EOF
}

readme() {
  cat <<'EOF'
# Qinov5 的 Homebrew tap

```bash
brew install qinov5/tap/binsen
binsen setup
```

| Formula | 说明 |
| :--- | :--- |
| `binsen` | [Binsen](https://github.com/Qinov5/Binsen)：把 iPhone 上输入的文字贴进 Mac 自带的「便笺」 |

更新：`binsen update`（或 `brew upgrade binsen && binsen setup`）。卸载：`binsen uninstall && brew uninstall binsen`。

---

# Qinov5's Homebrew tap

```bash
brew install qinov5/tap/binsen
binsen setup
```

`binsen` — [Binsen](https://github.com/Qinov5/Binsen): paste text from your iPhone into the built-in Stickies app on your Mac.

Update with `binsen update` (or `brew upgrade binsen && binsen setup`). Uninstall with `binsen uninstall && brew uninstall binsen`.
EOF
}

if [[ ${1:-} == --print ]]; then
  [[ $# -eq 3 ]] || { print "用法：zsh scripts/update-tap.sh --print <URL> <sha256>"; exit 1; }
  formula "$2" "$3"
  exit 0
fi

VERSION=${1:-$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$ROOT/Info.plist")}
VERSION=${VERSION#v}
URL="https://github.com/$REPO/archive/refs/tags/v$VERSION.tar.gz"

print "计算 v$VERSION 源码包的 sha256"
SHA=$(curl -fsSL --retry 3 "$URL" | shasum -a 256 | cut -d' ' -f1)
[[ ${#SHA} -eq 64 ]] || { print "✗ 下载源码包失败：$URL（标签 v$VERSION 发布了吗？）"; exit 1; }
print "✓ $SHA"

if ! gh repo view "$TAP" >/dev/null 2>&1; then
  gh repo create "$TAP" --public --description "Homebrew tap for Binsen · brew install qinov5/tap/binsen" >/dev/null
  print "✓ 已创建 https://github.com/$TAP"
  sleep 3
fi

WORK=$(mktemp -d "${TMPDIR:-/tmp}/binsen-tap.XXXXXX")
trap 'rm -rf "$WORK"' EXIT
GIT_TERMINAL_PROMPT=0 git clone -q "https://github.com/$TAP.git" "$WORK/tap" 2>/dev/null
cd "$WORK/tap"
mkdir -p Formula
formula "$URL" "$SHA" > Formula/binsen.rb
readme > README.md
git add Formula/binsen.rb README.md
if git diff --cached --quiet; then
  print "✓ tap 已经是 v$VERSION，不用更新"
  exit 0
fi
git $AUTHOR commit -q -m "binsen $VERSION"
git branch -M main
GIT_TERMINAL_PROMPT=0 git push -q -u origin main
print "✓ 已推送 $TAP：binsen $VERSION"
