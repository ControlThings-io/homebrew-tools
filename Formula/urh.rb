class Urh < Formula
  include Language::Python::Virtualenv

  desc "Universal Radio Hacker"
  homepage "https://github.com/jopohl/urh"
  url "https://files.pythonhosted.org/packages/dd/75/e3ce1cd756dc47ab42166d1ecfb9a9f5e34e2fcf78aeed0b9392313dc057/urh-2.10.0.tar.gz"
  sha256 "c9e2932bc0c7b155cfd9483c058b78d08b51c49cd041ab75a0f4a70fc6cce757"
  license "GPL-3.0-only"

  bottle do
    root_url "https://github.com/ControlThings-io/homebrew-tools/releases/download/urh-2.10.0"
    sha256 cellar: :any, arm64_tahoe:  "0bf840dcd119fe7e291b9d040e73c3c618f9b136799ae4f7bedcd722f184f710"
    sha256 cellar: :any, arm64_linux:  "4ad7cb303211fa1ab62b99639b3929312b508a53106f04128764028200ae40be"
    sha256 cellar: :any, x86_64_linux: "453d3c52c6db92ab35a7632510b6fd45ac04352a09bd94697747f1c8895c816e"
  end

  depends_on "pyqt-builder" => :build # sip-install, to build the minimal PyQt6 below
  depends_on "hackrf"
  depends_on "libbladerf"
  depends_on "librtlsdr"
  depends_on "numpy"
  depends_on "python@3.15"
  depends_on "qtbase"

  on_linux do
    depends_on "libxkbcommon" # PyQt6.QtGui
    depends_on "mesa" # PyQt6.QtGui links OpenGL
  end

  # Only Cython, psutil and setuptools come from PyPI: numpy is the `numpy`
  # formula, and PyQt6 is built in `install` from the two pyqt6 resources.
  # Cython and setuptools are runtime dependencies: URH uses them to rebuild
  # its SDR device backends from Edit > Options > Device (see `caveats`).
  #
  # PyQt6 is built with only the Qt modules URH imports, instead of depending
  # on the `pyqt` formula, which binds every Qt module and pulls in
  # QtWebEngine, QtMultimedia (GStreamer, ffmpeg) and more: about 2.8 GB on
  # Linux and 700 MB on macOS beyond `qtbase`. URH imports:
  # * PyQt6.QtCore, PyQt6.QtGui, PyQt6.QtWidgets - everywhere
  # * PyQt6.QtTest - urh/simulator/Simulator.py (QSignalSpy), at runtime
  # * PyQt6.sip - through the other modules
  # Same PyQt6 and PyQt6-sip versions as homebrew-core's `pyqt` formula.
  resource "cython" do
    url "https://files.pythonhosted.org/packages/98/de/dff7f5fcfd06a947b16bbd66568e3e8f291cd9a17c35fd04b43b5a7ad3bf/cython-3.3.2.tar.gz"
    sha256 "e789d9fd939b74fb8c572fc2b689e3b14bd141ba95243693a546064c8179a1d3"
  end

  resource "psutil" do
    url "https://files.pythonhosted.org/packages/aa/c6/d1ddf4abb55e93cebc4f2ed8b5d6dbad109ecb8d63748dd2b20ab5e57ebe/psutil-7.2.2.tar.gz"
    sha256 "0746f5f8d406af344fd547f1c8daa5f5c33dbc293bb8d6a16d80b4bb88f59372"
  end

  resource "pyqt6" do
    url "https://files.pythonhosted.org/packages/61/5f/39d2cf3eabc36006a5c87df6e1ed34928025b4a1768d752859bf404ec341/pyqt6-6.12.1.tar.gz"
    sha256 "17bb18b3ae953ab54b23026291ecea2579b028597b56c281a752c8ed66dd1a58"
  end

  resource "pyqt6-sip" do
    url "https://files.pythonhosted.org/packages/03/da/164fe6759acbd04c4523a9471c4d11f4b3c744182cb7bbd87faf249ce172/pyqt6_sip-13.13.1.tar.gz"
    sha256 "83c3c9cb93b6c631af7048084fb0f234b610a01edbf9b2b44c4ee4bda4197efe"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  # Treat 8-bit samples as signed on every CPU. A bare C `char` is unsigned on
  # ARM, so arm64 builds computed wrong magnitudes and demodulated int8 data
  # incorrectly (https://github.com/jopohl/urh/issues/1160, still open; the
  # archived upstream has no fix). Taken from the fork URH-NG:
  # https://github.com/PentHertz/urh-ng/commit/7306cca71ec0e30909744a6a15f2cda9b07196d7
  patch :DATA

  # The device backends built into the bottle. URH supports more (airspy,
  # limesdr, plutosdr, sdrplay, usrp); users add those by rebuilding the
  # backends from URH itself, without making them dependencies here.
  BUNDLED_BACKENDS = %w[bladerf hackrf rtlsdr].freeze
  ALL_BACKENDS = %w[airspy bladerf hackrf limesdr plutosdr rtlsdr sdrplay usrp].freeze

  def python3
    which("python3.15")
  end

  def install
    # Let Edit > Options > Device > Rebuild find SDR libraries installed with
    # Homebrew on every OS (upstream only looks in /usr/local and
    # /opt/homebrew, and only on macOS). On Linux, give an rpath to the rebuilt
    # backends, so they load without LD_LIBRARY_PATH, and to the program that
    # detects the bladeRF API version, which otherwise fails to run outside
    # Homebrew's build environment and makes bladerf.cpp fail to compile.
    rpath = 'runtime_library_dirs=library_dirs if sys.platform.startswith("linux") else None,'
    inreplace "src/urh/dev/native/ExtensionHelper.py" do |s|
      s.gsub! "    if sys.platform == \"darwin\":\n        for prefix in",
              "    include_dirs.append(\"#{HOMEBREW_PREFIX}/include\")\n    " \
              "library_dirs.append(\"#{HOMEBREW_PREFIX}/lib\")\n\n    " \
              "if sys.platform == \"darwin\":\n        for prefix in"
      s.gsub! "        language=language,\n    )",
              "        language=language,\n        #{rpath}\n    )"
      check_api_link = "                check_api_program,\n                library_dirs=library_dirs,\n"
      s.gsub! check_api_link, "#{check_api_link}                #{rpath}\n"
    end

    # The sdist ships C++ that Cython generated upstream (for its own set of
    # backends, and without the patch above): generate it again.
    rm Dir["src/urh/**/*.cpp"]

    venv = virtualenv_create(libexec, python3)
    venv.pip_install resources.reject { |r| r.name == "pyqt6" }

    # Build PyQt6 with only the Qt modules that URH uses (see the comment above
    # the resources), straight into the virtualenv, next to PyQt6-sip. No
    # plugins are built (they need QtDesigner and QtQml), and no dbus-python
    # support.
    pyqt6_modules = %w[QtCore QtGui QtWidgets QtTest]
    resource("pyqt6").stage do
      # Leave modules out with --disable rather than naming the wanted ones
      # with --enable: sip skips PyQt's configuration tests for --enable'd
      # modules, and those tests turn off features this Qt lacks (such as
      # Vulkan). Each sip/ subfolder is one module.
      unwanted = Pathname("sip").children.select(&:directory?).map { |d| d.basename.to_s } - pyqt6_modules
      system formula_opt_libexec("pyqt-builder")/"bin/sip-install",
             "--target-dir", venv.site_packages,
             "--scripts-dir", buildpath/"pyqt6-bin",
             "--confirm-license",
             "--no-designer-plugin", "--no-qml-plugin", "--no-dbus-python",
             *unwanted.flat_map { |m| ["--disable", m] },
             "--jobs", ENV.make_jobs.to_s
    end
    # With the configuration tests running, a module whose test fails is
    # dropped without an error, so check that each one was built.
    pyqt6_modules.each do |m|
      odie "PyQt6.#{m} was not built" if (venv.site_packages/"PyQt6").glob("#{m}.*").empty?
    end

    # Build exactly the bundled device backends: --with fails the build if a
    # library is missing, and --without keeps out any other SDR library that
    # happens to be installed. URH reads these flags from setup.py's argv,
    # which `--build-option` reaches. No build isolation: setup.py needs the
    # Cython and setuptools installed above.
    backend_flags = ALL_BACKENDS.map do |b|
      with = BUNDLED_BACKENDS.include?(b) ? "with" : "without"
      "--config-settings=--build-option=--#{with}-#{b}"
    end
    system libexec/"bin/python", "-m", "pip", "install",
           *std_pip_args(prefix: false, build_isolation: false), *backend_flags, "."
    bin.install_symlink libexec/"bin/urh", libexec/"bin/urh_cli"

    built = (venv.site_packages/"urh/dev/native/lib").glob("*.so").map { |f| f.basename.to_s.split(".").first }
    odie "Expected device backends #{BUNDLED_BACKENDS}, built #{built.sort}" if built.sort != BUNDLED_BACKENDS
  end

  def caveats
    <<~EOS
      URH includes device backends for HackRF, RTL-SDR and bladeRF.

      To use another SDR (Airspy, LimeSDR, PlutoSDR, SDRplay or USRP):
        1. Install its library, for example:
             brew install airspy        # or: limesuite, uhd
        2. In URH: Edit > Options... > Device > Native options > Rebuild
           (needs a C++ compiler: Xcode Command Line Tools on macOS, gcc on Linux).
        3. Restart URH.
      The rebuilt backends live inside this installation, so repeat step 2
      after `brew upgrade` or `brew reinstall` of urh.

      Optional extras that URH finds on its own:
        * GNU Radio backends: in Edit > Options... > Device > GNU Radio options,
          set "Python Interpreter" to a python3 that can `import gnuradio`.
        * RfCat plugin (YARD Stick One): put `rfcat` on your PATH, for example
          with `uv tool install rfcat`, or set its full path in the plugin settings.
    EOS
  end

  test do
    (testpath/"test.py").write <<~PYTHON
      import numpy as np
      from urh.signalprocessing.IQArray import IQArray
      from urh.util.GenericCRC import GenericCRC

      c = GenericCRC()
      expected = [0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 1, 1, 1, 0, 0]
      assert expected == c.crc([0, 1, 0, 1, 1, 0, 1, 0]).tolist()

      # 8-bit samples are signed on every CPU (patch :DATA, jopohl/urh#1160)
      iq = IQArray(np.array([127, -128], dtype=np.int8))
      assert abs(iq.magnitudes[0] - np.sqrt(127.0**2 + 128.0**2)) < 1e-3, iq.magnitudes[0]

      # The bundled device backends load
      from urh.dev.native.lib import bladerf, hackrf, rtlsdr

      # The minimal PyQt6 has every Qt module the GUI imports
      import urh.controller.MainController
      import urh.simulator.Simulator
    PYTHON
    system libexec/"bin/python", "test.py"

    # Test command-line functionality
    output = shell_output("#{bin}/urh_cli -pm 0 0 -pm 1 100 -mo ASK -sps 100 -s 2e3 " \
                          "-m 1010111100001 -f 868.3e6 -d RTL-TCP -tx 2>/dev/null", 1)
    assert_match "Modulating", output
    assert_match "Successfully modulated 1 messages", output
  end
end

__END__
diff --git a/src/urh/cythonext/path_creator.pyx b/src/urh/cythonext/path_creator.pyx
index 9b7a2214..85d56919 100644
--- a/src/urh/cythonext/path_creator.pyx
+++ b/src/urh/cythonext/path_creator.pyx
@@ -25,7 +25,7 @@ cpdef create_path(iq[:] samples, long long start, long long end, list subpath_ra
     cdef long long i,j,index, chunk_end, num_samples, pixels_on_path, samples_per_pixel
     num_samples = end - start
 
-    cdef dict type_lookup = {"char[:]": np.int8, "unsigned char[:]": np.uint8,
+    cdef dict type_lookup = {"signed char[:]": np.int8, "unsigned char[:]": np.uint8,
                              "short[:]": np.int16, "unsigned short[:]": np.uint16,
                              "float[:]": np.float32, "double[:]": np.float64}
 
diff --git a/src/urh/cythonext/signal_functions.pyx b/src/urh/cythonext/signal_functions.pyx
index 9a87dbf5..bb96fabe 100644
--- a/src/urh/cythonext/signal_functions.pyx
+++ b/src/urh/cythonext/signal_functions.pyx
@@ -44,7 +44,7 @@ cdef float get_noise_for_mod_type(str mod_type):
         return 0
 
 cdef get_numpy_dtype(iq cython_type):
-    if str(cython.typeof(cython_type)) == "char":
+    if str(cython.typeof(cython_type)) == "signed char":
         return np.int8
     elif str(cython.typeof(cython_type)) == "short":
         return np.int16
@@ -62,7 +62,7 @@ cpdef modulate_c(uint8_t[:] bits, uint32_t samples_per_symbol, str modulation_ty
     if dtype == np.int8:
         return __modulate(
             bits, samples_per_symbol, modulation_type, parameters, bits_per_symbol, carrier_amplitude,
-            carrier_frequency, carrier_phase, sample_rate, pause, start, <char>0, gauss_bt, filter_width
+            carrier_frequency, carrier_phase, sample_rate, pause, start, <signed char>0, gauss_bt, filter_width
         )
     elif dtype == np.int16:
         return __modulate(
@@ -264,7 +264,7 @@ cdef float[::1] costa_demod(IQ samples, float noise_sqrd, int loop_order, float
 
     cdef float[::1] result = np.empty(num_samples, dtype=np.float32)
 
-    if str(cython.typeof(samples)) == "char[:, ::1]":
+    if str(cython.typeof(samples)) == "signed char[:, ::1]":
         scale = 127.5
         shift = 0.5
     elif str(cython.typeof(samples)) == "unsigned char[:, ::1]":
@@ -340,7 +340,7 @@ cpdef np.ndarray[np.float32_t, ndim=1] afp_demod(IQ samples, float noise_mag,
     cdef float noise_sqrd = noise_mag * noise_mag, real = 0, imag = 0, magnitude = 0, max_magnitude
     cdef float complex tmp
 
-    if str(cython.typeof(samples)) == "char[:, ::1]":
+    if str(cython.typeof(samples)) == "signed char[:, ::1]":
         max_magnitude = sqrt(127*127 + 128*128)
     elif str(cython.typeof(samples)) == "unsigned char[:, ::1]":
         max_magnitude = sqrt(255*255)
diff --git a/src/urh/cythonext/util.pxd b/src/urh/cythonext/util.pxd
index dc02ba27..e1e37b2d 100644
--- a/src/urh/cythonext/util.pxd
+++ b/src/urh/cythonext/util.pxd
@@ -1,5 +1,11 @@
 ctypedef fused iq:
-    char
+    # Use "signed char" instead of plain "char" here: the C standard leaves the
+    # signedness of a bare char up to the platform (x86 defaults to signed,
+    # ARM/AArch64 defaults to unsigned). Our int8 sample data is always meant
+    # to be signed (see IQArray.from_file/.tofile), so pin it explicitly or
+    # this whole fused-type specialization silently reinterprets negative
+    # sample bytes as large positive values on ARM builds.
+    signed char
     unsigned char
     short
     unsigned short
