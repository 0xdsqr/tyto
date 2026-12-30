usage() {
	cat <<'END'
Makes a release of Tyto: a signed tag, from which GitHub builds the download.

usage: nix run .#release [-- OPTIONS] [patch | minor | major | X.Y.Z]

Without a version, the commits since the last release decide.

  --dry-run   show the version and its notes, and change nothing
  --yes       don't ask before the tag is pushed
END
}

fail() {
	echo "release: $1" >&2
	exit 1
}

dry=false
yes=false
want=auto
for arg in "$@"; do
	case "$arg" in
	--dry-run) dry=true ;;
	--yes) yes=true ;;
	-h | --help)
		usage
		exit
		;;
	patch | minor | major) want="$arg" ;;
	*)
		[[ "$arg" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || {
			usage >&2
			exit 2
		}
		want="$arg"
		;;
	esac
done

cd "$(git rev-parse --show-toplevel)"
file=libs/engine/version.blood
[ -f "$file" ] || fail "this isn't Tyto's repository"

git fetch --quiet --tags origin main
last=$(git describe --tags --abbrev=0 --match 'v*' 2>/dev/null || true)
case "$want" in
auto) version=$(git-cliff --bumped-version 2>/dev/null) ;;
patch | minor | major) version=$(git-cliff --bump "$want" --bumped-version 2>/dev/null) ;;
*) version="$want" ;;
esac
version="${version#v}"
tag="v$version"
[ "$tag" != "$last" ] || fail "nothing has changed for a release since $last"
if [ -n "$last" ] && [ "$(printf '%s\n' "$last" "$tag" | sort -V | tail -1)" != "$tag" ]; then
	fail "$tag is older than $last"
fi

echo "Tyto $version${last:+, after ${last#v}}"
echo
git-cliff --unreleased --tag "$tag" --strip all 2>/dev/null
echo
if $dry; then exit; fi

[ "$(git branch --show-current)" = main ] || fail "you aren't on main"
[ -z "$(git status --porcelain)" ] || fail "there are changes that aren't committed"
commit=$(git rev-parse HEAD)
[ "$commit" = "$(git rev-parse origin/main)" ] || fail "main isn't the same as on GitHub: push or pull first"
checks=$(gh run list --workflow check.yml --commit "$commit" --limit 1 --json status,conclusion --jq '.[0] | if . == null then "missing" elif .status != "completed" then .status else .conclusion end')
[ "$checks" = success ] || fail "the checks of this commit on GitHub are: $checks"

if ! $yes; then
	read -rp "Release this? Everyone can see it then. [y/N] " answer
	[ "$answer" = y ] || fail "stopped, and nothing has changed"
fi

# Nothing was changed before this, so what doesn't work out can be taken back.
trap 'git restore --staged --worktree "$file"' ERR
sed -i "s/VERSION: str = \".*\"/VERSION: str = \"$version\"/" "$file"
if ! git diff --quiet -- "$file"; then
	nix flake check
	git commit --quiet --gpg-sign --message "chore(release): $version" -- "$file"
fi
trap - ERR
git tag --sign --message "Tyto $version" "$tag"
git push --atomic origin main "$tag" || {
	git tag --delete "$tag" >/dev/null
	fail "the push didn't work, so there is no $tag. Push main, wait for its checks, and try again"
}

echo
echo "GitHub builds it now: https://github.com/0xdsqr/tyto/actions/workflows/release.yml"
