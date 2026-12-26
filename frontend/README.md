# Custom frontend

T3 Code's own interface with small patches applied. It goes with the [Facelift theme](../theme/facelift.json). There is one build, and it includes every patch. Each patch is one feature, so removing a feature means deleting its file and building again. Some patches need others, as the table says. Patches 04, 07, 09, 10 and 11 describe what they do without patch 12, which moves their tabs to the Operations page.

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
| [`09-ci-tab`](./patches/09-ci-tab.patch) | Adds a **CI** tab to the right panel (press `I` in an empty panel) for GitHub Actions (`gh`) and Azure Pipelines (`az` with the `azure-devops` extension). Lists runs on the thread's branch first with failures on top, filters by workflow, expands rows to show job and failed-step details, opens live watch or failed logs in a terminal tab, reruns or cancels runs (cancelling asks first), and adds a failure summary plus the last 50 failed log lines to the message box. Respects **Settings → Source control & issues** (GitHub/Azure DevOps toggles and per-owner/repo `gh` account overrides, without changing `gh auth switch`). Auto-detects GitHub remotes (including `github-*` SSH host aliases), scans nested git repositories when the workspace folder itself is not a git repo (with a repo switcher in the scope bar), and finds the Azure DevOps project that builds the workspace's GitHub repositories with the `az login` account (needs `curl`; asks for the org and project only when that finds none or several), remembering it per workspace. Reads through the same hidden terminal as patch 04, with the same limits. Tested on macOS only. Needs patches 04 and 07. |
| [`10-log-view`](./patches/10-log-view.patch) | Opens **Logs** from the Docker, Kubernetes and CI tabs in a right-panel tab of their own instead of a terminal. Find, an errors-only filter, times, line wrapping, and **Add to chat** for selected lines. Docker and Kubernetes logs stream live, starting with the last 1,000 lines (200 or 5,000 for choice); Kubernetes logs switch between containers and to the run before the last restart. CI logs are split by step and open at the failed one; an unfinished GitHub job shows only step progress, because `gh` has no log until the job is done. When the panel is wide, such as expanded, the list shows next to the log. **Open in terminal** stays in the log's menu. **Compose up** shows its output here too, instead of in a terminal: the tab closes when it succeeds and stays open with the error when it fails. It runs through your own shell, so variables from your startup files reach the Compose file. The output is kept until T3 Code reloads. A live log stops by itself about three minutes after its window is gone, where `/bin/sh` supports `read -t` (macOS does; `dash` does not). Keeps at most the last 400 KB of a CI log. Tested on macOS only. Needs patches 04, 07 and 09. |
| [`11-agent-tools`](./patches/11-agent-tools.patch) | Lets agents use what the Docker and Kubernetes tabs know, and open the Docker, Kubernetes, CI and log tabs in your window. The Docker tab also gets a group for stacks started from another folder of the same repository, such as your main checkout when the thread is in a worktree, with the branch they run from. The build makes a small [MCP server](#tools-for-agents) from the tabs' own code and adds it to T3 Code and Pi the first time. The Kubernetes tab saves the cluster and namespace you pick to `~/.local/state/facelift` on the thread's machine, so agents ask the same one, in every worktree of the project, also when the project is a folder that holds several repositories. A tab opens only while the agent is working and its thread is on screen, and leaves your keyboard focus where it is. Otherwise the agent is told that it didn't open. While an agent works, the thread on screen keeps one hidden terminal open for this. Tested on macOS only. Needs patches 04, 07, 09 and 10. |
| [`12-operations`](./patches/12-operations.patch) | Moves Docker, Kubernetes and CI out of the right panel into one page, **Operations**, that you can open from any thread. See [Operations](#operations). Without this patch, you get the tabs of patches 04, 07 and 09 back. Tested on macOS only, and only with stand-ins for Docker, clusters, GitHub and Azure. Needs patches 04, 07, 09, 10 and 11. |

## Build

Needs macOS, git and [Vite+](https://viteplus.dev/guide/) (`vp`).

```sh
bash frontend/build.sh
```

This gets the T3 Code source for the version you have installed, applies the patches, checks and builds it. The first time, choose **View > Use Custom Frontend…** in T3 Code, paste `~/.local/share/facelift/frontend` and choose **Trust and Use**.

A custom frontend runs with your T3 Code permissions, so read the patches first.

## Operations

Click **Operations** at the bottom of the sidebar, or press `⌘⇧U`. Press it again to return to where you were, with your unsent text still there. Hover the row to see what failed and go straight to it.

| View | What it shows |
| --- | --- |
| **Overview** | What needs attention, what can't be checked, what is in progress and what is being watched. It only repeats what the other views last read. Hidden until at least two of the tools are set up. |
| **Docker** | Every container on a machine, the open thread's first, with logs, Compose up, volumes, images, builds and networks. |
| **Kubernetes** | Argo CD apps and pods in the cluster and namespace you pick there. It only reads. |
| **CI** | GitHub Actions and Azure Pipelines runs of the repositories behind your projects. |

- **Watching:** Docker is checked every minute. Clusters and repositories are checked in the background only after you pick them in **Choose what to watch**: clusters every 2 minutes, repositories every 3, which is about 40 GitHub requests an hour for each. All checks pause while the window is hidden, and each visible window checks Docker by itself.
- **What counts as failed:** something that should be running and isn't, once two checks agree. A stack that is switched off doesn't count, and neither does an app that is only out of sync. For CI, only failures on the default branch and on branches you have a thread for count; the others are just listed. What can't be read says **Can't check**.
- **Stopping and deleting:** the question names the machine and what it affects. A stack action looks at the stack again first, and asks again if it has changed.
- **Cluster logins:** when a cluster's login fails or doesn't answer, it isn't asked again until you press **Try again**, because some logins open a browser window every time. Two open windows can each try once.
- **With your chats:** **Add to chat** puts a failure and its log in the message box of the thread you pick. Nothing is sent until you send it. Read it first, because logs can hold secrets. A list or log can also open beside a chat.
- **Limits:** CI reads the latest 30 runs of each repository. The old CI tab's workflow filter and **Watch in terminal** are gone. A machine that is saved but offline shows **Can't check** until you stop watching it.

## Tools for agents

The build also makes an MCP server, which needs Node on your `PATH`. The first time, it adds the server for you and says so:

- **T3 Code**, in `~/.t3/userdata/settings.json`, for Claude, Codex and the other agents T3 Code gives its servers to.
- **Pi**, in `~/.pi/agent/mcp.json`, if you have Pi. T3 Code gives Pi no MCP servers.

An entry named `facelift` that is already there is left alone, and later builds touch neither file. To add the server again, or on a machine you didn't build on:

```sh
node frontend/add-agent-tools.mjs ~/.local/share/facelift/mcp/server.mjs
```

Then start a new thread. Agents only ask the cluster you confirmed for their project: pick it on the Kubernetes page and choose **Use for agents in** and the project's name. Looking at another cluster doesn't change it.

| Tool | What it does |
| --- | --- |
| `docker_containers`, `docker_logs` | This workspace's containers and those started from another folder of the same repository, why any failed, and their logs. If several stacks could be meant, the agent is told to ask. |
| `docker_action` | Starts, stops or restarts one of those containers. Stopping needs your OK. It refuses other projects' containers and never deletes. |
| `kubernetes_status`, `kubernetes_events`, `kubernetes_logs` | Apps, failing pods, events and logs in the cluster you picked. They only read. |
| `open_tab` | Offers to open Docker, Kubernetes or CI, or the live log of a container or pod, in a line above the message box. Nothing opens until you click it. |

These limits are only about these tools: an agent that can use a shell can still run `docker` and `kubectl` itself. Logs go to the model as they are, and can hold secrets.

To remove it, delete the entry from the settings, or run `pi mcp remove facelift`.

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
