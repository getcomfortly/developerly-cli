# developerly-cli

Public release artifacts for the Developerly CLI. Source lives in [`getcomfortly/developerly`](https://github.com/getcomfortly/developerly) (private).

## Install

One-liner — downloads the latest release matching your OS+arch and drops the binary into `~/.local/bin` (or `/usr/local/bin` if that's writable):

```sh
curl -fsSL https://raw.githubusercontent.com/getcomfortly/developerly-cli/main/install.sh | sh
```

Override the install dir with `INSTALL_DIR`:

```sh
curl -fsSL https://raw.githubusercontent.com/getcomfortly/developerly-cli/main/install.sh | INSTALL_DIR=/opt/bin sh
```

Supported platforms: `linux/amd64`, `linux/arm64`, `darwin/amd64`, `darwin/arm64`.

## After install

```sh
developerly auth login --token dvly_xxx     # paste your personal access token
developerly hooks install                    # optional: enables the TUI's claude-status chip
developerly tui                              # open the terminal UI
```

## Updating

Already installed? Use the built-in upgrade:

```sh
developerly upgrade
```

Or `--check` to see what's available without installing.

## Manual install

If you'd rather skip the script: pick the right tarball from the [latest release](https://github.com/getcomfortly/developerly-cli/releases/tag/latest), extract it, and put the `developerly` binary on `PATH`.
