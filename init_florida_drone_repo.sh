#!/usr/bin/env bash
set -euo pipefail
unset CDPATH

repo=FloridaAmphibiousDrone
if (( $# > 1 )) || [[ $# == 1 && $1 != --public && $1 != --private ]]; then
  echo "Usage: bash init_florida_drone_repo.sh [--private|--public]" >&2
  exit 2
fi

# Git hooks and other tools may point Git at a different worktree or index.
if [[ -n ${GIT_DIR:-} || -n ${GIT_WORK_TREE:-} || -n ${GIT_INDEX_FILE:-} ]]; then
  echo "Run outside a Git hook or custom Git worktree environment." >&2
  exit 1
fi
command -v git >/dev/null || { echo "Git is required." >&2; exit 1; }
if (( $# )); then
  command -v gh >/dev/null || { echo "Publishing requires the GitHub CLI." >&2; exit 1; }
  gh auth status --hostname github.com >/dev/null
fi

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# Never reuse a directory, even if it looks like an earlier run.
mkdir "$repo"
cd "./$repo"
git init -b main
cp "$script_dir/LICENSE" LICENSE
printf '# Florida Amphibious Drone Project\n' > README.md

# Generate .gitignore
cat > .gitignore <<'GI'
# Python
__pycache__/
*.py[cod]
venvs

# Node/TypeScript
node_modules/
dist/
npm-debug.log*

# Arduino build artifacts
*.ino.*
*.elf
*.hex

# Jetson/AI / ML artifacts
*.log
*.pth
runs/
wandb/

# Cloud/IaC secrets
*.tfstate
*.pem
secrets.json
config.env

# OS cruft
.DS_Store
Thumbs.db
GI

git add -- README.md LICENSE .gitignore
for dir in docs hardware firmware edge-compute cloud-server frontend simulations scripts test assets config; do
  mkdir "$dir"
  touch "$dir/.gitkeep"
  git add -- "$dir/.gitkeep"
done
git commit -m "Create initial project layout"

if (( $# )); then
  gh repo create "$repo" "$1" --source=. --remote=origin --push
else
  echo "Created $repo locally. No remote configured."
fi
