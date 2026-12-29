function ls() {
    local args="$@"
    if [[ "$args" == *"-l"* ]]; then
        eza --long --icons=always "$@"
    elif [[ "$args" == *"-g"* ]]; then
        eza --color=always --long --git -a --git-ignore --no-filesize --icons=always --no-time --no-user --no-permissions "$@"
    else
        eza --color=always -x --git --no-filesize --icons=always --no-time --no-user --no-permissions "$@"
    fi
}

function tree() {
    eza -T
}

# ── bkdown ──────────────────────────────────────────
# Backup Downloads contents into Downloads/bk.
# If bk already exists, items move directly into it.
# Otherwise uses /tmp as staging before rename.
bkdown() {
  local downloads="$HOME/Downloads"
  local target="$downloads/bk"

  if [ -d "$target" ]; then
    setopt localoptions extendedglob
    mv "$downloads"/^bk(D) "$target"/ 2>/dev/null
  else
    local tmpdir="/tmp/bkdown.$$"
    mkdir -p "$tmpdir"
    mv "$downloads"/*(D) "$tmpdir"/ 2>/dev/null
    mv "$tmpdir" "$target"
  fi
}

# zinit vim mode will auto execute this function automatically when needed
function zvm_after_select_vi_mode() {
    # NOTE: ${foo:u} expansion converts string to uppercase
    # source: https://zsh.sourceforge.io/Doc/Release/Expansion.html
    export ZVM_STARSHIP=${ZVM_MODE:u} #
    # case $ZVM_MODE in
    #   n)  export ZVM="N" ;;
    #   i)  export ZVM="I" ;;
    #   v)  export ZVM="V" ;;
    #   vl) export ZVM="VL" ;;
    #   c)  export ZVM="C" ;;
    #   r)  export ZVM="R" ;;
    #   *)  export ZVM=" " ;;
    # esac
}

function ov() {
    local QS_PKGBUILD_DIR="$HOME/dotfiles/.installation/arch-packages/illogical-impulse/ii-quickshell-git"

    case "$1" in
        --rebuild-qs|-rqs)
            echo "==> Rebuilding illogical-impulse-quickshell-git..."
            (cd "$QS_PKGBUILD_DIR" && makepkg -si)
            ;;
        *)
            echo "ov: unknown option '$1'"
            echo "Usage: ov [--rebuild-qs|-rqs]"
            return 1
            ;;
    esac
}

# ── Syu ─────────────────────────────────────────────
# Update everything: system pkgs + tools installed outside pacman.
# Each step runs even if an earlier one fails; failures are listed at the end.
Syu() {
  local failed=()
  _syu() { local name=$1; shift; echo "\n==> $name"; "$@" || failed+=("$name"); }

  _syu "yay (pacman + AUR)" yay -Syu
  _syu "rustup" rustup update
  # crates.io installs only; path installs (c4izer) are handled below
  _syu "cargo installs" cargo install $(cargo install --list | awk '/^[^ ].*:$/ && !/\(/ {print $1}')
  _syu "c4izer pull" git -C ~/Projects/c4izer pull --ff-only
  _syu "c4izer install" cargo install --path ~/Projects/c4izer/crates/editor
  _syu "uv tools" uv tool upgrade --all
  _syu "npm globals" npm update -g

  unfunction _syu
  (( ${#failed} )) && echo "\n==> FAILED: ${failed[*]}" || echo "\n==> All updated"
}
