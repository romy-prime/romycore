# romycore Gentoo overlay

This is the Romy-maintained Gentoo overlay. It inherits from the official Gentoo repository through `masters = gentoo`; it is not a copy of the Gentoo tree.

The repository identity is `romycore`. Portage-generated `metadata/md5-cache/` content is intentionally not versioned.

## Package notes

- `sci-ml/romy-ollama` is the Romy-maintained Ollama package atom. It retains upstream Ollama source names, the `/usr/bin/ollama` executable, `ollama` init/systemd service naming, and the `ollama` runtime account/group. It strongly blocks the upstream `sci-ml/ollama` package to avoid file and service collisions.
- `sci-ml/ggml` carries local Gentoo build integration for the configured CPU and accelerator backends.
- Other package atoms are retained as present in the imported `allen` overlay; they are not renamed merely because this repository has a new identity.

The Go application source and its in-tree documentation live in [romy](https://github.com/romy-prime/romy). Online project documentation and durable recall live in [romy-docs](https://github.com/romy-prime/romy-docs).
