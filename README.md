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

## Romy application packages

- `sci-ml/romy` (`9999` live ebuild) fetches the authoritative Romy source from `https://github.com/romy-prime/romy.git` (`main`) via `git-r3` and builds `romy-core` (with embedded Romy-Face browser UI), `romyctl`, `romy-store-migrate`, optional `romy-manager` (`USE=gui`), and optional systemd unit/sysusers/tmpfiles (`USE=systemd`).
- `sci-ml/romy-meta` (`9999` live meta package) pulls in `sci-ml/romy` and optional provider packages (`virtual/ollama` under `USE=ollama`, `sci-ml/romy-llama-cpp` under `USE=llama-cpp`).

## Custom provider packages

- `sci-ml/romy-ggml` is the Romy-maintained GGML provider. Its upstream project, checkout, source URLs, distfiles, patch filenames, and installed `libggml*` naming remain `ggml`. The `9999` live ebuild is intentionally retained as the current upstream checkout.
- `sci-ml/romy-llama-cpp` is the Romy-maintained `llama.cpp` provider (`llama-server`, `llama-cli`) built with dynamically loadable GGML backends (`GGML_BACKEND_DL=ON`) isolated under `/usr/$(get_libdir)/llama.cpp` so it coexists cleanly alongside `sci-ml/ggml` and `sci-ml/romy-ggml`.
- `sci-ml/romy-ollama` is the Romy-maintained Ollama provider. Its upstream project, source URLs, distfiles, executable (`/usr/bin/ollama`), init/systemd service names, and runtime identity remain `ollama`.
- `virtual/ggml` and `virtual/ollama` express interchangeable provider contracts where official Gentoo packages exist. Romy consumers should depend on these virtual contracts where provider substitution is intended.

The custom provider packages block installation alongside their upstream package when installed files would collide. The virtual packages use modern dependency alternatives; no legacy `PROVIDE` mechanism is used.

## Other packages

- `app-portage/setpkg` is an original utility, not an upstream repackage. Keep its package name and current implementation intact during this import. Error correction or a possible Rust/C rewrite is separate future work.
- `dev-python/pyvista`, `dev-python/pyvista-validation`, and `dev-python/scooby` are preserved as optional/legacy packages because earlier work used them. They are not dependencies of the Ollama/GGML provider stack and are not currently declared as Romy-manager dependencies.

Old Portage cache entries for retired DreamzInColor and Romy-AI experiments are not package source and are excluded. Those experiments, along with Frag-AI, are not current Romy products.

Romy application source and its in-tree documentation live in [romy](https://github.com/romy-prime/romy). Online project documentation and durable recall live in [romy-docs](https://github.com/romy-prime/romy-docs).
