#!/usr/bin/env bash
# Set up a fresh Fedora install: add the third-party repos, install the
# packages listed in packages/, link the dotfiles with install.sh, and set a
# few system settings. Safe to rerun: each step skips what is already done.
#   ./bootstrap.sh       do it all (asks for your sudo password once)
#   ./bootstrap.sh -n    dry run: print the commands instead of running them
set -euo pipefail

cd "$(dirname "$(readlink -f "$0")")"

dry_run=false
if [[ "${1:-}" == "-n" ]]; then
    dry_run=true
fi

# Run a command, or in a dry run print it.
run() {
    if $dry_run; then
        printf '+'
        printf ' %q' "$@"
        printf '\n'
    else
        "$@"
    fi
}

step() { printf '\n==> %s\n' "$*"; }

# The entries of packages/<file>, without comments and blank lines.
entries() { sed -e 's/#.*//' -e 's/[[:space:]]*$//' -e '/^$/d' "packages/$1"; }

if ! grep -qx 'ID=fedora' /etc/os-release; then
    echo "bootstrap.sh is for Fedora; this machine is not." >&2
    exit 1
fi
fedora=$(rpm -E %fedora)

$dry_run || sudo -v

step "Repositories"
enabled_repos=$(dnf repolist --enabled 2>/dev/null | awk 'NR > 1 {print $1}')
has_repo() { grep -qx "$1" <<<"$enabled_repos"; }

# dnf5's copr and config-manager commands.
rpm -q dnf5-plugins >/dev/null 2>&1 || run sudo dnf install -y dnf5-plugins

if ! has_repo rpmfusion-free || ! has_repo rpmfusion-nonfree; then
    run sudo dnf install -y \
        "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$fedora.noarch.rpm" \
        "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$fedora.noarch.rpm"
fi

if ! has_repo code; then
    run sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
    vscode_repo='[code]
name=Visual Studio Code
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
autorefresh=1
type=rpm-md
gpgcheck=1
gpgkey=https://packages.microsoft.com/keys/microsoft.asc'
    if $dry_run; then
        echo "+ write /etc/yum.repos.d/vscode.repo"
    else
        sudo tee /etc/yum.repos.d/vscode.repo >/dev/null <<<"$vscode_repo"
    fi
fi

has_repo docker-ce-stable ||
    run sudo dnf config-manager addrepo --from-repofile=https://download.docker.com/linux/fedora/docker-ce.repo
has_repo copr:copr.fedorainfracloud.org:atim:starship ||
    run sudo dnf copr enable -y atim/starship

# Fedora ships Google's Chrome repo, turned off.
rpm -q fedora-workstation-repositories >/dev/null 2>&1 ||
    run sudo dnf install -y fedora-workstation-repositories
has_repo google-chrome ||
    run sudo dnf config-manager setopt google-chrome.enabled=1

step "Fedora packages"
# RPM Fusion's builds conflict with Fedora's, so swap those first.
if rpm -q ffmpeg-free >/dev/null 2>&1; then
    run sudo dnf swap -y ffmpeg-free ffmpeg --allowerasing
fi
if rpm -q mesa-va-drivers >/dev/null 2>&1; then
    run sudo dnf swap -y mesa-va-drivers mesa-va-drivers-freeworld
fi
mapfile -t packages < <(entries dnf.txt)
run sudo dnf install -y "${packages[@]}"

step "Services, groups and login shell"
systemctl is-enabled --quiet docker 2>/dev/null || run sudo systemctl enable --now docker
# Lets you run docker without sudo, from your next login.
grep -qw docker <<<"$(id -nG "$USER")" || run sudo usermod -aG docker "$USER"
[[ "$(getent passwd "$USER" | cut -d: -f7)" == /usr/bin/zsh ]] ||
    run sudo usermod --shell /usr/bin/zsh "$USER"

step "Dotfiles"
run ./install.sh

step "uv tools"
mapfile -t tools < <(entries uv-tools.txt)
installed=$(uv tool list 2>/dev/null | awk '!/^-/ {print $1}' || true)
for tool in "${tools[@]}"; do
    if grep -qx "$tool" <<<"$installed"; then
        echo "already installed: $tool"
    else
        run uv tool install "$tool"
    fi
done

step "Git hooks for this repo"
run pre-commit install

step "Done"
cat <<'EOF'
Left to do by hand:
  - Log out and back in, for zsh and the docker group to take effect.
  - gh auth login
EOF
