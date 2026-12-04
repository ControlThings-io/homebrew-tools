class Greatfet < Formula
  include Language::Python::Virtualenv

  desc "Host tools and Python library for the GreatFET hardware hacking platform"
  homepage "https://greatscottgadgets.com/greatfet/"
  url "https://github.com/greatscottgadgets/greatfet/archive/refs/tags/v2026.0.0.tar.gz"
  sha256 "d07daf2af405a309583d44fb1a9c3b3d1a3d351ed80449863951362d85df0d6c"
  license "BSD-3-Clause"

  # Kept out of autobump: the pygreat and firmware resources must be bumped
  # together with the main URL, which `brew bump` doesn't do.
  livecheck do
    skip "Bumped manually with the pygreat and firmware resources"
  end

  bottle do
    root_url "https://github.com/ControlThings-io/homebrew-tools/releases/download/greatfet-2026.0.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "a082724d846f060020508a6fb9ad6f9a3b485b66d5455ff93e483b9e907b3a5e"
    sha256 cellar: :any,                 arm64_linux:  "0065259155d19a2086edcdb757cbd3ae6a541d21486d7e1f7a2fad74cecbdb85"
    sha256 cellar: :any,                 x86_64_linux: "32d26c6c3e96392b212d7527a4b4c5938b74eed5e3b3be58e606ed7d2179a2b8"
  end

  depends_on "libusb"
  depends_on "python@3.15"

  uses_from_macos "libxml2", since: :ventura # for lxml
  uses_from_macos "libxslt" # for lxml

  resource "asttokens" do
    url "https://files.pythonhosted.org/packages/25/1e/faf0f247f6f881b98fc4d6d07e14085cb89d13665084e6d6ac1dc2c03d0b/asttokens-3.0.2.tar.gz"
    sha256 "3ecdbd8f2cc195f53ccada3a613538bb5f9ef6f6869129f13e03c30a677b8fe2"
  end

  resource "cmsis-svd" do
    url "https://files.pythonhosted.org/packages/eb/d9/ae4ea459968ade0c09d6f0cec59566c17bd91baf56427f2a048f0c8ddd80/cmsis_svd-0.6.tar.gz"
    sha256 "70cc58306f801f99a5ad6b49a8b3b4e9cca7d06b0aed77081facd69a84064686"
  end

  resource "executing" do
    url "https://files.pythonhosted.org/packages/52/92/8a611141e42930c0f194f7504063ab87dfe970cf1a5af28e7703df448734/executing-2.3.0.tar.gz"
    sha256 "15919cb5d667e5cb4e099511971d00d659573fff2dd5c4e6cd8b71636c7858d2"
  end

  resource "ipython" do
    url "https://files.pythonhosted.org/packages/00/7e/26321a87b91702b94b62a8d90acdbff90d7d928e0216457c24a30dc25b86/ipython-9.19.1.tar.gz"
    sha256 "8d717edbe293adcb1b9fdeaad7ccfb1573f62d91bc10f0ae62604dbf31e6acac"
  end

  resource "ipython-pygments-lexers" do
    url "https://files.pythonhosted.org/packages/ef/4c/5dd1d8af08107f88c7f741ead7a40854b8ac24ddf9ae850afbcf698aa552/ipython_pygments_lexers-1.1.1.tar.gz"
    sha256 "09c0138009e56b6854f9535736f4171d855c8c08a563a0dcd8022f78355c7e81"
  end

  resource "jedi" do
    url "https://files.pythonhosted.org/packages/a3/a4/4692ecd7fa700ac1066b1c1f6cadef60aa2e01e5e364710235137d823e0a/jedi-0.20.1.tar.gz"
    sha256 "2f71208c3f9c1bca057c0e90d3f272aba44ace88fc4067d7587e9e069331b7e5"
  end

  resource "lxml" do
    url "https://files.pythonhosted.org/packages/7c/b6/bf9f4746ced527642368ca56a9afe7f8c640fbf672c0f3d64d90f3d4a11f/lxml-6.2.1.tar.gz"
    sha256 "6cb01e7459e7a99d0e446ef323ec4e2c50549407d606756d1ed5f3e0dc82b8c6"
  end

  resource "matplotlib-inline" do
    url "https://files.pythonhosted.org/packages/bd/c0/9f7c9a46090390368a4d7bcb76bb87a4a36c421e4c0792cdb53486ffac7a/matplotlib_inline-0.2.2.tar.gz"
    sha256 "72f3fe8fce36b70d4a5b612f899090cd0401deddc4ea90e1572b9f4bfb058c79"
  end

  resource "parso" do
    url "https://files.pythonhosted.org/packages/30/4b/90c937815137d43ce71ba043cd3566221e9df6b9c805f24b5d138c9d40a7/parso-0.8.7.tar.gz"
    sha256 "eaaac4c9fdd5e9e8852dc778d2d7405897ec510f2a298071453e5e3a07914bb1"
  end

  resource "pexpect" do
    url "https://files.pythonhosted.org/packages/42/92/cc564bf6381ff43ce1f4d06852fc19a2f11d180f23dc32d9588bee2f149d/pexpect-4.9.0.tar.gz"
    sha256 "ee7d41123f3c9911050ea2c2dac107568dc43b2d3b0c7557a33212c398ead30f"
  end

  resource "prompt-toolkit" do
    url "https://files.pythonhosted.org/packages/7d/ea/39b988c938f75cb75d7045b5c69f8bfed47ee2152c8837fb403de29d6fb8/prompt_toolkit-3.0.53.tar.gz"
    sha256 "9ec8a0ad96d5c56148b3f914aa79c1564c3fde5d2e6b876e7bc327e353cf8fa6"
  end

  resource "psutil" do
    url "https://files.pythonhosted.org/packages/aa/c6/d1ddf4abb55e93cebc4f2ed8b5d6dbad109ecb8d63748dd2b20ab5e57ebe/psutil-7.2.2.tar.gz"
    sha256 "0746f5f8d406af344fd547f1c8daa5f5c33dbc293bb8d6a16d80b4bb88f59372"
  end

  resource "ptyprocess" do
    url "https://files.pythonhosted.org/packages/20/e5/16ff212c1e452235a90aeb09066144d0c5a6a8c0834397e03f5224495c4e/ptyprocess-0.7.0.tar.gz"
    sha256 "5c5d0a3b48ceee0b48485e0c26037c0acd7d29765ca3fbb5cb3831d347423220"
  end

  resource "pure-eval" do
    url "https://files.pythonhosted.org/packages/da/9f/abfd2959e9261dd5217ca8551d4de211ca6ab26fe9b72cf44731ff6c4442/pure_eval-0.2.4.tar.gz"
    sha256 "260c2774686e651b79f8b8e7fc9d80b3599ea6a66334b47d5f4abb69fc2c0ea1"
  end

  resource "pyfwup" do
    url "https://files.pythonhosted.org/packages/10/54/34dd89104a10ff0039e491d26507cc6bb04f212bb7c72d7b5a5132bed286/pyfwup-0.5.3.tar.gz"
    sha256 "70e971b586d3fc4fdcd8ebaa35eb3fdcac684eea075287d1a5a18e29e239b50e"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/49/2e/ced460408999b33da6b31b0021b0f37d329e202d4169aeb164493778f25b/pygments-2.21.0.tar.gz"
    sha256 "610ca751c9bc2492b38eb9a38a7fbc93edbbb2d7182edaf34e66ae493dee5c8c"
  end

  resource "pyusb" do
    url "https://files.pythonhosted.org/packages/00/6b/ce3727395e52b7b76dfcf0c665e37d223b680b9becc60710d4bc08b7b7cb/pyusb-1.3.1.tar.gz"
    sha256 "3af070b607467c1c164f49d5b0caabe8ac78dbed9298d703a8dbf9df4052d17e"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  resource "six" do
    url "https://files.pythonhosted.org/packages/94/e7/b2c673351809dca68a0e064b6af791aa332cf192da575fd474ed7d6f16a2/six-1.17.0.tar.gz"
    sha256 "ff70335d468e7eb6ec65b95b99d3a2836546063f63acc5171de367e834932a81"
  end

  resource "stack-data" do
    url "https://files.pythonhosted.org/packages/28/e3/55dcc2cfbc3ca9c29519eb6884dd1415ecb53b0e934862d3559ddcb7e20b/stack_data-0.6.3.tar.gz"
    sha256 "836a778de4fec4dcd1dcd89ed8abff8a221f58308462e1c4aa2a3cf30148f0b9"
  end

  resource "tabulate" do
    url "https://files.pythonhosted.org/packages/46/58/8c37dea7bbf769b20d58e7ace7e5edfe65b849442b00ffcdd56be88697c6/tabulate-0.10.0.tar.gz"
    sha256 "e2cfde8f79420f6deeffdeda9aaec3b6bc5abce947655d17ac662b126e48a60d"
  end

  resource "tqdm" do
    url "https://files.pythonhosted.org/packages/0d/ea/b2a5bd54b28a324dae8211928b2d730b6547500342c7e6c6dea08bd0a485/tqdm-4.70.1.tar.gz"
    sha256 "cefd0eca11b2a37a3aee776544d4f4ae913f02688135b5556b8788dfa474afc4"
  end

  resource "traitlets" do
    url "https://files.pythonhosted.org/packages/2c/2e/a7fbfe268c8a3b32546930c0297c101d65a4a14c304ad5790a9f478f0e4e/traitlets-5.16.1.tar.gz"
    sha256 "ed900c2b631aa3a112811139fa97b8d2c3bad5e989656bba4b7e52c7852c18c1"
  end

  resource "wcwidth" do
    url "https://files.pythonhosted.org/packages/8e/da/d59374b2c893ae70a41fdb064637ccef218f25df8c67e5431a96708235d9/wcwidth-0.9.5.tar.gz"
    sha256 "713534e2ecb16e0fc39f19e0a5dda997da76d010953e9e8f803e7971f8accd80"
  end

  # pygreat (the GreatFET communications library) lives in the libgreat repo
  # and is only published to PyPI as a wheel, so build it from the matching tag.
  resource "pygreat" do
    url "https://github.com/greatscottgadgets/libgreat/archive/refs/tags/v2026.0.0.tar.gz"
    sha256 "9f5873162d9122499b07702e8c18114e6c22f05f6f5c6091efece994a42b7a3b"
  end

  # Prebuilt device firmware (greatfet_usb.bin, flash_stub.bin) used by
  # `greatfet_firmware --autoflash`. Upstream only publishes these inside the
  # PyPI wheel; building them requires an ARM cross toolchain. This uses PyPI's
  # stable per-version wheel URL.
  resource "firmware" do
    url "https://pypi.org/packages/py3/g/greatfet/greatfet-2026.0.0-py3-none-any.whl"
    sha256 "b07d450247dd0b41f144b6637f1edbd80616321e2bb528a3160b14fd89d52aad"
  end

  def install
    venv = virtualenv_create(libexec, "python3.15")
    venv.pip_install resources.reject { |r| %w[pygreat firmware].include?(r.name) }

    resource("pygreat").stage do
      pin_git_version "host/pyproject.toml", resource("pygreat").version
      venv.pip_install Pathname.pwd/"host"
    end

    # Homebrew doesn't unpack .whl downloads, so extract the firmware directly.
    # Name each file so a missing blob fails the build instead of the test.
    firmware = %w[greatfet_usb.bin flash_stub.bin].map { |f| "greatfet/assets/#{f}" }
    system venv.root/"bin/python", "-m", "zipfile", "-e", resource("firmware").cached_download, "firmware"
    (buildpath/"host/greatfet/assets").install firmware.map { |f| buildpath/"firmware"/f }

    pin_git_version "host/pyproject.toml", version
    venv.pip_install_and_link buildpath/"host"

    if OS.linux?
      (lib/"udev/rules.d").install "host/greatfet/assets/54-greatfet-uaccess.rules"
      (lib/"udev/rules.d").install "host/greatfet/assets/54-greatfet-plugdev.rules"
    end
  end

  # Upstream derives the version from git tags via setuptools-git-versioning,
  # which isn't available in a release tarball.
  def pin_git_version(pyproject, ver)
    inreplace pyproject do |s|
      s.sub! 'dynamic = ["version"]', "version = \"#{ver}\""
      s.sub! "enabled = true", "enabled = false"
    end
  end

  def caveats
    on_linux do
      <<~EOS
        To access a GreatFET as a non-root user, install the udev rules:
          sudo cp #{opt_lib}/udev/rules.d/54-greatfet-uaccess.rules /etc/udev/rules.d/
          sudo udevadm control --reload-rules && sudo udevadm trigger
      EOS
    end
  end

  test do
    # Exits with ENODEV after printing host info since no GreatFET is attached.
    output = shell_output("#{bin}/greatfet_info --host 2>&1", Errno::ENODEV::Errno)
    assert_match "host module version: #{version}", output
    assert_match "No GreatFET devices found!", output
    assert_path_exists libexec/Language::Python.site_packages("python3.15")/"greatfet/assets/greatfet_usb.bin"
    system libexec/"bin/python", "-c", "import greatfet, pygreat, usb.backend.libusb1 as b; assert b.get_backend()"
  end
end
