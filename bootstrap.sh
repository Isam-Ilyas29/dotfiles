#!/usr/bin/env bash
# bootstrap.sh: the WSL half of the setup. bootstrap.ps1 runs it for you; run it yourself any time
# (e.g. after adding a file to the repo). Safe to run again: anything already done is skipped.
#   1. Ubuntu packages   2. pinned tools (Kakoune, kak-lsp, Verible, slang-server, fzf, cmake-language-server, ctui)
#   3. links every file in .bashrc .config/ .local/ into ~, backing up whatever was there
#   4. git name and email (asked once, stored in ~/.gitconfig, never in this repo)
set -euo pipefail

KAKOUNE_VER=v2026.05.21
KAKLSP_VER=v22.0.0
VERIBLE_VER=v0.0-4318-g18044dc8
SLANG_VER=v0.3.1
FZF_VER=v0.76.0
CMAKELS_VER=0.1.11          # CMake autocomplete in Kakoune
CTUI_VER=v0.2.2             # calendar; built with .config/ctui/ctui.patch

DOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="$HOME/.local/bin"; OPT="$HOME/.local/opt"; SRC="$HOME/.local/src"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BIN" "$OPT" "$SRC"
export PATH="$BIN:$HOME/.local/verible/bin:$HOME/.fzf/bin:$PATH"
JOBS=$(nproc); [ "$JOBS" -gt 4 ] && JOBS=4      # each C++ compile job needs 1-2 GB of RAM
step() { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
ok()   { printf '    \033[32mok\033[0m %s\n' "$*"; }
has()  { [[ "$("$@" 2>/dev/null)" == *"$VER"* ]]; }   # has <version command>: is $VER already installed?

step "1/4 Ubuntu packages (asks for your password)"
sudo apt-get update -q
sudo apt-get install -y -q build-essential cmake python3 curl git tmux clangd verilator bear ripgrep gh pipx
if dpkg -s kakoune >/dev/null 2>&1; then sudo apt-get remove -y kakoune; fi   # Ubuntu's 2023 build

step "2/4 Pinned tools"
VER=${KAKOUNE_VER#v}
if has kak -version; then ok "Kakoune $VER"; else
    echo "    Kakoune $VER: building from source, a few minutes"
    rm -rf "$SRC/kakoune"
    git clone -q --depth 1 --branch "$KAKOUNE_VER" https://github.com/mawww/kakoune.git "$SRC/kakoune"
    make -C "$SRC/kakoune" -j "$JOBS"
    make -C "$SRC/kakoune" install PREFIX="$HOME/.local"
fi

VER=${KAKLSP_VER#v}
if has kak-lsp --version; then ok "kak-lsp $VER"; else
    tmp=$(mktemp -d)
    curl -fsSL "https://github.com/kakoune-lsp/kakoune-lsp/releases/download/$KAKLSP_VER/kakoune-lsp-$KAKLSP_VER-x86_64-unknown-linux-musl.tar.gz" |
        tar -xz -C "$tmp"
    install -m755 "$(find "$tmp" -type f -name kak-lsp | head -1)" "$BIN/kak-lsp"
    rm -rf "$tmp"; ok "kak-lsp $VER"
fi

VER=$VERIBLE_VER
if has verible-verilog-format --version; then ok "Verible $VER"; else
    rm -rf "$OPT/verible" && mkdir -p "$OPT/verible"
    curl -fsSL "https://github.com/chipsalliance/verible/releases/download/$VERIBLE_VER/verible-$VERIBLE_VER-linux-static-x86_64.tar.gz" |
        tar -xz -C "$OPT/verible"
    find "$OPT/verible" -type f -path '*/bin/verible-*' -exec ln -sf {} "$BIN/" \;
    ok "Verible $VER"
fi

VER=${SLANG_VER#v}
if has slang-server --version; then ok "slang-server $VER"; else
    echo "    slang-server $VER: building from source, 10-20 minutes"
    rm -rf "$SRC/slang-server"
    git clone -q --depth 1 --branch "$SLANG_VER" https://github.com/hudson-trading/slang-server.git "$SRC/slang-server"
    git -C "$SRC/slang-server" submodule update -q --init --depth 1
    cmake -S "$SRC/slang-server" -B "$SRC/slang-server/build" -DCMAKE_BUILD_TYPE=Release
    cmake --build "$SRC/slang-server/build" -j "$JOBS" --target slang_server
    install -m755 "$SRC/slang-server/build/bin/slang-server" "$BIN/slang-server"
fi

VER=${FZF_VER#v}
if has fzf --version; then ok "fzf $VER"; else
    rm -rf "$HOME/.fzf"
    git clone -q --depth 1 --branch "$FZF_VER" https://github.com/junegunn/fzf.git "$HOME/.fzf"
    "$HOME/.fzf/install" --key-bindings --completion --no-update-rc --no-zsh --no-fish   # .bashrc already sources ~/.fzf.bash
fi

if pipx list --short 2>/dev/null | grep -qx "cmake-language-server $CMAKELS_VER"; then ok "cmake-language-server $CMAKELS_VER"; else
    pipx install --force "cmake-language-server==$CMAKELS_VER" --pip-args="pygls==1.3.1"   # 0.1.11 breaks with pygls 2+
fi

VER=${CTUI_VER#v}; PATCH="$DOT/.config/ctui/ctui.patch"
if has ctui --version && cmp -s "$PATCH" "$OPT/ctui/ctui.patch"; then ok "ctui $VER, patched"; else
    echo "    ctui $VER: building from source with a temporary Rust, a few minutes"
    tmp=$(mktemp -d)
    curl -fsSL https://sh.rustup.rs |
        RUSTUP_HOME="$tmp/rustup" CARGO_HOME="$tmp/cargo" sh -s -- -y -q --no-modify-path --profile minimal
    git clone -q --depth 1 --branch "$CTUI_VER" https://github.com/andples/ctui.git "$tmp/ctui"
    git -C "$tmp/ctui" apply "$PATCH"
    RUSTUP_HOME="$tmp/rustup" CARGO_HOME="$tmp/cargo" "$tmp/cargo/bin/cargo" install -q --locked --path "$tmp/ctui" --root "$tmp/out"
    install -m755 "$tmp/out/bin/ctui" "$BIN/ctui"
    install -Dm644 "$PATCH" "$OPT/ctui/ctui.patch"      # a changed patch means a rebuild next time
    rm -rf "$tmp"; ok "ctui $VER, patched"
fi

step "3/4 Links (old files go to $BACKUP)"
link() {     # link <path relative to the repo and to ~>
    local src="$DOT/$1" dst="$HOME/$1"
    if [ "$(readlink "$dst" 2>/dev/null)" = "$src" ]; then ok "~/$1"; return; fi
    mkdir -p "$(dirname "$dst")"
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        mkdir -p "$BACKUP/$(dirname "$1")"; mv "$dst" "$BACKUP/$1"; echo "    backed up ~/$1"
    fi
    ln -s "$src" "$dst" && ok "~/$1 -> repo"
}
cd "$DOT"
find .bashrc .config .local -type f | sed 's|^\./||' | sort | while read -r f; do link "$f"; done
# tmux reads ~/.tmux.conf before ~/.config/tmux/tmux.conf, so an old one would win
if [ -e "$HOME/.tmux.conf" ]; then mkdir -p "$BACKUP"; mv "$HOME/.tmux.conf" "$BACKUP/"; echo "    backed up ~/.tmux.conf"; fi
# Kakoune skips its own language files once ~/.config/kak/autoload exists, so link them in
ln -sfn "$(dirname "$(dirname "$(command -v kak)")")/share/kak/autoload" "$HOME/.config/kak/autoload/standard-library"
ok "~/.config/kak/autoload/standard-library"
# ctui rewrites its own config.toml and can put list names in it, so that file stays out of the repo
[ -e "$HOME/.config/ctui/config.toml" ] || { ctui set theme ember; ctui set default_view month; }
tmux source-file "$HOME/.config/tmux/tmux.conf" 2>/dev/null && ok "reloaded running tmux" || true

step "4/4 git"
git -C "$DOT" config core.fileMode false 2>/dev/null || true   # Windows drives show every file as executable
for key in user.name user.email; do
    if [ -n "$(git config --file "$HOME/.gitconfig" "$key" 2>/dev/null)" ]; then ok "$key"; continue; fi
    read -rp "    git $key: " val
    git config --file "$HOME/.gitconfig" "$key" "$val"
done
command -v gh >/dev/null && ! gh auth status >/dev/null 2>&1 && echo "    to push to GitHub, run: gh auth login"

step "Done. Open a new terminal to load the new .bashrc."
