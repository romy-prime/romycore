# romycore Gentoo overlay

This is the Romy-maintained Gentoo overlay. It inherits from the official Gentoo repository through `masters = gentoo`; it is not a copy of the Gentoo tree.

## Add the overlay

Install Gentoo's standard repository manager if needed, then add and sync this repository:

```sh
emerge --ask app-eselect/eselect-repository
eselect repository add romycore git https://github.com/romy-prime/romycore.git
emaint sync -r romycore
```

The standard `eselect repository` module manages `/etc/portage/repos.conf`; Romy does not provide a separate repository-management selector.

## Custom provider packages

- `sci-ml/romy-ggml` is the Romy-maintained GGML provider. Its upstream project, checkout, source URLs, distfiles, and patch filenames remain named `ggml`. The `9999` live ebuild is intentionally retained as the current upstream checkout.
- `sci-ml/romy-ollama` is the Romy-maintained Ollama provider. Its upstream project, source URLs, distfiles, executable (`/usr/bin/ollama`), init/systemd service names, and runtime identity remain `ollama`.
- `virtual/ggml` maps GGML provider choices to their ABI subslots and forwards backend/CPU USE flags. `virtual/ollama` expresses the interchangeable Ollama package providers. Romy consumers should depend on these virtual contracts where provider substitution is intended.

The custom provider packages block installation alongside their upstream package when installed files would collide. The virtual packages use modern dependency alternatives; no legacy `PROVIDE` mechanism is used.

## Other packages

`app-portage/setpkg` is an original utility in this overlay, not an upstream package. Its current implementation is retained unchanged for now; redesign work is separate. Other package trees are imported from the Allen overlay as provided.

Romy application source and its in-tree documentation live in [romy](https://github.com/romy-prime/romy). Online project documentation and durable recall live in [romy-docs](https://github.com/romy-prime/romy-docs).
