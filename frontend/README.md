# Custom frontend

T3 Code's own interface with small patches applied. It goes with the [T3 Cosplay theme](../theme/t3-cosplay.json). There is one build, and it includes every patch. Each patch is one feature, so removing a feature means deleting its file and building again.

| Patch | What it does |
| --- | --- |
| [`01-context-breakdown`](./patches/01-context-breakdown.patch) | Shows cached input (with its share of all input), new input and output under **Context** in the thread details card. Click **Context** to hide or show these rows; T3 Code remembers your choice. A cache miss reads `0 (0%)`. "New input" includes tokens written to the cache. |

## Build

Needs macOS, git and [Vite+](https://viteplus.dev/guide/) (`vp`).

```sh
bash frontend/build.sh
```

This gets the T3 Code source for the version you have installed, applies the patches, checks and builds it. The first time, choose **View > Use Custom Frontend…** in T3 Code, paste `~/.local/share/t3-cosplay/frontend` and choose **Trust and Use**.

A custom frontend runs with your T3 Code permissions, so read the patches first.

## Update

Run the same command after T3 Code updates. The window reloads by itself. If a patch no longer fits or a check fails, the script says which one and leaves your current build alone.

## Go back

**View > Restore Bundled Frontend**.

## Add a patch

Work in your own T3 Code checkout, on the tag of your installed version (`v<version>`) with the existing patches applied and committed. Then save your change as the next number:

```sh
git add -A && git diff --cached --binary > /path/to/t3-cosplay/frontend/patches/02-name.patch
```

Don't work in `~/.cache/t3-cosplay/t3code`. The build resets it every time.
