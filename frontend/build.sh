#!/usr/bin/env bash
# Builds T3 Code's own interface with the patches in frontend/patches applied.
#
#   bash frontend/build.sh            build for the installed T3 Code version
#   T3CODE_VERSION=0.1.18 bash ...    build for another version
#
# The build only replaces the last one after every patch, check and test passes.
# T3 Code reloads by itself when it does.
set -euo pipefail

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
CACHE=$HOME/.cache/facelift
SRC=$CACHE/t3code # throwaway checkout, reset on every build: never edit it
OUT=$HOME/.local/share/facelift/frontend
MCP_OUT=$HOME/.local/share/facelift/mcp # tools for agents, see README.md
UPSTREAM=https://github.com/pingdotgg/t3code.git

say() { printf 'facelift: %s\n' "$*"; }
die() { say "$*" >&2; say "your current build was not changed" >&2; exit 1; }

for tool in git vp rsync; do command -v "$tool" >/dev/null || die "needs $tool"; done

installed_version() {
  local app found=()
  for app in "/Applications/T3 Code (Nightly).app" "/Applications/T3 Code (Beta).app" "/Applications/T3 Code.app"; do
    [ -f "$app/Contents/Info.plist" ] || continue
    found+=("$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")")
  done
  [ ${#found[@]} -eq 1 ] || return 1
  echo "${found[0]}"
}
VERSION=${T3CODE_VERSION:-$(installed_version || true)}
[ -n "$VERSION" ] || die "found no T3 Code app, or more than one; set T3CODE_VERSION"
TAG=v$VERSION

shopt -s nullglob
patches=("$HERE"/patches/*.patch)
[ ${#patches[@]} -gt 0 ] || die "no patches in $HERE/patches"

mkdir -p "$CACHE"
mkdir "$CACHE/lock" 2>/dev/null || die "another build is running (if not: rmdir $CACHE/lock)"
trap 'rmdir "$CACHE/lock"' EXIT

say "getting T3 Code $VERSION"
if [ ! -d "$SRC/.git" ]; then
  git -c advice.detachedHead=false clone -q --depth 1 --branch "$TAG" "$UPSTREAM" "$SRC" || die "could not get $TAG"
elif ! git -C "$SRC" rev-parse -q --verify "refs/tags/$TAG" >/dev/null; then
  git -C "$SRC" fetch -q --depth 1 "$UPSTREAM" "refs/tags/$TAG:refs/tags/$TAG" || die "could not get $TAG"
fi
cd "$SRC"
git reset -q --hard
git clean -fdq
git -c advice.detachedHead=false checkout -q "$TAG"

for patch in "${patches[@]}"; do
  git apply --index "$patch" || die "$(basename "$patch") no longer fits T3 Code $VERSION"
  say "applied $(basename "$patch")"
done

say "installing dependencies"
vp i >"$CACHE/install.log" 2>&1 || die "install failed, see $CACHE/install.log"

changed=() tests=()
while IFS= read -r file; do
  case $file in *.ts | *.tsx) changed+=("$file") ;; esac
  case $file in apps/web/*.test.ts | apps/web/*.test.tsx) tests+=("${file#apps/web/}") ;; esac
done < <(git diff --cached --name-only --diff-filter=d)

say "checking and building"
pids=() names=()
run() { # name command...
  local name=$1; shift
  "$@" >"$CACHE/$name.log" 2>&1 &
  pids+=($!); names+=("$name")
}
in_web() { cd apps/web && "$@"; }
[ ${#changed[@]} -eq 0 ] || run check node_modules/.bin/effect-tsgo vp check --continue-on-error "${changed[@]}"
[ ${#tests[@]} -eq 0 ] || run test in_web vp test run "${tests[@]}"
# Nightly source still carries the last stable version, which would not match the app's server.
run build in_web env APP_VERSION="$VERSION" vp build
MCP_SRC=src/components/agentTools/mcp/main.ts # gone if someone removes patch 11
[ ! -f "apps/web/$MCP_SRC" ] || run mcp in_web vp pack "$MCP_SRC" --no-config --format esm --platform node --out-dir "$CACHE/mcp"
failed=()
for i in "${!pids[@]}"; do wait "${pids[$i]}" || failed+=("$CACHE/${names[$i]}.log"); done
[ ${#failed[@]} -eq 0 ] || die "failed, see ${failed[*]}"
[ -s apps/web/dist/index.html ] || die "the build has no index.html"
[ ! -f "apps/web/$MCP_SRC" ] || [ -s "$CACHE/mcp/main.mjs" ] || die "the build has no MCP server"

# index.html goes last, so an open window never loads a page whose files are not there yet.
# Files of older builds stay for a day, for windows that are still open.
mkdir -p "$OUT"
rsync -a --exclude=/index.html apps/web/dist/ "$OUT/"
cp apps/web/dist/index.html "$OUT/.index.html.new"
mv -f "$OUT/.index.html.new" "$OUT/index.html"
(cd "$OUT" && find . -type f -mtime +1 -print) | while IFS= read -r file; do
  [ -e "apps/web/dist/$file" ] || rm -f "$OUT/$file"
done
if [ -f "apps/web/$MCP_SRC" ]; then
  first_time=; [ -e "$MCP_OUT/server.mjs" ] || first_time=1
  mkdir -p "$MCP_OUT"
  cp "$CACHE/mcp/main.mjs" "$MCP_OUT/.server.mjs.new"
  mv -f "$MCP_OUT/.server.mjs.new" "$MCP_OUT/server.mjs"
  # Only once: whoever removes the tools from T3 Code or Pi doesn't get them back with an update.
  if [ -n "$first_time" ]; then
    if command -v node >/dev/null; then node "$HERE/add-agent-tools.mjs" "$MCP_OUT/server.mjs"
    else say "the agent tools need Node; install it, then see README.md to add them"; fi
  fi
fi
say "built T3 Code $VERSION with ${#patches[@]} patch(es) in $OUT"
