#!/usr/bin/env bash
set -euo pipefail

script=$(cd "$(dirname "$0")/.." && pwd)/init_florida_drone_repo.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ALLOW_PROTOCOL=file
export GIT_AUTHOR_NAME=Test GIT_AUTHOR_EMAIL=test@example.invalid
export GIT_COMMITTER_NAME=Test GIT_COMMITTER_EMAIL=test@example.invalid
mkdir bin
export PATH="$PWD/bin:$PATH" GH_LOG="$PWD/gh.log"
cat > bin/gh <<'STUB'
#!/usr/bin/env bash
echo "$*" >> "$GH_LOG"
if [[ $1 == repo ]]; then exit "${PUBLISH_STATUS:-0}"; fi
STUB
chmod +x bin/gh

repo=FloridaAmphibiousDrone
if bash "$script" --publik; then exit 1; fi
if GIT_INDEX_FILE="$tmp/other-index" bash "$script"; then exit 1; fi
[[ ! -e $repo ]]
bash "$script"
[[ ! -e $GH_LOG ]]
[[ $(git -C "$repo" branch --show-current) == main ]]
[[ -z $(git -C "$repo" remote) ]]
[[ $(git -C "$repo" ls-files | grep -c '/[.]gitkeep$') == 11 ]]
[[ $(git -C "$repo" ls-files | wc -l) -eq 14 ]]
cmp "$repo/LICENSE" "$(dirname "$script")/LICENSE"

echo 'keep me' > "$repo/README.md"
touch "$repo/unrelated.txt"
if bash "$script"; then exit 1; fi
[[ $(cat "$repo/README.md") == 'keep me' ]]
[[ -z $(git -C "$repo" ls-files unrelated.txt) && ! -e $GH_LOG ]]

for visibility in --private --public; do
  mkdir "case$visibility"
  (cd "case$visibility" && bash "$script" "$visibility")
  grep -Fxq "repo create $repo $visibility --source=. --remote=origin --push" "$GH_LOG"
done
mkdir rejected
if (cd rejected && PUBLISH_STATUS=1 bash "$script" --private); then exit 1; fi
git -C "rejected/$repo" rev-parse --verify HEAD >/dev/null
