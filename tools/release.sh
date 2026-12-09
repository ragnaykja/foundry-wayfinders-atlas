#!/usr/bin/env bash
#
# Release script for Wayfinder's Atlas (module id: wayfinders-atlas).
#
#   tools/release.sh patch|minor|major|X.Y.Z [-n "Release notes"] [--dry-run]
#   tools/release.sh beta [-n "Notes"] [--dry-run]
#
# Two channels:
#   Stable  manifest …/releases/latest/download/module.json – what everyone installs.
#   Beta    manifest …/releases/download/beta/module.json   – install a test server from this
#           URL once, then Foundry's Update button fetches every beta. GitHub never counts the
#           beta pre-release as "latest", so stable users don't see it.
#
# "beta" publishes the current commit (any branch, main is not touched: no commit, no version
# tag, no changelog change) as <stable version>.N, e.g. 0.8.3.1, 0.8.3.2. The fourth number keeps
# Foundry's version compare right: the next stable 0.8.4 counts as newer than every 0.8.3.N.
# Every stable release is also put on the beta channel, so a beta server moves on to it.
#
# Release notes: -n, else the "## [Unveröffentlicht]" section of CHANGELOG.md, else the commit
# subjects since the last tag. CHANGELOG.md gets a "## X.Y.Z – date" section either way (the
# unreleased changes move under it, or the notes are added), and an empty unreleased section.
#
# Steps:
#   1. Safety checks: clean tree on main, commit identity is the GitHub noreply
#      address, no email addresses in history or tracked files.
#   2. Set version + download URL in module.json, date the changelog, commit, tag vX.Y.Z, push.
#   3. Build module.zip, create the GitHub release as your own account
#      (token from the git credential store) and upload module.json + module.zip.
#   4. Check that the manifest URL serves the new version.
#   5. Put the same version on the beta channel.
#
set -euo pipefail

REPO="ragnaykja/foundry-wayfinders-atlas"
NOREPLY="125876369+ragnaykja@users.noreply.github.com"
AUTHOR_NAME="Ragnaykja"
# Files and folders that go into module.zip (missing ones are skipped)
PACKAGE_PATHS="module.json README.md CONTRIBUTORS.md LICENSE CHANGELOG.md scripts styles lang templates assets icons fonts packs"

API="https://api.github.com/repos/$REPO"
UPLOADS="https://uploads.github.com/repos/$REPO"
MANIFEST_URL="https://github.com/$REPO/releases/latest/download/module.json"
BETA_TAG="beta"
BETA_MANIFEST_URL="https://github.com/$REPO/releases/download/$BETA_TAG/module.json"
BETA_DOWNLOAD_URL="https://github.com/$REPO/releases/download/$BETA_TAG/module.zip"

die()  { printf '\033[31m✖ %s\033[0m\n' "$*" >&2; exit 1; }
info() { printf '\033[36m▸ %s\033[0m\n' "$*"; }
ok()   { printf '\033[32m✔ %s\033[0m\n' "$*"; }

# ---------------------------------------------------------------- arguments
BUMP=""; NOTES=""; DRY_RUN=0
while [ $# -gt 0 ]; do
  case "$1" in
    -n|--notes) NOTES="${2:-}"; shift 2 ;;
    --dry-run)  DRY_RUN=1; shift ;;
    -h|--help)  sed -n '3,30p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *)          [ -z "$BUMP" ] || die "Unexpected argument: $1"; BUMP="$1"; shift ;;
  esac
done
[ -n "$BUMP" ] || die "Usage: tools/release.sh patch|minor|major|X.Y.Z|beta [-n notes] [--dry-run]"

cd "$(git rev-parse --show-toplevel)"
for cmd in jq curl zip unzip; do command -v "$cmd" >/dev/null || die "$cmd is missing"; done

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

# ---------------------------------------------------------------- shared helpers
package_paths() { local p out=""; for p in $PACKAGE_PATHS; do [ -e "$p" ] && out="$out $p"; done; echo "$out"; }

check_identity() {
  [ "$(git config user.email)" = "$NOREPLY" ] || die "git user.email is not the noreply address. Run: git config user.email $NOREPLY"
  [ "$(git config user.name)" = "$AUTHOR_NAME" ] || die "git user.name is not $AUTHOR_NAME. Run: git config user.name $AUTHOR_NAME"
  local leaked emails
  leaked=$(git log --format='%ae%n%ce' | sort -u | grep -vx "$NOREPLY" || true)
  [ -z "$leaked" ] || die "Commit history contains other email addresses – do NOT publish. Fix history first."
  emails=$(git grep -IhoE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' -- . ':!tools/release.sh' | grep -vx "$NOREPLY" || true)
  [ -z "$emails" ] || die "Tracked files contain email addresses – remove them before releasing."
  if git grep -Iq "/Users/" -- . ':!tools/release.sh'; then die "Tracked files contain a local /Users/ path"; fi
}

get_token() {
  TOKEN=$(printf 'protocol=https\nhost=github.com\n\n' | GIT_TERMINAL_PROMPT=0 git credential fill 2>/dev/null | sed -n 's/^password=//p')
  [ -n "$TOKEN" ] || die "No GitHub credential found in the git credential store"
  curl -sf -o /dev/null -H "Authorization: Bearer $TOKEN" "$API" || die "GitHub token cannot access $REPO"
}

gh_api() { # method url [json-file] → body in $WORK/resp.json, prints HTTP status
  local method=$1 url=$2 data=${3:-}
  curl -s -o "$WORK/resp.json" -w '%{http_code}' -X "$method" \
    -H "Authorization: Bearer $TOKEN" -H "Accept: application/vnd.github+json" \
    ${data:+--data @"$data"} "$url"
}

upload_assets() { # release-id dir
  local f ct http
  for f in module.json module.zip; do
    case "$f" in *.zip) ct=application/zip ;; *) ct=application/json ;; esac
    http=$(curl -s -o "$WORK/upload.json" -w '%{http_code}' \
      -H "Authorization: Bearer $TOKEN" -H "Content-Type: $ct" \
      --data-binary @"$2/$f" "$UPLOADS/releases/$1/assets?name=$f")
    [ "$http" = 201 ] || die "Uploading $f failed (HTTP $http)"
  done
}

# Build the beta-channel package of <ref> as <version> into <dir>: module.json points at the beta
# manifest and download, so Foundry keeps updating from the beta channel.
build_beta_package() { # ref version dir
  local ref=$1 version=$2 dir=$3
  mkdir -p "$dir"
  # shellcheck disable=SC2046
  git archive --format=zip -o "$dir/module.zip" "$ref" $(package_paths)
  git show "$ref:module.json" | jq --arg v "$version" --arg m "$BETA_MANIFEST_URL" --arg d "$BETA_DOWNLOAD_URL" \
    '.version = $v | .manifest = $m | .download = $d' > "$dir/module.json"
  (cd "$dir" && zip -q module.zip module.json)
  unzip -tq "$dir/module.zip" >/dev/null || die "module.zip is corrupt"
}

# Put <ref> on the beta channel as <version>: move the "beta" tag, replace the pre-release's files.
publish_beta() { # ref version title notes
  local ref=$1 version=$2 title=$3 notes=$4 dir="$WORK/beta" http id body live
  build_beta_package "$ref" "$version" "$dir"
  git tag -f "$BETA_TAG" "$ref" >/dev/null
  git push -qf origin "refs/tags/$BETA_TAG"
  body=$(printf '%s\n\n**Beta-Manifest-URL** (nur für Test-Server):\n```\n%s\n```\n' "$notes" "$BETA_MANIFEST_URL")
  jq -n --arg tag "$BETA_TAG" --arg name "$title" --arg body "$body" \
    '{tag_name: $tag, name: $name, body: $body, draft: false, prerelease: true, make_latest: "false"}' > "$WORK/beta.json"
  http=$(gh_api GET "$API/releases/tags/$BETA_TAG")
  if [ "$http" = 200 ]; then
    id=$(jq -r .id "$WORK/resp.json")
    for asset in $(jq -r '.assets[].id' "$WORK/resp.json"); do
      http=$(gh_api DELETE "$API/releases/assets/$asset"); [ "$http" = 204 ] || die "Removing old beta file failed (HTTP $http)"
    done
    http=$(gh_api PATCH "$API/releases/$id" "$WORK/beta.json"); [ "$http" = 200 ] || die "Updating the beta release failed (HTTP $http)"
  else
    http=$(gh_api POST "$API/releases" "$WORK/beta.json"); [ "$http" = 201 ] || die "Creating the beta release failed (HTTP $http): $(jq -r .message "$WORK/resp.json")"
    id=$(jq -r .id "$WORK/resp.json")
  fi
  upload_assets "$id" "$dir"
  for _ in $(seq 20); do
    live=$(curl -sL "$BETA_MANIFEST_URL" | jq -r .version 2>/dev/null || true)
    [ "$live" = "$version" ] && break
    sleep 3
  done
  [ "$live" = "$version" ] || die "Beta manifest still serves version '$live'"
  curl -sfL -o "$WORK/check-beta.zip" "$BETA_DOWNLOAD_URL" && cmp -s "$WORK/check-beta.zip" "$dir/module.zip" || die "Beta download does not serve the uploaded zip"
  ok "Beta channel serves $version"
}

# ---------------------------------------------------------------- beta release
if [ "$BUMP" = beta ]; then
  CURRENT=$(jq -r .version module.json)
  [ -z "$(git status --porcelain)" ] || die "Working tree is not clean – commit or stash first"
  check_identity
  ok "Safety checks passed"
  LIVE_BETA=$(curl -sfL "$BETA_MANIFEST_URL" 2>/dev/null | jq -r .version 2>/dev/null || true)
  case "$LIVE_BETA" in
    "$CURRENT".*) N=$(( ${LIVE_BETA##*.} + 1 )) ;;
    *)            N=1 ;;
  esac
  VERSION="$CURRENT.$N"
  SHORT=$(git rev-parse --short HEAD)
  BRANCH=$(git branch --show-current)
  if [ -z "$NOTES" ]; then
    NOTES=$(git log --format='- %s' "$(git describe --tags --abbrev=0 --match 'v*' 2>/dev/null || echo HEAD)..HEAD" | grep -v '^- Release v' || true)
    [ -n "$NOTES" ] || NOTES="- Stand von $SHORT"
  fi
  NOTES=$(printf 'Testversion von `%s` (%s). Nicht für Spielrunden gedacht.\n\n%s' "$BRANCH" "$SHORT" "$NOTES")
  info "Beta $VERSION from $BRANCH ($SHORT)"
  if [ "$DRY_RUN" = 1 ]; then
    build_beta_package HEAD "$VERSION" "$WORK/beta"
    info "Dry run – nothing changed or published."
    echo "  module.json in the package:"; unzip -p "$WORK/beta/module.zip" module.json | jq '{version, manifest, download}' | sed 's/^/    /'
    echo "  Notes:"; printf '%s\n' "$NOTES" | sed 's/^/    /'
    exit 0
  fi
  get_token
  # Commits of a branch only on this machine still travel with the tag
  publish_beta HEAD "$VERSION" "Beta $VERSION" "$NOTES"
  echo
  echo "  Beta-Manifest: $BETA_MANIFEST_URL"
  exit 0
fi

# ---------------------------------------------------------------- version
CURRENT=$(jq -r .version module.json)
IFS=. read -r MA MI PA <<EOF
$CURRENT
EOF
case "$BUMP" in
  patch) VERSION="$MA.$MI.$((PA + 1))" ;;
  minor) VERSION="$MA.$((MI + 1)).0" ;;
  major) VERSION="$((MA + 1)).0.0" ;;
  *)     echo "$BUMP" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' || die "Invalid version: $BUMP"; VERSION="$BUMP" ;;
esac
TAG="v$VERSION"
DOWNLOAD_URL="https://github.com/$REPO/releases/download/$TAG/module.zip"
info "Version $CURRENT → $VERSION ($TAG)"

# ---------------------------------------------------------------- safety checks
[ "$(git branch --show-current)" = "main" ] || die "Not on branch main"
[ -z "$(git status --porcelain)" ] || die "Working tree is not clean – commit or stash first"
git rev-parse -q --verify "refs/tags/$TAG" >/dev/null && die "Tag $TAG already exists"

check_identity
ok "Safety checks passed"

git fetch -q origin main
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || [ "$(git merge-base HEAD origin/main)" = "$(git rev-parse origin/main)" ] \
  || die "origin/main has commits you don't have – pull first"

# ---------------------------------------------------------------- notes
CHANGELOG=CHANGELOG.md
UNRELEASED_RE='^## \[?(Unreleased|Unveröffentlicht)\]?[[:space:]]*$'
# The changes written under the unreleased heading (without blank lines around them)
UNRELEASED=""
if [ -f "$CHANGELOG" ]; then
  UNRELEASED=$(RE="$UNRELEASED_RE" awk '
    $0 ~ ENVIRON["RE"] { on = 1; next }
    /^## / { if ( on ) exit }
    on { buf[++n] = $0 }
    END {
      s = 1; while ( s <= n && buf[s] ~ /^[[:space:]]*$/ ) s++
      e = n; while ( e >= s && buf[e] ~ /^[[:space:]]*$/ ) e--
      for ( i = s; i <= e; i++ ) print buf[i]
    }' "$CHANGELOG")
fi
PREV_TAG=$(git describe --tags --abbrev=0 --match 'v*' 2>/dev/null || true)
if [ -z "$NOTES" ] && [ -n "$UNRELEASED" ]; then NOTES="$UNRELEASED"; fi
if [ -z "$NOTES" ]; then
  RANGE=${PREV_TAG:+$PREV_TAG..HEAD}
  NOTES=$(git log --format='- %s' ${RANGE:-HEAD} | grep -v '^- Release v' || true)
fi

# CHANGELOG.md with the new version: a fresh unreleased heading on top, then the version with
# today's date. Its text is what was unreleased, or else the release notes.
write_changelog() {
  [ -f "$CHANGELOG" ] || printf '# Changelog\n\n## [Unveröffentlicht]\n' > "$CHANGELOG"
  if grep -Eq "^## \[?v?$VERSION\]?([[:space:]]|$)" "$CHANGELOG"; then cp "$CHANGELOG" "$1"; return 0; fi
  local insert=""
  [ -n "$UNRELEASED" ] || insert="$NOTES"
  RE="$UNRELEASED_RE" HEAD_LINE="## $VERSION – $(date +%Y-%m-%d)" INSERT="$insert" awk '
    function block() {
      print ENVIRON["HEAD_LINE"]; print ""
      if ( ENVIRON["INSERT"] != "" ) { print ENVIRON["INSERT"]; print "" }
    }
    $0 ~ ENVIRON["RE"] && !done { print; print ""; block(); done = 1; skip = 1; next }
    /^## / && !done { print "## [Unveröffentlicht]"; print ""; block(); done = 1 }
    skip && /^[[:space:]]*$/ { next }
    { skip = 0; print }
    END { if ( !done ) { print ""; print "## [Unveröffentlicht]"; print ""; block() } }
  ' "$CHANGELOG" > "$1"
}
BODY_TEXT=$(printf '%s\n\n**Manifest-URL:**\n```\n%s\n```\n' "$NOTES" "$MANIFEST_URL")

if [ "$DRY_RUN" = 1 ]; then
  PATHS=""; for p in $PACKAGE_PATHS; do [ -e "$p" ] && PATHS="$PATHS $p"; done
  # shellcheck disable=SC2086
  git archive --format=zip -o "$WORK/module.zip" HEAD $PATHS
  info "Dry run – nothing changed or published."
  write_changelog "$WORK/CHANGELOG.md"
  echo "  CHANGELOG.md would begin with:"; sed -n '1,14p' "$WORK/CHANGELOG.md" | sed 's/^/    /'
  echo "  Package contents:"; unzip -Z1 "$WORK/module.zip" | sed 's/^/    /'
  echo "  Release notes:"; printf '%s\n' "$BODY_TEXT" | sed 's/^/    /'
  exit 0
fi

# ---------------------------------------------------------------- token
get_token

# ---------------------------------------------------------------- bump, commit, tag, push
jq --arg v "$VERSION" --arg d "$DOWNLOAD_URL" '.version = $v | .download = $d' module.json > "$WORK/module.json"
cp "$WORK/module.json" module.json
write_changelog "$WORK/CHANGELOG.md"
cp "$WORK/CHANGELOG.md" "$CHANGELOG"
git add module.json "$CHANGELOG"
git commit -q -m "Release $TAG"
git tag "$TAG"
git push -q origin main
git push -q origin "$TAG"
ok "Pushed commit and tag $TAG"

# ---------------------------------------------------------------- package
PATHS=""; for p in $PACKAGE_PATHS; do [ -e "$p" ] && PATHS="$PATHS $p"; done
# shellcheck disable=SC2086
git archive --format=zip -o "$WORK/module.zip" "$TAG" $PATHS
git show "$TAG:module.json" > "$WORK/module.json"
unzip -tq "$WORK/module.zip" >/dev/null || die "module.zip is corrupt"
ok "Built module.zip ($(wc -c < "$WORK/module.zip" | tr -d ' ') bytes)"

# ---------------------------------------------------------------- GitHub release
jq -n --arg tag "$TAG" --arg body "$BODY_TEXT" \
  '{tag_name: $tag, name: $tag, body: $body, draft: false, prerelease: false, make_latest: "true"}' > "$WORK/release.json"
HTTP=$(curl -s -o "$WORK/release-resp.json" -w '%{http_code}' \
  -H "Authorization: Bearer $TOKEN" -H "Accept: application/vnd.github+json" \
  --data @"$WORK/release.json" "$API/releases")
[ "$HTTP" = 201 ] || die "Creating the release failed (HTTP $HTTP): $(jq -r .message "$WORK/release-resp.json")"
RELEASE_ID=$(jq -r .id "$WORK/release-resp.json")
RELEASE_URL=$(jq -r .html_url "$WORK/release-resp.json")
ok "Release created by $(jq -r .author.login "$WORK/release-resp.json")"

upload_assets "$RELEASE_ID" "$WORK"
ok "Uploaded module.json and module.zip"

# ---------------------------------------------------------------- verify
LIVE=""
for _ in $(seq 20); do
  LIVE=$(curl -sL "$MANIFEST_URL" | jq -r .version 2>/dev/null || true)
  [ "$LIVE" = "$VERSION" ] && break
  sleep 3
done
[ "$LIVE" = "$VERSION" ] || die "Manifest URL still serves version '$LIVE' – check the release page"
curl -sfL -o "$WORK/check.zip" "$DOWNLOAD_URL" && cmp -s "$WORK/check.zip" "$WORK/module.zip" || die "Download URL does not serve the uploaded zip"

ok "Manifest serves $VERSION, download verified"

# A beta server moves on to the stable version (and stays on the beta channel)
publish_beta "$TAG" "$VERSION" "Beta-Kanal: $VERSION (stabil)" "Stabile Version $VERSION, auch auf dem Beta-Kanal.

$NOTES"
echo
echo "  $RELEASE_URL"
echo "  Manifest: $MANIFEST_URL"
