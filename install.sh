#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${HOME}/.config/Snapmaker_Orca/user/default"
MODE="copy"

usage() {
    cat <<EOF
Usage: $(basename "$0") [--copy | --symlink] [--config-dir DIR]

Install Snapmaker U1 profiles from this repository into Snapmaker Orca.

Options:
  --copy            Copy profile files into Snapmaker Orca (default)
  --symlink         Symlink profile files so 'git pull' updates them automatically
  --config-dir DIR  Target user preset directory
                    (default: ~/.config/Snapmaker_Orca/user/default)
  -h, --help        Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --copy) MODE="copy"; shift ;;
        --symlink) MODE="symlink"; shift ;;
        --config-dir) CONFIG_DIR="$2"; shift 2 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
    esac
done

installed=0
for category in process filament machine; do
    src_dir="${REPO_DIR}/${category}"
    dst_dir="${CONFIG_DIR}/${category}"
    [[ -d "${src_dir}" ]] || continue
    mkdir -p "${dst_dir}"

    shopt -s nullglob
    for f in "${src_dir}"/*.json "${src_dir}"/*.info; do
        base="$(basename "$f")"
        target="${dst_dir}/${base}"
        if [[ "${MODE}" == "symlink" ]]; then
            ln -sfn "$f" "${target}"
            echo "Linked: ${category}/${base}"
        else
            cp -f "$f" "${target}"
            echo "Copied: ${category}/${base}"
        fi
        installed=$((installed + 1))
    done
    shopt -u nullglob
done

echo "Done (${installed} files installed to ${CONFIG_DIR})."
echo "Restart Snapmaker Orca to reload the profiles."
