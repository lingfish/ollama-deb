---
title: Install ollama on Debian with apt (.deb packages)
description: Unofficial APT repository of ollama .deb packages for Debian and Debian-based distributions. Install with apt and get a systemd service, a dedicated system user, and optional NVIDIA CUDA, AMD ROCm and Vulkan GPU support.
heading: ollama for Debian
subtitle: Unofficial APT repository of ollama .deb packages
url: https://lingfish.github.io/ollama-deb/
google_site_verification: 5AnCS6r6wSTWBIdwq-EGIfGpmGUfgHx2huAlwVI_9Zw
indexnow_key: 4cca58a2f66cff103b91028a208256d0
---

This is an unofficial APT repository that provides [ollama](https://ollama.com) as native `.deb` packages for
Debian and Debian-based distributions, on `amd64` and `arm64`. Packages are built automatically from
every upstream ollama release, so you can `apt install ollama` and keep it updated with the rest of your system.

## Why use these packages instead of the install script?

The official `curl | sh` install script works, but it leaves files that `apt` doesn't know about. These packages
give you:

- **Upgrades with `apt upgrade`**, alongside the rest of your system, and clean removal with `apt remove` or `apt purge`
- **A service that is installed, enabled and started for you** (`systemd`, or `init.d` on sysvinit/OpenRC), running as
  a dedicated `ollama` system user
- **GPU backends as optional packages**: NVIDIA CUDA (`libollama-nvidia`) and AMD ROCm (`libollama-amd`). CPU and
  Vulkan support are included by default
- **Release candidates** from a separate `rc` suite, if you want to test upcoming versions
- **Easy setup with [extrepo](#using-extrepo)**, or a few manual commands

Source, packaging and issues are on [GitHub](https://github.com/lingfish/ollama-deb).

## Notes for existing users

> [!NOTE]
> The repo URL has moved from `ollama-repo.jason-9eb.workers.dev` to `packages.lingfish.net`.
> The old URL continues to work, but new installations should use the new URL.
> To update existing sources, run:
> ```bash
> sudo sed -i 's|ollama-repo.jason-9eb.workers.dev|packages.lingfish.net|g' /etc/apt/sources.list.d/ollama*.list /etc/apt/sources.list.d/ollama*.sources
> ```
>
> Then run `sudo apt update` to refresh your package lists.

> [!NOTE]
> The `sources.list` codename has changed from Debian distro names (like `bookworm`) to `stable`. Ollama themselves
> don't specify what releases/distros they support, so I've changed to using an agnostic one too. `bookworm` has been
> removed.

> [!NOTE]
> The component has also changed from `main` to `non-free` to reflect the proprietary GPU libraries included in the
> packages. However, a `main` component is also available containing only libre binaries (without proprietary GPU
> backends) for users on free systems like Trisquel.

## Overview

Setting up this repository involves three steps:

1. Add the GPG key
2. Add the repository source
3. Install ollama

This can be done manually, or you can use [extrepo](https://manpages.debian.org/trixie/extrepo/extrepo.1p.en.html) (1p).

## Repository setup

### Using extrepo

The repository has two components, and extrepo picks them based on the license policies enabled in
`/etc/extrepo/config.yaml`:

| Component  | extrepo policy | Packages                                                                     |
|------------|----------------|------------------------------------------------------------------------------|
| `main`     | `main`         | `ollama`, `libollama-common` (CPU and Vulkan only, libre binaries)           |
| `non-free` | `non-free`     | everything in `main`, plus `libollama-nvidia` (CUDA) and `libollama-amd` (ROCm) |

Most users want the GPU backends, so enable the `non-free` policy by uncommenting it in `/etc/extrepo/config.yaml`:

```yaml
enabled_policies:
- main
# - contrib
- non-free
```

This is a quick `sed` if you want:

```bash
sudo sed -i 's/^# - non-free$/- non-free/' /etc/extrepo/config.yaml
```

> [!NOTE]
> On Trisquel or other free-software-only systems, leave the default config (only `main` enabled). You'll get the
> `main` component, with no proprietary GPU libraries.

Then enable the repository and update your package lists:

```bash
sudo extrepo enable ollama
sudo apt update
```

If you had already enabled the repository before changing the policies, run `sudo extrepo update ollama` instead of
`enable` so the components are recalculated. extrepo may print "note the repository isn't enabled" when you do this;
that message is harmless and the repository stays enabled.

Then proceed to [package installation](#package-installation).

### Manual repo setup

#### Add GPG key

```bash
curl https://raw.githubusercontent.com/lingfish/ollama-deb/refs/heads/main/repository-key.asc | sudo gpg -o /etc/apt/keyrings/ollama-repo.gpg --dearmor
```

#### Add repository

The examples below use the `non-free` component, which contains every package. On Trisquel or other
free-software-only systems, replace `non-free` with `main` to get only the libre packages (see the
[component table](#using-extrepo) above).

Click to expand which format you need:

<details>
<summary>Pre deb822 file format</summary>

```bash
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/ollama-repo.gpg] https://packages.lingfish.net/apt stable non-free" | sudo tee /etc/apt/sources.list.d/ollama.list
```

</details>

<details>
<summary>New deb822 file format</summary>

```bash
cat <<EOF | sudo tee /etc/apt/sources.list.d/ollama.sources
Types: deb
URIs: https://packages.lingfish.net/apt/
Suites: stable
Components: non-free
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/ollama-repo.gpg
EOF
```

</details>

Of course, you could just paste the above into your favourite editor and save as root.

#### Update package lists

```bash
sudo apt update
```

> [!NOTE]
> The repo URL used to be a Cloudflare worker (`ollama-repo.jason-9eb.workers.dev`). It now points to `packages.lingfish.net`. The old URL will continue to work. See [here](https://github.com/lingfish/ollama-deb/issues/5) for details.
> This URL points to a Cloudflare worker. I do this in my free time, and I'm not willing to pay for hosting the (abnormally-large) package files.

## Package installation

Install ollama directly from the repository:

```bash
sudo apt install ollama
```

> [!NOTE]
> The `ollama` package now depends on `libollama-common`, which provides CPU dispatch libraries and the Vulkan backend. CPU inference works out of the box — no GPU package required.
> 
> To add GPU acceleration, install one of the GPU backend packages listed below.

To use a GPU, you'll also need one of the following packages, depending on your GPU make:

- `libollama-nvidia` (recommended by default)
- `libollama-amd`

## Vulkan Support

On Linux, GPU acceleration via Vulkan requires a Vulkan ICD to be installed on your system. Depending on your hardware, you may need one of:
- `mesa-vulkan-drivers` (AMD/Intel GPUs)
- `nvidia-vulkan-icd` (NVIDIA GPUs)
- `amdvlk` (AMD GPUs — alternative to Mesa)

Install the appropriate driver package for your hardware. Ollama will automatically fall back to CPU mode if no Vulkan ICD is detected (and no `ollama-deb` GPU packages are installed).

## Release candidates

To receive release candidate (RC) versions, enable the `ollama-rc` repository with extrepo (the same policies
apply as above):

```bash
sudo extrepo enable ollama-rc
sudo apt update
```

Or, for a manual setup, use the `rc` suite instead of `stable`:

<details>
<summary>Pre deb822 file format</summary>

```bash
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/ollama-repo.gpg] https://packages.lingfish.net/apt rc non-free" | sudo tee /etc/apt/sources.list.d/ollama-rc.list
```

</details>

<details>
<summary>New deb822 file format</summary>

```bash
cat <<EOF | sudo tee /etc/apt/sources.list.d/ollama-rc.sources
Types: deb
URIs: https://packages.lingfish.net/apt/
Suites: rc
Components: non-free
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/ollama-repo.gpg
EOF
```

</details>

## The Cloudflare worker

[//]: # (Due to the way APT repos work, and how hosting companies cost money, I came up with a novel way to "host" the repo.)

[//]: # ()

[//]: # (The repo is hosted on a Cloudflare R2 bucket — but only the repo skeleton files, not the &#40;massive&#41; deb files.)

[//]: # (> [!TIP])

[//]: # (> When APT requests a package file, the Cloudflare worker redirects the request to a GitHub Releases download URL. This keeps hosting costs minimal while still serving the actual package files from GitHub's infrastructure.)

The worker basically acts like a normal webserver.

This is the code for the Cloudflare worker:

```javascript
export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const key = decodeURIComponent(url.pathname.slice(1));

    switch (request.method) {
      case "GET":
        // if (key.includes("apt/pool/main/o/ollama/")) {
        //   // Extract the filename from the original URL
        //   const filename = key.split('/').pop()
           
        //   // Replace '~' with '-' in the version number
        //   const githubFormattedFilename = filename.replace('~', '-').replace('-rc', '.rc')
           
        //   // Construct the new URL
        //   const newUrl = `https://github.com/lingfish/ollama-deb/releases/download/v${githubFormattedFilename.replace(/^[^_]*_/, '').replace('_amd64.deb', '').replace('.rc', '-rc')}/` + githubFormattedFilename
        //   //return Response.redirect("https://github.com/lingfish/ollama-deb/releases/download/v0.11.5-rc2/ollama_0.11.5.rc2_amd64.deb", 302);
        //   console.log(newUrl);
        //   return Response.redirect(newUrl, 302);
        // }        
        const object = await env.MY_BUCKET.get(key);

        if (object === null) {
          return new Response("Object Not Found", { status: 404 });
        }

        const headers = new Headers();
        object.writeHttpMetadata(headers);
        headers.set("etag", object.httpEtag);

        return new Response(object.body, { headers });

      default:
        return new Response("Method Not Allowed", {
          status: 405,
          headers: { Allow: "GET" },
        });
    }
  },
};
```