# Gentoo target configuration snapshot

This directory is reserved for the **known-working Gentoo Portage configuration used to build and validate Romy on the ZN2 development machine**.

## Layout

Copy the *contents* of `/etc/portage/` directly into this directory. The resulting layout should mirror the Portage configuration tree, for example:

- `make.conf`
- `package.use/`
- `package.accept_keywords/`
- `package.env/`
- `env/`
- `package.mask/`
- `package.unmask/`
- `package.license/`
- `package.cflags/`
- `repos.conf/`
- any other files, directories, or project-specific configuration cells present under `/etc/portage/`

The list above is illustrative, not an allowlist. Preserve the actual directory structure and project-related files from the machine rather than recreating or simplifying the configuration by hand.

## Capture procedure

From the ZN2 development machine, after updating the local checkout:

```sh
cd ~/src/romycore
git pull --ff-only origin main
mkdir -p targets/gentoo
cp -a /etc/portage/. targets/gentoo/
```

Review the result before staging:

```sh
git status --short
find targets/gentoo -type f -o -type l | sort
```

Then inspect the files for credentials, access tokens, private URLs, passwords, signing keys, or unrelated personal/system secrets before committing. This repository is public. Redact secrets while retaining the effective non-secret build settings; do not publish credentials merely to preserve a literal copy. Where a private value is required for a working local configuration, document the variable/name and keep its value outside Git.

## Purpose and boundary

- This is a **target-specific reference snapshot**, not a portable default configuration and not an input that the ebuild automatically copies into `/etc/portage`.
- It records the Portage configuration that produced a known-working build on this Gentoo target, including USE choices, accepted keywords, package-level overrides, compiler/build flags and project-specific package configuration.
- The ebuilds in the overlay remain the package definitions. This target snapshot records the configuration used to select and build them.
- Other Gentoo machines must use their own target configuration. Do not assume the ZN2 USE flags, compiler settings, GPU stack, paths, or package versions apply to every installation.
- Preserve the files' names and grouping as found under `/etc/portage`. Each Portage configuration cell should remain independently readable and maintainable.

Record capture date, Gentoo profile, Portage version, and the relevant system/compiler identity in a separate target note after the files have been reviewed. Do not guess or fill those values from another machine.

