# Custom frontend

T3 Code's own interface with small patches applied. It goes with the [Facelift theme](../theme/facelift.json). There is one build, and it includes every patch. Each patch is one feature, so removing a feature means deleting its file and building again.

| Patch | What it does |
| --- | --- |
| [`01-context-breakdown`](./patches/01-context-breakdown.patch) | Shows cached input (with its share of all input), new input and output under **Context** in the thread details card. Click **Context** to hide or show these rows; T3 Code remembers your choice. A cache miss reads `0 (0%)`. "New input" includes tokens written to the cache. |
| [`02-prompt-cache-countdown`](./patches/02-prompt-cache-countdown.patch) | Adds **Prompt cache** to those rows: how long until the provider drops its cache, then `Expired`. Shows for Claude and for Claude models on Pi. T3 Code's server leaves the lifetime out for Pi, so the patch reads it from the end of Pi's own session file. The row is hidden when the provider doesn't say. Needs patch 01. |
| [`03-pi-usage-limits`](./patches/03-pi-usage-limits.patch) | Shows your subscription's usage limits on Pi threads. The limits follow the thread's Pi source (the part before `/` in the model name). `openai-codex` and `opencode-go` are matched to T3 Code's Codex and OpenCode on their own, and `github-copilot` and `google-ai-ultra` start as **None**, because T3 Code has no limits for them. For any other source, the card asks once. Click the name in that row to change it; the choice applies to every thread on that source. To hide the row, turn off **Usage limits** in the card's right-click menu. The provider must stay enabled in T3 Code and be signed in to the same account Pi uses; the patch can't check that. A provider that goes through a hub shows the hub's accounts. Also replaces **Set up** with **Unavailable** when access is already allowed but T3 Code could not read the limits. Needs patch 02. |

## Build

Needs macOS, git and [Vite+](https://viteplus.dev/guide/) (`vp`).

```sh
bash frontend/build.sh
```

This gets the T3 Code source for the version you have installed, applies the patches, checks and builds it. The first time, choose **View > Use Custom Frontend…** in T3 Code, paste `~/.local/share/facelift/frontend` and choose **Trust and Use**.

A custom frontend runs with your T3 Code permissions, so read the patches first.

## Update

Run the same command after T3 Code updates. The window reloads by itself. If a patch no longer fits or a check fails, the script says which one and leaves your current build alone.

## Go back

**View > Restore Bundled Frontend**.

## Add a patch

Work in your own T3 Code checkout, on the tag of your installed version (`v<version>`) with the existing patches applied and committed. Then save your change as the next number:

```sh
git add -A && git diff --cached --binary > /path/to/facelift/frontend/patches/02-name.patch
```

Don't work in `~/.cache/facelift/t3code`. The build resets it every time.
