class GnuradioQt6 < Formula
  include Language::Python::Virtualenv

  desc "SDK for signal processing blocks to implement software radios (Qt6 main branch)"
  homepage "https://www.gnuradio.org/"
  # Pinned commit on GNU Radio's `main` branch, which has moved gr-qtgui and
  # GRC-Qt to Qt6/PyQt6. To update: replace `revision` with a newer main commit
  # (`git ls-remote https://github.com/gnuradio/gnuradio.git refs/heads/main`)
  # and bump the date in `version`.
  url "https://github.com/gnuradio/gnuradio.git",
      revision: "3d33e04a249b31ef32106d275b927a7c4cf86425"
  version "3.11.0.0-git20261112"
  license "GPL-3.0-or-later"
  head "https://github.com/gnuradio/gnuradio.git", branch: "main"

  livecheck do
    skip "Pinned to a commit on the main branch"
  end

  bottle do
    root_url "https://github.com/ControlThings-io/homebrew-tools/releases/download/gnuradio-qt6-3.11.0.0-git20261112"
    sha256 cellar: :any, arm64_tahoe:  "6e24241a957d2e1c2c5feb2fa2dd274cdb281842425326a0382861de4c8c453c"
    sha256 cellar: :any, arm64_linux:  "eaa7b61e8c59708eea411c29948449157655497e9a136acda60cd20c4761b8c2"
    sha256 cellar: :any, x86_64_linux: "9e890eb183597df38418bb6876cc0cb4b09539d22a227b866768fe556d7663a9"
  end

  depends_on "cmake" => :build
  depends_on "cppzmq" => :build
  depends_on "pkgconf" => :build
  depends_on "pybind11" => :build
  depends_on "pyqt-builder" => :build # sip-install, to build the minimal PyQt6 below
  depends_on "adwaita-icon-theme"
  depends_on "boost"
  depends_on "fftw"
  depends_on "fmt"
  depends_on "gmp"
  depends_on "gsl"
  depends_on "gtk+3"
  depends_on "jack"
  depends_on "libsndfile"
  depends_on "libyaml"
  depends_on "numpy" => :no_linkage
  depends_on "portaudio"
  depends_on "pygobject3" => :no_linkage
  depends_on "python@3.15"
  depends_on "qtbase" # Qt6: Core, Gui, Widgets, OpenGL, PrintSupport
  depends_on "qtsvg" # Qt6 Svg: PyQt6.QtSvg (GRC export) and Qwt
  depends_on "qwt" # Qwt built against Qt6
  depends_on "rpds-py" => :no_linkage
  depends_on "soapysdr"
  depends_on "spdlog"
  depends_on "uhd"
  depends_on "volk"
  depends_on "zeromq"

  uses_from_macos "libxml2", since: :ventura
  uses_from_macos "libxslt"

  on_linux do
    depends_on "alsa-lib"
    depends_on "libunwind"
    depends_on "libxkbcommon" # PyQt6.QtGui, when the linker keeps unused libraries
    depends_on "mesa" # gr-qtgui links OpenGL
    depends_on "zlib-ng-compat" # lxml, when the linker keeps unused libraries
  end

  conflicts_with "gnuradio", because: "both install the same files"

  # Resources for Python packages based on .conda/recipe/meta.yaml
  # Currently skipping `matplotlib` and `scipy` extra dependencies.
  #
  # The following are paths where packages are used:
  # * click - gr-utils/modtool/cli/
  # * jsonschema - grc/blocks/json_config.block.yml
  # * lxml - grc/converter/xml.py
  # * mako - grc/
  # * packaging - CMakeLists.txt
  # * pygccxml - gr-utils/blocktool/core/parseheader.py
  # * pyyaml - grc/ and gnuradio.blocks (variable_save_restore.py)
  # * setuptools - gr-utils/modtool/cli/base.py
  #
  # PyQt6 is built here from the two pyqt6 resources instead of depending on
  # the `pyqt` formula. `pyqt` binds every Qt module and so pulls in
  # QtWebEngine, QtMultimedia (ffmpeg, GStreamer, GTK4), Qt3D, QtQuick3D and
  # more. GNU Radio's Python code (gr-qtgui blocks and widgets, GRC-Qt, the
  # generated flowgraph templates and gr-filter's design tool) only imports:
  # * PyQt6.QtCore, PyQt6.QtGui, PyQt6.QtWidgets - everywhere
  # * PyQt6.sip - qtgui sinks in generated flowgraphs (sip.wrapinstance)
  # * PyQt6.uic - GRC-Qt example and OOT browsers (.ui files use QtWidgets only)
  # * PyQt6.QtSvg, PyQt6.QtPrintSupport - GRC-Qt (grc/gui_qt/Utils.py, imported at startup)
  # * PyQt6.QtWebEngineWidgets - optional: GRC-Qt's wiki tab hides itself without it
  # * PyQt6.QtTest - GRC's test suite only
  # Install the `pyqt` formula to get the wiki tab: Python then finds the full
  # PyQt6 in site-packages before this one.

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/9a/8e/82a0fe20a541c03148528be8cac2408564a6c9a0cc7e9171802bc1d26985/attrs-26.1.0.tar.gz"
    sha256 "d03ceb89cb322a8fd706d4fb91940737b6642aa36998fe130a9bc96c985eff32"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/c7/0e/7fa0ef50764b67090eca4114772a2abf8b6148198475e54c660b97caeee6/click-8.5.0.tar.gz"
    sha256 "ba0d2089de75ea0310e2dde03160e6ca10009947fb95a182f9b54021bb272e34"
  end

  resource "jsonschema" do
    url "https://files.pythonhosted.org/packages/b3/fc/e067678238fa451312d4c62bf6e6cf5ec56375422aee02f9cb5f909b3047/jsonschema-4.26.0.tar.gz"
    sha256 "0c26707e2efad8aa1bfc5b7ce170f3fccc2e4918ff85989ba9ffa9facb2be326"
  end

  resource "jsonschema-specifications" do
    url "https://files.pythonhosted.org/packages/19/74/a633ee74eb36c44aa6d1095e7cc5569bebf04342ee146178e2d36600708b/jsonschema_specifications-2025.9.1.tar.gz"
    sha256 "b540987f239e745613c7a9176f3edb72b832a4ac465cf02712288397832b5e8d"
  end

  resource "lxml" do
    url "https://files.pythonhosted.org/packages/23/ad/28ecd7cb894d172f3c9c80a075eeeb2017ac62e3632cee05a5f9493547eb/lxml-6.1.3.tar.gz"
    sha256 "45222d94ddd511536f3b2f7d9deae3b2339b4ce0f075f1ca25703b07cad9dd21"
  end

  resource "mako" do
    url "https://files.pythonhosted.org/packages/5a/09/e07c4b5579a79f4b16f8d4f29f6c54514ac787c4ad506b8c4f28a0e6b0bf/mako-1.4.3.tar.gz"
    sha256 "cd6537fe88d5fec315c55c2f8529bc4ce7a9a352ad7db3eeaa6a66e2dd4ec37a"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/7d/fa/3944b40b07da9ce895c0e6303a5ab7d53da063554f534556b134a54d6093/packaging-26.3.tar.gz"
    sha256 "94edc256424af38762eb31306eed28beb9f0efc50a8837492c9d6fd6004aed79"
  end

  resource "pygccxml" do
    url "https://files.pythonhosted.org/packages/5e/ef/e2752b28eb259e5ecc82dd1c4063cb0289969fae414d33445b533cc97ea3/pygccxml-3.0.2.tar.gz"
    sha256 "e1a8c738765f4eb2819cc7439975631f838e59a1cf3fa49896e0a1967c5e2bee"
  end

  # Same PyQt6 and PyQt6-sip versions as homebrew-core's `pyqt` formula.
  resource "pyqt6" do
    url "https://files.pythonhosted.org/packages/61/5f/39d2cf3eabc36006a5c87df6e1ed34928025b4a1768d752859bf404ec341/pyqt6-6.12.1.tar.gz"
    sha256 "17bb18b3ae953ab54b23026291ecea2579b028597b56c281a752c8ed66dd1a58"
  end

  resource "pyqt6-sip" do
    url "https://files.pythonhosted.org/packages/03/da/164fe6759acbd04c4523a9471c4d11f4b3c744182cb7bbd87faf249ce172/pyqt6_sip-13.13.1.tar.gz"
    sha256 "83c3c9cb93b6c631af7048084fb0f234b610a01edbf9b2b44c4ee4bda4197efe"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/05/8e/961c0007c59b8dd7729d542c61a4d537767a59645b82a0b521206e1e25c2/pyyaml-6.0.3.tar.gz"
    sha256 "d76623373421df22fb4cf8817020cbb7ef15c725b9d5e45f17e189bfc384190f"
  end

  resource "referencing" do
    url "https://files.pythonhosted.org/packages/22/f5/df4e9027acead3ecc63e50fe1e36aca1523e1719559c499951bb4b53188f/referencing-0.37.0.tar.gz"
    sha256 "44aefc3142c5b842538163acb373e24cce6632bd54bdb01b21ad5863489f50d8"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  def install
    ENV["XML_CATALOG_FILES"] = etc/"xml/catalog"

    site_packages = Language::Python.site_packages(python3)
    venv = virtualenv_create(libexec/"venv", python3)
    venv.pip_install resources.reject { |r| r.name.start_with?("pyqt6") || r.name == "pyyaml" }
    ENV.prepend_create_path "PYTHONPATH", venv.root/site_packages

    # Build PyQt6 with only the Qt modules that GNU Radio uses (see the
    # comment above the resources). It goes in its own directory: a .pth file
    # adds it to the virtualenv and to Homebrew's python3, after site-packages,
    # so a full `pyqt` install takes precedence when present. No plugins are
    # built (they need QtDesigner and QtQml), and no dbus-python support.
    # PyYAML goes in the same directory, because `from gnuradio import blocks`
    # imports `yaml` and Homebrew's python3 must find it too.
    pyqt6_dir = libexec/"pyqt6"
    # PyQt6-sip goes first: pip's --target skips a package folder (PyQt6/)
    # that already exists, while sip-install adds its files next to it.
    %w[pyqt6-sip pyyaml].each do |r|
      resource(r).stage do
        system python3, "-m", "pip", "install", *std_pip_args(prefix: false, build_isolation: true),
               "--target=#{pyqt6_dir}", "."
      end
    end
    pyqt6_modules = %w[QtCore QtGui QtWidgets QtSvg QtPrintSupport]
    resource("pyqt6").stage do
      # Leave modules out with --disable rather than naming the wanted ones
      # with --enable: sip skips PyQt's configuration tests for --enable'd
      # modules, and those tests turn off features this Qt lacks (such as
      # Vulkan). Each sip/ subfolder is one module.
      unwanted = Pathname("sip").children.select(&:directory?).map { |d| d.basename.to_s } - pyqt6_modules
      system formula_opt_libexec("pyqt-builder")/"bin/sip-install",
             "--target-dir", pyqt6_dir,
             "--scripts-dir", libexec/"pyqt6-bin",
             "--confirm-license",
             "--no-designer-plugin", "--no-qml-plugin", "--no-dbus-python",
             *unwanted.flat_map { |m| ["--disable", m] },
             "--jobs", ENV.make_jobs.to_s
    end
    odie "PyQt6.sip is missing from #{pyqt6_dir}" if (pyqt6_dir/"PyQt6").glob("sip.*").empty?
    # With the configuration tests running, a module whose test fails is
    # dropped without an error, so check that each one was built.
    pyqt6_modules.each do |m|
      odie "PyQt6.#{m} was not built" if (pyqt6_dir/"PyQt6").glob("#{m}.*").empty?
    end
    # Needed before CMake runs: gr-qtgui and GRC check `import PyQt6` at configure time.
    (venv.site_packages/"homebrew-gnuradio-pyqt6.pth").write "#{opt_libexec}/pyqt6\n"
    ENV.append_path "PYTHONPATH", pyqt6_dir

    # Homebrew-specific workaround due to sandbox usage breaking GTK functionality
    inreplace "grc/CMakeLists.txt", "; gi.require_version('Gtk', '3.0');", "; import sys; sys.exit();" if OS.mac?

    # Avoid references to the Homebrew shims directory
    inreplace "CMakeLists.txt" do |s|
      s.gsub! "${CMAKE_C_COMPILER}", ENV.cc
      s.gsub! "${CMAKE_CXX_COMPILER}", ENV.cxx
    end

    args = %W[
      -DGR_PKG_CONF_DIR=#{etc}/gnuradio/conf.d
      -DGR_PREFSDIR=#{etc}/gnuradio/conf.d
      -DGR_PYTHON_DIR=#{prefix}/#{site_packages}
      -DENABLE_DEFAULT=OFF
      -DPYTHON_EXECUTABLE=#{venv.root}/bin/python
      -DPYTHON_VERSION_MAJOR=3
      -DENABLE_TESTING=OFF
      -DENABLE_INTERNAL_VOLK=OFF
    ]

    # Point FindQwt.cmake at the Qt6 Qwt keg explicitly. Upstream's finder only
    # searches standard system paths (gnuradio/gnuradio#8249).
    if OS.mac?
      args += %W[
        -DQWT_LIBRARIES=#{formula_opt_lib("qwt")}/qwt.framework/qwt
        -DQWT_INCLUDE_DIRS=#{formula_opt_lib("qwt")}/qwt.framework/Headers
      ]
    else
      qwt_lib = formula_opt_lib("qwt")/shared_library("libqwt")
      if qwt_lib.exist?
        args += %W[
          -DQWT_LIBRARIES=#{qwt_lib}
          -DQWT_INCLUDE_DIRS=#{formula_opt_include("qwt")}
        ]
      end
    end

    # Components are force-enabled, so CMake stops with a fatal error (instead
    # of silently skipping the component) if a dependency such as Qt6, Qwt or
    # PyQt6 is not found.
    enabled = %w[GNURADIO_RUNTIME GRC PYTHON VOLK]
    enabled_modules = %w[GR_ANALOG GR_AUDIO GR_BLOCKS GR_BLOCKTOOL
                         GR_CHANNELS GR_DIGITAL GR_DTV GR_FEC GR_FFT GR_FILTER
                         GR_MODTOOL GR_NETWORK GR_QTGUI GR_SOAPY GR_TRELLIS
                         GR_UHD GR_UTILS GR_VOCODER GR_WAVELET GR_ZEROMQ GR_PDU]
    (enabled + enabled_modules).each do |c|
      args << "-DENABLE_#{c}=ON"
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    bin.children.reject(&:executable?).map(&:unlink)
    # Windows-only DLL path helper, installed on every platform.
    rm bin/"setup_gr.py"

    # Create a directory for Homebrew to put .pth files pointing to GNU Radio
    # plugins installed by other packages. An automatically-loaded module adds
    # this directory to the package search path.
    plugin_pth_dir = etc/"gnuradio/plugins.d"
    plugin_pth_dir.mkpath

    (venv.site_packages/"homebrew_gr_plugins.py").write <<~PYTHON
      import site
      site.addsitedir("#{plugin_pth_dir}")
    PYTHON

    pth_contents = "#{prefix}/#{site_packages}\nimport homebrew_gr_plugins\n"
    (venv.site_packages/"homebrew-gnuradio.pth").write pth_contents

    # Let Homebrew's python3 find the minimal PyQt6 and PyYAML too, so
    # flowgraphs also run as `python3 flowgraph.py`.
    (prefix/site_packages/"homebrew-gnuradio-pyqt6.pth").write "#{opt_libexec}/pyqt6\n"
  end

  def caveats
    <<~EOS
      This is a build of GNU Radio's development (main) branch with Qt6.
      Out-of-tree modules written for GNU Radio 3.10 may need porting.

      The Qt front end of GNU Radio Companion can be started with:
        gnuradio-companion --qt

      GNU Radio uses its own minimal PyQt6 (QtCore, QtGui, QtWidgets, QtSvg,
      QtPrintSupport). The documentation tab of `gnuradio-companion --qt`
      needs QtWebEngine; to enable it, install the full bindings:
        brew install pyqt
    EOS
  end

  test do
    # Version strings on main come from `git describe`, so check the build
    # configuration instead: the Qt6 GUI blocks must be present.
    components = shell_output("#{bin}/gnuradio-config-info --enabled-components")
    assert_match "gr-qtgui", components
    assert_match "gnuradio-companion", components

    (testpath/"test.c++").write <<~CPP
      #include <gnuradio/top_block.h>
      #include <gnuradio/blocks/null_source.h>
      #include <gnuradio/blocks/null_sink.h>
      #include <gnuradio/blocks/head.h>
      #include <gnuradio/gr_complex.h>

      class top_block : public gr::top_block {
      public:
        top_block();
      private:
        gr::blocks::null_source::sptr null_source;
        gr::blocks::null_sink::sptr null_sink;
        gr::blocks::head::sptr head;
      };

      top_block::top_block() : gr::top_block("Top block") {
        long s = sizeof(gr_complex);
        null_source = gr::blocks::null_source::make(s);
        null_sink = gr::blocks::null_sink::make(s);
        head = gr::blocks::head::make(s, 1024);
        connect(null_source, 0, head, 0);
        connect(head, 0, null_sink, 0);
      }

      int main(int argc, char **argv) {
        top_block top;
        top.run();
      }
    CPP

    system ENV.cxx, testpath/"test.c++", "-std=c++17", "-I#{formula_opt_include("boost")}", "-L#{lib}",
                    "-lgnuradio-blocks", "-lgnuradio-runtime", "-lgnuradio-pmt",
                    "-L#{formula_opt_lib("fmt")}", "-lfmt",
                    "-o", testpath/"test"
    system "./test"

    # Every PyQt6 module that GNU Radio imports must be in the minimal build,
    # including what GRC-Qt loads at startup.
    system python3, "-c", <<~PYTHON
      from PyQt6 import QtCore, QtGui, QtWidgets, QtSvg, QtPrintSupport, sip, uic
      import gnuradio.grc.gui_qt.Utils
    PYTHON

    (testpath/"test.py").write <<~PYTHON
      from gnuradio import blocks
      from gnuradio import gr
      from gnuradio import qtgui  # fails if the Qt6 GUI module is missing

      class top_block(gr.top_block):
          def __init__(self):
              gr.top_block.__init__(self, "Top Block")
              self.samp_rate = 32000
              s = gr.sizeof_gr_complex
              self.blocks_null_source_0 = blocks.null_source(s)
              self.blocks_null_sink_0 = blocks.null_sink(s)
              self.blocks_head_0 = blocks.head(s, 1024)
              self.connect((self.blocks_head_0, 0),
                           (self.blocks_null_sink_0, 0))
              self.connect((self.blocks_null_source_0, 0),
                           (self.blocks_head_0, 0))

      def main(top_block_cls=top_block, options=None):
          tb = top_block_cls()
          tb.start()
          tb.wait()

      main()
    PYTHON
    system python3, testpath/"test.py"
  end
end
