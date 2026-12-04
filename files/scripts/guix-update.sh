#!/usr/bin/env bash
# Wrapper for Guix pull + home/system reconfigure.
#
# Usage:
#   guix-update.sh -p       # guix pull only
#   guix-update.sh -h       # reconfigure home (guix home reconfigure)
#   guix-update.sh -s       # reconfigure system (sudo guix system reconfigure)
#   guix-update.sh -psh     # pull, then reconfigure system and home
#   guix-update.sh --help   # show this help
# Options can be grouped or passed separately and run in the order given.
set -euo pipefail

SCRIPT_PATH="$(realpath -- "${BASH_SOURCE[0]}")"
DOTFILES_DIR="$(cd -- "$(dirname -- "$SCRIPT_PATH")/../.." && pwd -P)"
if [[ ! -f "$DOTFILES_DIR/modules/basrandir/home/home.scm" ]]; then
    DOTFILES_DIR="$HOME/dotfiles"
fi
cd -- "$DOTFILES_DIR"

SYSTEM_CONFIG="$DOTFILES_DIR/modules/basrandir/systems/$(hostname).scm"
HOME_CONFIG="$DOTFILES_DIR/modules/basrandir/home/home.scm"

pull() {
    echo "Pulling Guix channels..."
    guix pull
}

reconfigure_home() {
    echo "Reconfiguring home..."
    guix home -L "$DOTFILES_DIR/modules" reconfigure "$HOME_CONFIG"
}

reconfigure_system() {
    echo "Reconfiguring system..."
    sudo guix system -L "$DOTFILES_DIR/modules" reconfigure "$SYSTEM_CONFIG"
}

if [[ $# -eq 0 || $1 == --help || $1 == -h ]]; then
    grep '^# ' "$0" | sed 's/^# //'
    exit 0
fi

actions=()
while getopts ':psh' option; do
    case "$option" in
        p) actions+=(pull) ;;
        s) actions+=(reconfigure_system) ;;
        h) actions+=(reconfigure_home) ;;
        \?) printf 'Unknown option: -%s\n' "$OPTARG" >&2; exit 1 ;;
    esac
done
shift "$((OPTIND - 1))"
if (( $# > 0 || ${#actions[@]} == 0 )); then
    printf 'Usage: guix-update.sh [-psh]\n' >&2
    exit 1
fi

for action in "${actions[@]}"; do
    "$action"
done
