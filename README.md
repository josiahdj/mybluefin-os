# mybluefin-os &nbsp; [![bluebuild build badge](https://github.com/josiahdj/mybluefin-os/actions/workflows/build.yml/badge.svg)](https://github.com/josiahdj/mybluefin-os/actions/workflows/build.yml)

A personal [Bluefin](https://projectbluefin.io) DX image (NVIDIA open modules), built with [BlueBuild](https://blue-build.org). It adds Chrome, 1Password, Ghostty, OpenLogi and Howdy face unlock.

## Documentation

- [Howdy face unlock](docs/howdy/README.md): how it's wired, switching IR cameras, troubleshooting
- [VFIO GPU passthrough](docs/vfio-passthrough/README.md)

## Installation

> [!WARNING]  
> [This is an experimental feature](https://www.fedoraproject.org/wiki/Changes/OstreeNativeContainerStable), try at your own discretion.

To rebase an existing atomic Fedora installation to the latest build:

- First rebase to the unsigned image, to get the proper signing keys and policies installed:
  ```
  rpm-ostree rebase ostree-unverified-registry:ghcr.io/josiahdj/mybluefin-os:latest
  ```
- Reboot to complete the rebase:
  ```
  systemctl reboot
  ```
- Then rebase to the signed image, like so:
  ```
  rpm-ostree rebase ostree-image-signed:docker://ghcr.io/josiahdj/mybluefin-os:latest
  ```
- Reboot again to complete the installation
  ```
  systemctl reboot
  ```

To build and test locally:
  ```
  bluebuild switch ./recipes/recipe.yml
  ```

The `latest` tag will automatically point to the latest build. `recipe.yml` tracks the base image's own `latest` tag, so this image moves to a new Fedora major version whenever Bluefin's `latest` does. To control when that happens, set `image-version` to a Fedora version number instead.

## ISO

If build on Fedora Atomic, you can generate an offline ISO with the instructions available [here](https://blue-build.org/learn/universal-blue/#fresh-install-from-an-iso). These ISOs cannot unfortunately be distributed on GitHub for free due to large sizes, so for public projects something else has to be used for hosting.

## Verification

These images are signed with [Sigstore](https://www.sigstore.dev/)'s [cosign](https://github.com/sigstore/cosign). You can verify the signature by downloading the `cosign.pub` file from this repo and running the following command:

```bash
cosign verify --key cosign.pub ghcr.io/josiahdj/mybluefin-os
```
