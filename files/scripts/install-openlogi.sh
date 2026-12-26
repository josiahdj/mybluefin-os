#!/usr/bin/env bash
set -oue pipefail

# OpenLogi (https://openlogi.org) -- local-first Logitech device manager,
# replaces Solaar/Logi Options+. Only distributed as GitHub release
# artifacts, no dnf repo or COPR, so this fetches the .rpm directly and
# checks it against upstream's published SHA256SUMS for that release.
# Pinned to a specific version (rather than /latest) so image builds stay
# reproducible. Renovate bumps the version and checksum together.
# renovate: release=AprilNEA/OpenLogi
OPENLOGI_VERSION="v0.9.0"
OPENLOGI_SHA256="4e895c4626a870163d9202a60289a8028ef8f500f2c203c6e6c5367141e4d2f5"
OPENLOGI_RPM="openlogi-${OPENLOGI_VERSION}-linux-amd64.rpm"
OPENLOGI_URL="https://github.com/AprilNEA/OpenLogi/releases/download/${OPENLOGI_VERSION}/${OPENLOGI_RPM}"

echo "Installing OpenLogi ${OPENLOGI_VERSION}..."

workdir="$(mktemp -d)"
trap 'rm -rf "${workdir}"' EXIT

curl --fail --silent --show-error --location \
  "${OPENLOGI_URL}" \
  -o "${workdir}/${OPENLOGI_RPM}"

echo "${OPENLOGI_SHA256}  ${workdir}/${OPENLOGI_RPM}" | sha256sum --check --status

# --noscripts: the rpm's %post runs `udevadm control --reload-rules` under
# `set -e`, which fails in a build container (no udev daemon to talk to) and
# aborts the whole rpm-ostree transaction ("Failed to send reload request").
# That scriptlet only reloads udev and refreshes icon caches, none of which
# applies at image build time; the udev rule is loaded at boot anyway.
#
# --nosignature: upstream doesn't GPG-sign its rpms, and Fedora 45's RPM 6.1
# defaults to %_pkgverify_level "all", which refuses unsigned packages ("does
# not verify: no signature"). Integrity is already enforced by the pinned
# SHA256 check above, and rpm still verifies the package's internal digests.
rpm --install --noscripts --nosignature "${workdir}/${OPENLOGI_RPM}"

# The rpm ships /etc/udev/rules.d/70-openlogi.rules (hidraw/uinput/input-event
# access for the active seat user) and /usr/lib/systemd/user/openlogi-agent.service.
# Enabling the agent is a per-user opt-in step in OpenLogi's own docs, so this
# doesn't override that.
echo "OpenLogi installed successfully."
echo "NOTE: OpenLogi and Solaar can't run at the same time; both fight over HID++ access."
echo "NOTE: after rebasing, enable the background agent for your user session with:"
echo "  systemctl --user enable --now openlogi-agent.service"
