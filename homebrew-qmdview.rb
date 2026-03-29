# 创建 Homebrew Tap 后，将以下文件放在 Formula/qmdview.rb

class Qmdview < Formula
  desc "轻量级 Markdown 编辑器"
  homepage "https://github.com/yourusername/QMDView"
  url "https://github.com/yourusername/QMDView/releases/download/v1.0.0/QMDView-v1.0.0.zip"
  sha256 "PLACEHOLDER_SHA256"
  version "1.0.0"

  depends_on macos: :sonoma

  app "QMDView.app"

  def install
    prefix.install "QMDView.app"
  end

  def caveats
    <<~EOS
      QMDView 已安装到:
        #{prefix}/QMDView.app

      可以通过命令行启动:
        open #{prefix}/QMDView.app
    EOS
  end
end
