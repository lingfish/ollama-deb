# ollama-deb: ollama .deb packages and APT repository for Debian

![GitHub Release](https://img.shields.io/github/v/release/lingfish/ollama-deb)

Install [ollama](https://github.com/ollama/ollama/) on Debian and Debian-based distributions with
`apt install ollama`. This is an unofficial APT repository of native `.deb` packages, built automatically by a GitHub
workflow from every upstream ollama release tag, for `amd64` and `arm64`.

**Full installation instructions: <https://lingfish.github.io/ollama-deb/>**

## Quick start

With [extrepo](https://lingfish.github.io/ollama-deb/#using-extrepo). Enabling the `non-free` policy adds the NVIDIA
and AMD GPU packages; leave it off on free-software-only systems:

```bash
sudo sed -i 's/^# - non-free$/- non-free/' /etc/extrepo/config.yaml
sudo extrepo enable ollama
sudo apt update
sudo apt install ollama
```

Or [add the repository manually](https://lingfish.github.io/ollama-deb/#manual-repo-setup).

## Why use these packages instead of the install script?

- **Upgrades with `apt upgrade`**, alongside the rest of your system, and clean removal with `apt remove` or `apt purge`
- **A service that is installed, enabled and started for you** (`systemd` on systemd systems, `init.d` on
  sysvinit/OpenRC), running as a dedicated `ollama` system user
- **The same files as the upstream binary tarballs** from [their releases page](https://github.com/ollama/ollama/releases),
  plus the source documentation
- **GPU backends as optional packages**, so you only install what your hardware needs
- **Release candidates** from a separate `rc` suite

## Packages

The shared libraries that the ollama team put into their binary tarballs are split into three packages:

- `libollama-common` (CPU dispatch + Vulkan): required by `ollama`
- `libollama-nvidia` (NVIDIA CUDA backend): optional
- `libollama-amd` (AMD ROCm backend): optional

CPU inference works out of the box. GPU packages are additive.

For Vulkan GPU acceleration on Linux, a Vulkan ICD driver must be installed separately. See
[Vulkan Support](https://lingfish.github.io/ollama-deb/#vulkan-support) in the documentation.

A [CHANGELOG](CHANGELOG.md) is maintained tracking packaging changes.

<a href="https://www.buymeacoffee.com/lingfish" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-red.png" alt="Buy Me A Coffee" style="height: 60px !important;width: 217px !important;" ></a>

## News

> [!NOTE]
> ### `extrepo` now supported!
> For easier repo installation, you can now use `extrepo`.
> See the [documentation](https://lingfish.github.io/ollama-deb/#using-extrepo) for details.

> [!NOTE]
> ### Repo URL migration
> The repo URL has moved from `ollama-repo.jason-9eb.workers.dev` to `packages.lingfish.net`.
> The old URL will continue to work, but new installations should use the new URL.
> See the [documentation](https://lingfish.github.io/ollama-deb/) for details.

> [!NOTE]
> ### Breaking repo changes!
> Whilst things were broken with the repo, I took the time to change some things:
> - You will need to update your `sources.list` to change from `main` to `non-free`. **Note:** Users on Trisquel/free systems may prefer using the `main` component instead.
> - `rc` builds are now in their own suite too, so there's no need anymore for previous `apt` pinning instructions
> (feel free, and I recommend, removing the pin file if you previously had one).
> - I will only be hosting the latest versions of released and `rc` packages.
> - As of 20 April, 2026, builds (and hence packages) were broken. This is due to the ollama team now pushing builds (specifically nvidia libraries) that are greater than 2GB in size,
> which breaks GitHub release upload limits. Therefore, packages cannot be uploaded to GitHub releases anymore, due to their size.
>
> Please see the [documentation](https://lingfish.github.io/ollama-deb/) for updated info.

> [!NOTE]
> The `sources.list` codename has changed from Debian distro names (like `bookworm`) to `stable`. Ollama themselves don't
> specify what releases/distros they support, so I've changed to using an agnostic one too. `bookworm` will remain for a
> while, and then be removed.
