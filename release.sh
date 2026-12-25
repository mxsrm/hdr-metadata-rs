#!/usr/bin/env bash
# Usage: release.sh <major|minor|patch> [--execute]
# Previews the release unless --execute is given.
set -euo pipefail
cd "$(dirname "$0")"

die() {
    echo "error: $*" >&2
    exit 1
}

# Prints the changelog sections for the commits since the given tag.
notes() {
    git log --reverse --format='%s%x1f%b%x1e' "$1..HEAD" | awk '
        BEGIN {
            RS = "\036"; FS = "\037"
            count = split("feat fix refactor docs perf style build test chore revert", order, " ")
            title["feat"] = "🚀 Features"
            title["fix"] = "🐛 Bug Fixes"
            title["refactor"] = "🚜 Refactor"
            title["docs"] = "📚 Documentation"
            title["perf"] = "⚡ Performance"
            title["style"] = "🎨 Styling"
            title["build"] = "🔨 Build"
            title["test"] = "🧪 Testing"
            title["chore"] = "⚙️ Miscellaneous Tasks"
            title["revert"] = "◀️ Revert"
        }
        {
            sub(/^\n/, "", $1)
            if (!match($1, /^[a-z]+(\([^)]*\))?!?: /)) next
            prefix = substr($1, 1, RLENGTH - 2)
            text = substr($1, RLENGTH + 1)
            type = scope = prefix
            sub(/[(!].*/, "", type)
            if (!sub(/^[a-z]+\(/, "", scope)) scope = ""
            sub(/\).*/, "", scope)
            if (type == "chore" && scope ~ /^(release|deps)/) next
            if (type == "ci") type = "chore"
            breaking = prefix ~ /!$/ || $2 ~ /(^|\n)BREAKING[ -]CHANGE: /
            items[type] = items[type] "- " (scope ? "*(" scope ")* " : "") \
                (breaking ? "[**breaking**] " : "") toupper(substr(text, 1, 1)) substr(text, 2) "\n"
        }
        END {
            for (i = 1; i <= count; i++)
                if (items[order[i]]) printf "### %s\n\n%s\n", title[order[i]], items[order[i]]
        }'
}

old=$(sed -n 's/^version = "\(.*\)"$/\1/p' Cargo.toml)
[[ $old =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)$ ]] || die "unsupported version '$old' in Cargo.toml"
major=${BASH_REMATCH[1]} minor=${BASH_REMATCH[2]} patch=${BASH_REMATCH[3]}
case ${1-} in
    major) new=$((major + 1)).0.0 ;;
    minor) new=$major.$((minor + 1)).0 ;;
    patch) new=$major.$minor.$((patch + 1)) ;;
    *) die "expected major, minor or patch" ;;
esac
[[ $# -eq 1 || ($# -eq 2 && $2 == --execute) ]] || die "unknown arguments: ${*:2}"
tag=v$new

changes=$(notes "v$old")
[[ $changes ]] || die "no changes since v$old"
printf '%s -> %s\n\n%s\n' "$old" "$new" "$changes"
[[ ${2-} ]] || exit 0

[[ $(git branch --show-current) == main ]] || die "not on main"
[[ -z $(git status --porcelain) ]] || die "uncommitted changes"
[[ -z $(git tag --list "$tag") ]] || die "$tag already exists"
gh repo view --json name >/dev/null
for remote in $(git remote); do
    git fetch --quiet "$remote" main
    git merge-base --is-ancestor FETCH_HEAD HEAD || die "$remote has commits that are missing here"
done

trap 'git restore --staged --worktree Cargo.toml Cargo.lock CHANGELOG.md' ERR
sed -i.bak "s/^version = \"$old\"$/version = \"$new\"/" Cargo.toml
rm Cargo.toml.bak
cargo update --quiet --workspace --offline
changelog=$(
    sed '/^## /,$d' CHANGELOG.md
    printf '## [%s] - %s\n\n%s\n\n' "$new" "$(date +%F)" "$changes"
    sed -n '/^## /,$p' CHANGELOG.md
)
printf '%s\n' "$changelog" >CHANGELOG.md
git commit --quiet -S -m "chore(release): prepare for $tag" Cargo.toml Cargo.lock CHANGELOG.md
trap - ERR
git tag -s -m "$tag" "$tag"
git verify-tag "$tag"

echo "Created $tag locally. If a step below fails, finish the remaining ones by hand."
for remote in $(git remote); do
    git push --atomic "$remote" main "$tag"
done
gh release create "$tag" --title "$tag" --notes "$changes" --verify-tag
