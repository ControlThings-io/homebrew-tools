class CtpSamplesProtocols < Formula
  desc "Sample OT/ICS protocol captures"
  homepage "https://github.com/ControlThings-io/ctp-samples-protocols"
  url "https://github.com/ControlThings-io/ctp-samples-protocols/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "f0638919e6b593b1b96b9b8b399f0d2bd9325072bdf1aa6d516470733607a4fb"
  license :cannot_represent

  def install
    pkgshare.install Dir["*"]
    # Make the sample files read-only, as Homebrew already does for bin/ and lib/.
    pkgshare.glob("**/*").each { |f| f.chmod(f.stat.mode & ~0222) if f.file? && !f.symlink? }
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
