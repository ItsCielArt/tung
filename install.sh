#!/usr/bin/env bash
# tung installer
#   - detects your package manager (pacman, apt, dnf, zypper, apk, xbps)
#   - installs missing dependencies (python3, ffmpeg, an audio player, kitty)
#   - installs `tung` into ~/.local/bin and its files into ~/.local/share/tung
#   - fixes your PATH if ~/.local/bin is missing from it
# Usage: bash install.sh [--uninstall] [--reset-text] [--no-deps]
set -uo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
data="${XDG_DATA_HOME:-$HOME/.local/share}/tung"
bin="$HOME/.local/bin"
marker="# added by tung installer"

say()  { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m  %s\n' "$*" >&2; }
have() { command -v "$1" >/dev/null 2>&1; }

reset_text=0; no_deps=0
for a in "$@"; do
  case "$a" in
    --reset-text) reset_text=1 ;;
    --no-deps)    no_deps=1 ;;
    --uninstall)
      rm -rf "$data" "$bin/tung" "$HOME/.config/fish/conf.d/tung-path.fish"
      for rc in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.profile"; do
        [ -f "$rc" ] && sed -i "/$marker/,+1d" "$rc"
      done
      say "tung removed."; exit 0 ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
  esac
done

# ---------------------------------------------------------------- package manager
SUDO=""
[ "$(id -u)" -ne 0 ] && have sudo && SUDO="sudo"

pm=""
for c in pacman apt-get dnf zypper apk xbps-install; do have "$c" && { pm="$c"; break; }; done

# logical name -> package name for the detected manager
pkg_name() {
  case "$pm:$1" in
    pacman:python)  echo python ;;
    *:python)       echo python3 ;;
    dnf:ffmpeg)     echo ffmpeg-free ;;
    *:ffmpeg)       echo ffmpeg ;;
    *:player)       echo mpv ;;
    *:kitty)        echo kitty ;;
  esac
}

pkg_install() {   # pkg_install <logical-name>
  local p; p="$(pkg_name "$1")"
  say "Installing $p with $pm..."
  case "$pm" in
    pacman)       $SUDO pacman -S --needed --noconfirm "$p" ;;
    apt-get)      $SUDO apt-get install -y "$p" ;;
    dnf)          $SUDO dnf install -y "$p" ;;
    zypper)       $SUDO zypper --non-interactive install "$p" ;;
    apk)          $SUDO apk add "$p" ;;
    xbps-install) $SUDO xbps-install -Sy "$p" ;;
  esac || warn "Could not install $p. Install it manually."
}

has_player() { have mpv || have ffplay || have mpg123 || have cvlc; }

install_deps() {
  if [ -z "$pm" ]; then
    warn "No supported package manager found. Make sure these are installed: python3, ffmpeg, mpv, kitty."
    return
  fi
  if [ -z "$SUDO" ] && [ "$(id -u)" -ne 0 ]; then
    warn "sudo not found; cannot install packages. Install manually: python3 ffmpeg mpv kitty"
    return
  fi
  [ "$pm" = apt-get ] && $SUDO apt-get update -qq
  have python3 || pkg_install python
  have ffmpeg  || pkg_install ffmpeg
  has_player   || pkg_install player
  have kitty   || pkg_install kitty
}

# ---------------------------------------------------------------- PATH fix
fix_path() {
  case ":$PATH:" in *":$bin:"*) in_path=1 ;; *) in_path=0 ;; esac
  export PATH="$bin:$PATH"                       # works for the rest of this script

  line='export PATH="$HOME/.local/bin:$PATH"'
  sh_name="$(basename "${SHELL:-bash}")"
  append() {   # append <rcfile>
    mkdir -p "$(dirname "$1")"; touch "$1"
    if ! grep -qF '.local/bin' "$1"; then
      printf '\n%s\n%s\n' "$marker" "$line" >> "$1"
      say "Added ~/.local/bin to PATH in $1"
      changed=1
    fi
  }
  changed=0
  case "$sh_name" in
    fish)
      f="$HOME/.config/fish/conf.d/tung-path.fish"
      mkdir -p "$(dirname "$f")"
      if [ ! -f "$f" ] && ! fish -c 'contains -- $HOME/.local/bin $PATH' >/dev/null 2>&1; then
        printf '%s\nfish_add_path -g $HOME/.local/bin\n' "$marker" > "$f"
        say "Added ~/.local/bin to PATH for fish ($f)"; changed=1
      fi ;;
    zsh)  append "${ZDOTDIR:-$HOME}/.zshrc" ;;
    *)    append "$HOME/.bashrc"
          [ -f "$HOME/.bash_profile" ] && ! grep -q 'bashrc' "$HOME/.bash_profile" && append "$HOME/.profile" ;;
  esac
  if [ "$in_path" -eq 0 ]; then
    NEED_RELOAD=1
  fi
}

# ---------------------------------------------------------------- main
NEED_RELOAD=0
[ "$no_deps" -eq 0 ] && install_deps

mkdir -p "$data" "$bin"
for f in tung.mp3 tung.png tung.jpg; do cp -f "$here/assets/$f" "$data/$f"; done
# keep the user's edited text on re-install unless --reset-text is given
if [ "$reset_text" -eq 1 ] || [ ! -f "$data/tung.txt" ]; then
  cp -f "$here/assets/tung.txt" "$data/tung.txt"
fi
install -m 755 "$here/tung" "$bin/tung"
say "Installed $bin/tung"

fix_path

if have ffmpeg; then
  say "Analyzing audio loudness..."
  "$bin/tung" --rebuild || warn "Could not analyze the audio."
else
  warn "ffmpeg missing: the image will not pulse with the music."
fi
has_player || warn "No audio player found: install mpv."
have kitty || warn "Kitty not installed: tung will run in audio + text + image-viewer mode."

echo
say "Done. Run:  tung"
say "Edit the text with:  tung --edit   (file: $data/tung.txt)"
if [ "$NEED_RELOAD" -eq 1 ]; then
  say "PATH was updated: open a new terminal (or run: exec \$SHELL) before using 'tung'."
fi
