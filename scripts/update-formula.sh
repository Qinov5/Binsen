#!/bin/zsh
# Binsen · 更新 Homebrew formula（Formula/binsen.rb）
#
# 这个仓库本身就是 Homebrew tap，用户这样安装：
#   brew tap qinov5/binsen https://github.com/Qinov5/Binsen
#   brew install qinov5/binsen/binsen
#   binsen setup
#
# 发布新版本（gh release create vX.Y.Z）之后运行，算出源码包的 sha256，写进 formula，
# 以 Qinov5 提交并推送：
#   zsh scripts/update-formula.sh              版本号取 Info.plist
#   zsh scripts/update-formula.sh 0.9.0        指定版本
#   zsh scripts/update-formula.sh --no-commit  只写文件，不提交
# 只打印 formula（本地测试用）：
#   zsh scripts/update-formula.sh --print <源码包 URL> <sha256>
#
# formula 只把项目文件放进 Homebrew 的目录，再提供 binsen 命令；
# 编译、签名、安装到 ~/Applications、设为自启和自检都由 binsen setup（也就是 install.sh）完成，
# 因为 Homebrew 安装时在沙盒里，不能写 ~/Library/LaunchAgents，也不能弹权限窗口。
set -eu
setopt pipefail

ROOT=${0:A:h:h}
REPO=Qinov5/Binsen
AUTHOR=(-c user.name=Qinov5 -c user.email=208460358+Qinov5@users.noreply.github.com)

formula() {
  cat <<EOF
# 由 scripts/update-formula.sh 生成（版本号和 sha256 由脚本填写），改动请改脚本里的模板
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

if [[ ${1:-} == --print ]]; then
  [[ $# -eq 3 ]] || { print "用法：zsh scripts/update-formula.sh --print <URL> <sha256>"; exit 1; }
  formula "$2" "$3"
  exit 0
fi

COMMIT=1
VERSION=
for arg in "$@"; do
  case $arg in
    --no-commit) COMMIT=0 ;;
    *) VERSION=$arg ;;
  esac
done
[[ -n $VERSION ]] || VERSION=$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$ROOT/Info.plist")
VERSION=${VERSION#v}
URL="https://github.com/$REPO/archive/refs/tags/v$VERSION.tar.gz"

print "计算 v$VERSION 源码包的 sha256"
SHA=$(curl -fsSL --retry 3 "$URL" | shasum -a 256 | cut -d' ' -f1)
[[ ${#SHA} -eq 64 ]] || { print "✗ 下载源码包失败：$URL（标签 v$VERSION 发布了吗？）"; exit 1; }
print "✓ $SHA"

cd "$ROOT"
mkdir -p Formula
formula "$URL" "$SHA" > Formula/binsen.rb
if git ls-files --error-unmatch Formula/binsen.rb >/dev/null 2>&1 && git diff --quiet -- Formula/binsen.rb; then
  print "✓ Formula/binsen.rb 已经是 v$VERSION，不用更新"
  exit 0
fi
print "✓ 已写入 Formula/binsen.rb（v$VERSION）"
(( COMMIT )) || exit 0

git add Formula/binsen.rb
git $AUTHOR commit -q -m "Formula: binsen $VERSION" -- Formula/binsen.rb
GIT_TERMINAL_PROMPT=0 git push -q origin main
print "✓ 已提交并推送：Formula: binsen $VERSION"
