class CtpSamplesReadingroom < Formula
  desc "OT/ICS cybersecurity standards and guidance documents"
  homepage "https://github.com/ControlThings-io/ctp-samples-readingroom"
  url "https://github.com/ControlThings-io/ctp-samples-readingroom/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "517e5bb7d45a6f8bd9355962b5da53c98fec26c959cb3eea6cc3c67937eaa9b5"
  license :cannot_represent

  def install
    pkgshare.install Dir["*"]
  end

  def caveats
    <<~EOS
      Samples are installed in:
        #{opt_pkgshare}
    EOS
  end

  test do
    refute_empty pkgshare.children
  end
end
