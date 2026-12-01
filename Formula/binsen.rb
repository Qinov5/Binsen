# 由 scripts/update-formula.sh 生成（版本号和 sha256 由脚本填写），改动请改脚本里的模板
class Binsen < Formula
  desc "Paste text from your iPhone into the built-in Stickies app on your Mac"
  homepage "https://github.com/Qinov5/Binsen"
  url "https://github.com/Qinov5/Binsen/archive/refs/tags/v0.9.1.tar.gz"
  sha256 "96c0a92bf63a2864f22d9ed3dab171f76f6cd465ae381fc9ac25b701a919e35f"
  license "MIT"
  head "https://github.com/Qinov5/Binsen.git", branch: "main"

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
      and runs the self-tests. Run `binsen` to see all commands.

      完成安装（以及每次升级后）请运行：binsen setup
    EOS
  end

  test do
    assert_match "Binsen", shell_output("#{bin}/binsen version")
  end
end
