Romy shared Ollama model-store lock patch
Target: Gentoo sci-ml/ollama-0.40.18

This is a Portage user patch for the upstream Gentoo ebuild. It is intended
for Linux and is installed under /etc/portage/patches.

Build a binary package without merging it into the build host:
  emerge --ask --verbose --buildpkgonly --usepkg=n --getbinpkg=n \
    --reinstall-atoms =sci-ml/ollama-0.40.18::gentoo

The patch does not change running Ollama processes. All Ollama processes
sharing a store must eventually use the patched build to coordinate through
the lock.
