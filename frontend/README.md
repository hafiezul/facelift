# Custom frontend

T3 Code's own interface with small patches applied. It goes with the [Facelift theme](../theme/facelift.json). There is one build, and it includes every patch. Each patch is one feature, so removing a feature means deleting its file and building again.

| Patch | What it does |
| --- | --- |
| [`01-context-breakdown`](./patches/01-context-breakdown.patch) | Shows cached input (with its share of all input), new input and output under **Context** in the thread details card. Click **Context** to hide or show these rows; T3 Code remembers your choice. A cache miss reads `0 (0%)`. "New input" includes tokens written to the cache. |
| [`02-prompt-cache-countdown`](./patches/02-prompt-cache-countdown.patch) | Adds **Prompt cache** to those rows: how long until the provider drops its cache, then `Expired`. Shows for Claude and for Claude models on Pi. T3 Code's server leaves the lifetime out for Pi, so the patch reads it from the end of Pi's own session file. The row is hidden when the provider doesn't say. Needs patch 01. |
| [`03-pi-usage-limits`](./patches/03-pi-usage-limits.patch) | Shows your subscription's usage limits on Pi threads. The limits follow the thread's Pi source (the part before `/` in the model name). `openai-codex` and `opencode-go` are matched to T3 Code's Codex and OpenCode on their own, and `github-copilot` and `google-ai-ultra` start as **None**, because T3 Code has no limits for them. For any other source, the card asks once. Click the name in that row to change it; the choice applies to every thread on that source. To hide the row, turn off **Usage limits** in the card's right-click menu. The provider must stay enabled in T3 Code and be signed in to the same account Pi uses; the patch can't check that. A provider that goes through a hub shows the hub's accounts. Also replaces **Set up** with **Unavailable** when access is already allowed but T3 Code could not read the limits. Needs patch 02. |
| [`04-docker-tab`](./patches/04-docker-tab.patch) | Adds a **Docker** tab to the right panel (press `K` in an empty panel). It lists the containers started from the thread's workspace first and shows why any failed. Each one has start, stop, restart, logs, a shell and links to its ports. The play button on a stack starts all its containers in the order Compose needs; its menu restarts, stops or deletes them all. Volumes, Images, Builds and Networks have their own sections, and deleting in one never touches another. Every delete asks first and lists what goes. **Compose up** in the footer creates and starts containers from the Compose files you pick, including nested and differently named ones. **Add to chat**, on a failed container's row and in every container's menu, puts its state, error and last 50 log lines in the message box; read them before you send, because logs can hold secrets. The thread details card gets a **Docker** row, such as `1 of 2 running, 1 failed`, that opens the tab. It shows what the tab last read, so it appears once you have opened the tab, and hovering says how old it is. The tab reads Docker through a hidden terminal on the thread's machine, so it needs terminal access there, and T3 Code apps without this patch show that terminal while the tab is open. Tested on macOS only. |
| [`05-pi-auto-continue`](./patches/05-pi-auto-continue.patch) | When a usage limit stops a Pi thread, schedules "Continue where you left off." for shortly after the reset. It follows T3 Code's own auto-resume setting. The reset time comes from the error, or from the limits linked in patch 03 when they show a full window. Without a time, the notice offers **Continue now** and **Continue all** for threads on the same Pi source. The task runs on T3 Code's server, so the window may be closed at the reset, but it must be open when the limit hits. Replying yourself removes the task. Settling the thread or changing its model pauses it. If you reply from a device without this patch while the window is closed, the thread also gets the scheduled message. Billing and credit errors never continue, nor does a thread that hits the limit again right after continuing. Needs patch 03. |
| [`06-pi-compact-idle`](./patches/06-pi-compact-idle.patch) | Makes Pi threads follow T3 Code's **Compact idle threads** setting (**Settings → Providers → Advanced**), as Claude's do. **When you return** shows a **Compact** chip next to Send once the prompt cache has expired; click it to keep the full history. **Before the cache expires** compacts any idle Pi thread two minutes before that, whichever thread is open. **Never** turns both off. A Pi provider can override the setting on its own page. Applies from 200,000 tokens, like Claude; change that in **Compact idle Pi threads over**, which is saved on this device. T3 Code's server does the automatic compaction for Claude only, so for Pi the app must be open at that moment; if it is not, the chip shows when you return. It is labeled "Context compacted before sending", because the server refuses the other label for Pi. Scheduled tasks don't compact a Pi thread after their run, as they can for Claude. Only works when patch 02 can tell when the cache expires. Needs patches 02 and 05. |
| [`07-kubernetes-tab`](./patches/07-kubernetes-tab.patch) | Adds a **Kubernetes** tab to the right panel (press `G` in an empty panel). It shows the sync state and health of Argo CD apps, those that deploy from the workspace's repository first, and under them the pods that fail and why. Open a row for its events; logs open in a terminal tab. The cluster and namespace in view are always on top. You pick the cluster once per project, and kubectl's current context is neither used nor changed. The tab only reads, and never asks for Secrets, environment variables or Helm values; logs and error messages are shown as they are. It needs `kubectl` on the thread's machine, signed in to the cluster, but no `argocd` login. Without read access to Argo CD's apps it shows only pods. A `KUBECONFIG` set only in your shell's startup files is ignored. It reads through the same kind of hidden terminal as patch 04, with the same limits. Tested on macOS only, and not yet with real production apps. Needs patch 04. |
| [`08-hairline-usage-limits`](./patches/08-hairline-usage-limits.patch) | Redesigns the usage limits rows in the thread details card to match **Context**'s hairline progress bar and vertical pace tick. Limit groups start collapsed and show the `5h · 7d` pair (with warning colors carried up) instead of only **Weekly**. For Antigravity, the collapsed summary defaults to the Gemini pool, and expanding groups the rows under **Gemini** and **Claude & GPT**. Needs patch 03. |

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
