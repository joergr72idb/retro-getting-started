#!/bin/sh
# get-workbench.sh - VS Code with the Retro Workbench, ready to start.
#
#   sh get-workbench.sh [FOLDER]        everything into FOLDER (default: ~/retro, next to the kits)
#   VSIX=/path/to/file.vsix sh get-workbench.sh    a .vsix you have, instead of the GitHub release
#   NO_START=1 sh get-workbench.sh      install only, don't start VS Code
#   NO_SANDBOX=1 sh get-workbench.sh    Linux: start VS Code without Chromium's sandbox (see below)
#
# Linux and macOS: Microsoft's portable VS Code goes into FOLDER/vscode, with its own settings
# and extensions: no sudo, a VS Code you already have is not touched, and deleting the folder
# removes it. Run the script again to update VS Code and the workbench.
# Windows: VS Code belongs on the Windows side; run this script in WSL2, it says what to do.
#
# The workbench comes from the newest release of joergr72idb/retro-workbench (checked against the
# release's SHA256SUMS). While that repository is private, the GitHub CLI `gh` fetches it for
# people with access (`gh auth login` first).
set -e
# not as root (or with sudo): everything made here would belong to root, and every later run as
# your own user fails with "Permission denied". RETRO_ALLOW_ROOT=1: a container with only root.
if [ "$(id -u)" = 0 ] && [ "${RETRO_ALLOW_ROOT:-}" != 1 ]; then
    echo "Please run this as your normal user, not as root or with sudo: files made as root block" >&2
    echo "every later run. Only the sudo lines this script prints (packages) need sudo." >&2
    echo "(A container that only has root: RETRO_ALLOW_ROOT=1.)" >&2
    exit 1
fi

DIR="${1:-$HOME/retro}"
REPO=joergr72idb/retro-workbench
PROJECT="$DIR/my-first-project"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

say() { printf '%s\n' "$*"; }
die() { say "$*" >&2; exit 1; }

case "$DIR" in /mnt/*) die "$DIR is on a Windows drive: use a folder in the Linux home, e.g. ~/retro" ;; esac
case "$DIR" in *' '*) die "please use a folder without spaces in its path" ;; esac
command -v curl >/dev/null || die "curl is missing"
mkdir -p "$DIR"
DIR=$(cd "$DIR" && pwd)
PROJECT="$DIR/my-first-project"

sha256() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }

# --- 1. VS Code -------------------------------------------------------------------------------
OS=$(uname -s)
WSL=
[ "$OS" = Linux ] && grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null && WSL=1
SANDBOX_FLAG=

if [ -n "$WSL" ]; then
    command -v code >/dev/null || die "VS Code belongs on the Windows side. In PowerShell:
  winget install -e --id Microsoft.VisualStudioCode
then in VS Code the extension 'WSL' (by Microsoft). Open a new WSL terminal and run this script again."
    CODE=code
    say "VS Code: the Windows one, through WSL"
else
    case "$OS/$(uname -m)" in
        Linux/x86_64)  PLATFORM=linux-x64 ;;
        Linux/aarch64) PLATFORM=linux-arm64 ;;
        Darwin/*)      PLATFORM=darwin-universal ;;
        *) die "no VS Code download for $OS $(uname -m)" ;;
    esac
    VSC="$DIR/vscode"
    if [ "$OS" = Darwin ]; then
        APP="$VSC/Visual Studio Code.app"
        CODE="$APP/Contents/Resources/app/bin/code"
        DATA="$VSC/code-portable-data"           # portable mode on macOS: next to the app
    else
        APP="$VSC/VSCode"
        CODE="$APP/bin/code"
        DATA="$APP/data"                          # portable mode on Linux: inside the folder
    fi
    # Microsoft's update service: the newest stable version, its download and its sha256
    INFO=$(curl -fsS "https://update.code.visualstudio.com/api/update/$PLATFORM/stable/latest") \
        || die "could not reach Microsoft's update service"
    URL=$(say "$INFO" | sed -n 's/.*"url":"\([^"]*\)".*/\1/p')
    SUM=$(say "$INFO" | sed -n 's/.*"sha256hash":"\([^"]*\)".*/\1/p')
    VER=$(say "$INFO" | sed -n 's/.*"productVersion":"\([^"]*\)".*/\1/p')
    [ -n "$URL" ] && [ -n "$SUM" ] || die "unexpected answer from Microsoft's update service"
    if [ -x "$CODE" ] && [ "$(cat "$VSC/VERSION" 2>/dev/null)" = "$VER" ]; then
        say "VS Code $VER: already there"
    else
        say "VS Code $VER: downloading ..."
        curl -fL# -o "$TMP/vscode.pkg" "$URL"
        [ "$(sha256 "$TMP/vscode.pkg")" = "$SUM" ] || die "the download's checksum is wrong - try again"
        mkdir -p "$VSC" "$TMP/new"
        if [ "$OS" = Darwin ]; then
            (cd "$TMP/new" && unzip -q ../vscode.pkg)
            rm -rf "$APP"
            mv "$TMP/new/Visual Studio Code.app" "$APP"
        else
            tar xzf "$TMP/vscode.pkg" -C "$TMP/new"
            [ ! -d "$DATA" ] || mv "$DATA" "$TMP/data"    # settings and extensions stay
            rm -rf "$APP"
            mv "$TMP/new"/VSCode-* "$APP"
            [ ! -d "$TMP/data" ] || mv "$TMP/data" "$DATA"
        fi
        say "$VER" > "$VSC/VERSION"
    fi
    mkdir -p "$DATA/user-data/User"
    # a fresh copy: no telemetry to Microsoft (change it in the settings any time)
    [ -f "$DATA/user-data/User/settings.json" ] ||
        printf '{\n  "telemetry.telemetryLevel": "off"\n}\n' > "$DATA/user-data/User/settings.json"
    "$CODE" --version >/dev/null 2>&1 || die "VS Code does not start ($CODE --version).
On a minimal Linux some libraries may be missing, e.g.:
  sudo apt install libnss3 libgtk-3-0 libgbm1 libasound2t64 libxkbfile1 libsecret-1-0"

    # Ubuntu 24.04 and newer: Chromium's sandbox needs user namespaces, which AppArmor allows only
    # to programs it knows. Ubuntu's own profile covers /usr/share/code, not this copy: a profile
    # for this path does the same (one time, with sudo). NO_SANDBOX=1 starts without the sandbox.
    if [ "$OS" = Linux ] && [ "$(cat /proc/sys/kernel/apparmor_restrict_unprivileged_userns 2>/dev/null)" = 1 ]; then
        PROFILE="$VSC/retro-vscode.apparmor"
        cat > "$PROFILE" <<EOF
# AppArmor profile for the Retro Workbench's VS Code (get-workbench.sh): the same as Ubuntu's
# profile for /usr/share/code - Chromium's sandbox may create user namespaces.
abi <abi/4.0>,
include <tunables/global>

profile retro-vscode $APP/code flags=(unconfined) {
  userns,
  include if exists <local/retro-vscode>
}
EOF
        if [ -n "${NO_SANDBOX:-}" ]; then
            SANDBOX_FLAG=--no-sandbox
            say "VS Code: starts without Chromium's sandbox (NO_SANDBOX=1)"
        elif ! cmp -s "$PROFILE" /etc/apparmor.d/retro-vscode; then
            die "
One more step, once: this Ubuntu lets only known programs use Chromium's sandbox.
Run these two lines in your own terminal, then this script again:

  sudo cp $PROFILE /etc/apparmor.d/retro-vscode
  sudo apparmor_parser -r /etc/apparmor.d/retro-vscode

(Or NO_SANDBOX=1 sh get-workbench.sh: no sudo, but VS Code runs without its sandbox.)"
        fi
    fi
fi

# --- 2. The workbench ---------------------------------------------------------------------------
if [ -n "${VSIX:-}" ]; then
    [ -f "$VSIX" ] || die "no such file: $VSIX"
    say "Workbench: $VSIX (sha256 $(sha256 "$VSIX"))"
else
    # public: the newest release's files under a fixed URL; private (only for people with access):
    # through the GitHub CLI
    REL="${RELEASE_URL:-https://github.com/$REPO/releases/latest/download}"   # RELEASE_URL: for tests
    if curl -fsSL -o "$TMP/SHA256SUMS" "$REL/SHA256SUMS" 2>/dev/null; then
        name=$(grep '\.vsix$' "$TMP/SHA256SUMS" | head -1 | awk '{print $2}')
        [ -n "$name" ] || die "no .vsix listed in the release's SHA256SUMS"
        curl -fsSL -o "$TMP/$name" "$REL/$name" || die "could not download $REL/$name"
    else
        command -v gh >/dev/null || die "could not download the workbench from $REL
(not public yet?) - with access to the repository: install the GitHub CLI gh (Debian/Ubuntu:
sudo apt install gh, macOS: brew install gh), gh auth login, then this script again"
        gh auth status >/dev/null 2>&1 || die "gh is not logged in: gh auth login"
        gh release download --repo "$REPO" --pattern '*.vsix' --pattern SHA256SUMS --dir "$TMP" \
            || die "could not download the workbench release from $REPO (access to the repository?)"
    fi
    VSIX=$(ls "$TMP"/*.vsix | head -1)
    want=$(grep " $(basename "$VSIX")\$" "$TMP/SHA256SUMS" | cut -d' ' -f1)
    [ -n "$want" ] && [ "$(sha256 "$VSIX")" = "$want" ] || die "the workbench's checksum does not match SHA256SUMS"
    say "Workbench: $(basename "$VSIX") from the newest release of $REPO, checksum OK"
fi
"$CODE" --install-extension "$VSIX" --force > "$TMP/install.log" 2>&1 ||
    die "VS Code could not install $VSIX:
$(cat "$TMP/install.log")"

# --- 3. A project folder and a start script -------------------------------------------------------
mkdir -p "$PROJECT"                 # the kits are found next to it, in $DIR
if [ -z "$WSL" ]; then
    cat > "$DIR/start-workbench.sh" <<EOF
#!/bin/sh
# Starts the Retro Workbench's VS Code (written by get-workbench.sh). A folder as argument opens it.
[ \$# -gt 0 ] || set -- "$PROJECT"
exec "$CODE" $SANDBOX_FLAG "\$@"
EOF
    chmod +x "$DIR/start-workbench.sh"
    START="$DIR/start-workbench.sh"
else
    START="code $PROJECT"
fi

kits=$(ls -d "$DIR"/development-kit-* 2>/dev/null | wc -l | tr -d ' ')
say ""
say "Ready. Start it any time with: $START"
[ "$kits" -gt 0 ] && say "Kits in $DIR: $kits" ||
    say "No kits yet: the workbench's Get Started page offers Get kits (or: sh get-kits.sh)."
[ -n "${NO_START:-}" ] && exit 0
if [ -n "$WSL" ]; then code "$PROJECT"; else "$DIR/start-workbench.sh" >/dev/null 2>&1 & fi
