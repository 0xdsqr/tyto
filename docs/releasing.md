# Checks and releases

Nix does all of it. GitHub only runs the same commands on its machines, so what works here works there.

```mermaid
flowchart LR
  commit["Commits on main"] --> check["<b>check</b><br>on every push<br>and pull request"]
  check -- "green" --> tool["<b>nix run .#release</b><br>on your Mac:<br>version, signed tag"]
  tool -- "v0.2.0" --> build["<b>release</b><br>checks again,<br>builds the download"]
  build --> page["Release on GitHub:<br>app, checksums, notes"]
```

## Checks

`nix flake check` is everything. On a Mac that is the app, its lint, its tests, the download, the release tool, and the formatting of Nix files, scripts and workflows. Tyto Dev is left out, as it is the same code. Each is a build of its own, so they run side by side, and Nix only does again what a change touches. On Linux it is the same without the app, until Tyto runs there.

`.github/workflows/check.yml` runs it on both. On the Mac it keeps what it built for the next run, about 20 MB, so a commit that only changes a page builds nothing. It also checks that all systems can be evaluated, and that the commits of a pull request have [conventional](https://www.conventionalcommits.org) messages.

## The version

It is in one place, `libs/engine/version.blood`. The app says it to the agents and with `tyto --version`, and Nix reads it from there. The commits since the last release decide the next one:

| Commit | Next version after 0.2.3 | In the notes |
|---|---|---|
| `fix:`, `perf:` | 0.2.4 | Yes |
| `feat:` | 0.3.0 | Yes |
| With `!`, for something that breaks | 0.3.0, or 2.0.0 after 1.2.3 | Yes, marked as breaking |
| `docs:`, `refactor:`, `test:`, `ci:`, `build:`, `chore:`, `style:` | None by itself | No |

1.0 only comes when someone asks for it. `cliff.toml` has these rules, and how the notes look.

## Make a release

```sh
nix run .#release -- --dry-run   # the version and its notes, and nothing else
nix run .#release                # asks, and then does it
nix run .#release -- minor       # or patch, major, or a version such as 0.4.0
```

It wants to be on `main`, with nothing uncommitted, at the same commit as GitHub, and with green checks there. Then it writes the version, runs the checks again, commits that as `chore(release): 0.2.0`, makes a signed tag and pushes both.

The tag starts `.github/workflows/release.yml`:

1. It checks that the tag is the version in the code.
2. It runs all checks and builds the download from the source alone, without anything kept from earlier runs. This part can't write to the repository.
3. It starts the app out of the finished download.
4. It publishes the download with checksums, notes, and a proof that GitHub built it from this commit.

Start the workflow by hand to try it. Then it does everything but publish.

**When it fails**, nothing was published. If GitHub was at fault, run it again. If Tyto was, fix it, and make the next version. A tag that others have seen doesn't move.

## For another system

1. Add its package in `nix/packages/default.nix`, and its download beside `archive.nix`.
2. Add a line with a runner to `matrix` in both workflows.

## Not yet

- **Registered with Apple.** The app is signed, but not with a certificate of Apple's, so macOS asks once before it opens what a browser downloaded. It doesn't with Nix or `curl`, so this can wait. It needs an Apple Developer account, and `rcodesign`, which signs the app now, can do it on any machine.
- **A script to install it** with `curl`. The name of the download never changes, so that a script can always find the latest.
- **A cache for people with Nix**, so that they don't have to build Tyto.
