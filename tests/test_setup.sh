#!/usr/bin/env bash
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp "$(dirname "$0")/../setup.sh" "$tmp/"
mkdir "$tmp/bin"
cd "$tmp"
export PATH="$tmp/bin:$PATH"
cat > bin/dotnet <<'STUB'
#!/usr/bin/env bash
echo "$*" >> "$LOG"
if [[ $1 == new && $2 != sln ]]; then
  [[ $5 == --output && -d $6 ]] || exit 1
  touch "$6/$4.csproj"
elif [[ $1 == sln && $2 == add ]]; then
  [[ -f $3 ]] || exit 1
fi
if [[ "$*" == "new wpf -n DroneUI --output src/DroneUI" ]]; then exit "${WPF_STATUS:-0}"; fi
STUB
chmod +x bin/dotnet
export LOG="$tmp/commands"

if bash setup.sh unexpected >output 2>&1; then exit 1; fi
[[ ! -e $LOG && ! -e src ]]

if WPF_STATUS=1 bash setup.sh >output 2>&1; then exit 1; fi
[[ $(tail -n 1 "$LOG") == "new wpf -n DroneUI --output src/DroneUI" ]]
if grep -q "created successfully" output; then exit 1; fi

bash setup.sh >output
grep -q "created successfully" output
grep -Fxq "sln add tests/Integration.Tests/Integration.Tests.csproj" "$LOG"
grep -Fxq "add reference ../../src/DroneAPI/DroneAPI.csproj" "$LOG"
