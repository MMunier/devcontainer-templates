#!/usr/bin/env bash
# Scaffolds the claude-code-base .devcontainer/ into a target folder.
# Refuses to run if <target-dir>/.devcontainer already exists.
#
# Mirrors templates/claude-code-base/devcontainer-template.json's options and
# uses the same ${templateOption:...} placeholders, so the template stays
# publishable via `devcontainer templates apply` unmodified if it's ever
# pushed to an OCI registry -- this script is just a local stand-in for that.
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
template_dir="$script_dir/../templates/claude-code-base/.devcontainer"

name=""
image="mcr.microsoft.com/devcontainers/base:trixie"

usage() {
  cat >&2 <<EOF
Usage: $(basename "$0") <target-dir> [options]

  --name NAME    devcontainer.json "name" (default: target folder's basename)
  --image IMAGE  base image (default: $image)
                 e.g. mcr.microsoft.com/devcontainers/go:1-trixie
                      mcr.microsoft.com/devcontainers/python:1-trixie
                      mcr.microsoft.com/devcontainers/typescript-node:1
                      mcr.microsoft.com/devcontainers/rust:1-trixie

Refuses to run if <target-dir>/.devcontainer already exists.
EOF
  exit 1
}

[ $# -ge 1 ] || usage
target="$1"; shift

while [ $# -gt 0 ]; do
  case "$1" in
    --name) name="$2"; shift 2 ;;
    --image) image="$2"; shift 2 ;;
    *) usage ;;
  esac
done

mkdir -p "$target"
[ -n "$name" ] || name="$(basename "$(cd "$target" && pwd)")"

if [ -e "$target/.devcontainer" ]; then
  echo "Error: $target/.devcontainer already exists. Refusing to overwrite." >&2
  exit 1
fi

mkdir "$target/.devcontainer"
cp "$template_dir/devcontainer.env.example" "$target/.devcontainer/devcontainer.env.example"

sed \
  -e "s|\${templateOption:projectName}|$name|" \
  -e "s|\${templateOption:baseImage}|$image|" \
  "$template_dir/devcontainer.json" > "$target/.devcontainer/devcontainer.json"

echo "Scaffolded .devcontainer/ in $target"
echo "  name:  $name"
echo "  image: $image"
echo "Next: cp .devcontainer/devcontainer.env.example .devcontainer/devcontainer.env, and add that file to .gitignore."
