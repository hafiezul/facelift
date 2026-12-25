# Idea: Docker panel

Status: researched on 2026-12-25 against T3 Code `v0.1.18-nightly.20261224.6733`. The tab is built as [`04-docker-tab`](../patches/04-docker-tab.patch): the list, ports, Start, Stop, Restart, Logs and Open shell, plus Start all, Restart all, Stop all and Delete all for a stack, sections for volumes, images, builds and networks, and Compose up with an optional rebuild. Add to chat and the details row are built too.

See and control the containers of the workspace you are in, without leaving T3 Code. It is not meant to replace Docker Desktop or OrbStack.

## Design

**A Docker tab in the right panel**, next to Terminal, Files and Diff.

```
This workspace                  2 of 3 running   [Up] [⋯]
■ api              Failed to start              [Start] [⋯]
    error mounting config.yaml: not a directory
    [Add to chat] [Logs]
● web              :8080 ↗   Healthy             [Stop] [⋯]
● mongodb                    Healthy             [Stop] [⋯]
› Other stacks     2 stacks, all stopped
```

**A Docker row in the thread details card**: `2/3 running · 1 failed`. It opens the tab, and is hidden when the workspace has no containers.

Rules:

- **This workspace first.** Match the Compose label `com.docker.compose.project.working_dir` to the thread's worktree, not the project name. Several worktrees of one repo can share a project name, so the name alone would mislead.
- **Everything else is collapsed** under Other stacks. Kubernetes containers (`k8s_*`) are hidden. This machine has 47 containers and only 3 belong to the running stack.
- **Problems sort first and explain themselves.** When a container fails to start, its logs are empty or from an older run, so show the end of `State.Error` from `docker inspect`, with the full text on click. Exit codes 0, 130, 137, 143 and 255 read "Stopped", not failed: that is how finished jobs, stopped containers and a Docker shutdown look.
- **State is never color alone.** Use a shape and a word too.
- **One visible action per row**, Start or Stop. The rest goes in ⋯.
- **Ports are links** that open in T3 Code's browser tab.
- **Add to chat** puts the service name, state, error and last log lines in the composer. The user reads it before sending, because logs can hold secrets. This is what a separate Docker app can't do.

Empty states: Docker not installed, Docker not running (with Retry), no containers but a Compose file (with Up), and no terminal permission.

## Actions

| Action | Runs | Asks first |
| --- | --- | --- |
| Start | `docker start` | No |
| Stop, Restart | `docker stop`, `docker restart` | No for one service, yes for a whole stack |
| Logs | `docker logs -f --tail 200` in a terminal tab | No |
| Open shell | `docker exec -it … sh` in a terminal tab | No |
| Up, Rebuild | `docker compose up -d`, with `--build <service>` | No |
| Down | `docker compose down` | Yes: it deletes the containers and their network, and keeps named volumes |

**Built: Start all, Restart all, Stop all.** These run `docker compose -p <project> start|restart|stop` from `/`. Compose works from the containers' labels, so no Compose file is needed, and running from `/` keeps it from reading another one. If one service can't start, Compose gives up on the rest, so Start all then tries each service that was left out by itself.

**Built: sections.** Containers, Volumes, Images, Builds and Networks, each read only while it is open, because volume sizes take about 2 seconds and a long build history took 8. Everything is sorted into This workspace, Elsewhere and Unused. A stopped container still counts as using its volumes and images.

**Deleting stays inside its section.** Deleting containers keeps volumes, images and networks. Delete all removes exactly the items the dialog listed, never `docker prune`, which would also take whatever became unused in the meantime. Things in use have no delete button, and Docker refuses them anyway.

**Built: Compose up.** The footer button opens a picker with every `*compose*.y(a)ml` up to five folders deep, except examples. It preselects the files this workspace's containers came from, else the last choice for the project, else the standard root file with its override. Otherwise nothing is selected: it never guesses. Before running, `docker compose config` checks the files; only the project name and ports are read, because the rest has passwords in it. It warns when the project name belongs to another worktree's containers and when a port is taken. The command is shown and runs in a visible terminal tab.

**Look.** Compare screenshots with T3 Code's own tabs, not only class names: `scripts/scenarios/linked-items-unlink-keeps-scroll.e2e.ts` renders the Linked items tab, and `docs/internals/10_web-ui.md` has the written rules. What made the first versions look off: two-line rows that repeated "Stopped", medium weight everywhere, an empty right side, no main action in the footer, and no right-click menu. Containers are now one line, details sit on the right and give way to actions on hover, and words appear only for states that need reading.

Left out on purpose: images, volumes, networks, registries, prune, `down --volumes`, and Remove for a single container.

## What other tools do

| Tool | Take | Skip |
| --- | --- | --- |
| [Docker Desktop](https://docs.docker.com/desktop/use-desktop/container/) | Compose groups that expand, actions on a service or the whole stack, ports that open in a browser | The wide table and bulk checkboxes, too much for a side panel |
| [VS Code Container Tools](https://code.visualstudio.com/docs/containers/overview) | Lives beside the code, with actions in a menu | Its explorer for images, registries, networks and volumes |
| [lazydocker](https://github.com/jesseduffield/lazydocker/blob/master/docs/keybindings/Keybindings_en.md) | Service and project actions kept apart, open in browser | Single-key stop and remove, easy to hit by mistake |
| [Dozzle](https://dozzle.dev/guide/actions) | Logs first, actions in a menu [to avoid accidental clicks](https://github.com/amir20/dozzle/discussions/4055) | Asking before every stop |

Dozzle recently [started asking before a single stop or restart](https://github.com/amir20/dozzle/pull/5802). This design doesn't, because a local dev container starts again in one click. Worth revisiting for remote machines.

## The hard part: reading Docker from a frontend

A Facelift patch only changes the web app. T3 Code's server has no Docker call and no general "run this command" call. The terminal is the only way found to run `docker`.

- **Actions, logs and shell** fit well. Project scripts already work by opening a terminal and typing the command.
- **The container list** needs a helper terminal whose output the patch parses. T3 Code adds every terminal the server lists to the thread's terminal drawer, and may reuse one for the user, so the patch must filter the helper out of both. Other windows and phones without the patch would still show it.
- **Refresh** when the tab opens, after each action, and every 5 seconds while the tab is visible. `docker ps -a --format json` took 0.12 s here. The details row uses the last result, so it must not start a helper by itself.
- **Quote every name and path** taken from Docker before it goes into a shell command.
- The terminal runs on the thread's machine, so remote threads show that machine's containers.

A small Docker call in T3 Code's server would be cleaner, but that is an upstream change.

## Helper terminal test

Tested on 2026-12-25 with T3 Code's own end-to-end harness: real server, websocket client and browser, against 47 real containers.

**It is reliable on macOS if the patch follows these rules:**

1. Open it with `env: { T3CODE_TERMINAL_SHELL: "/bin/sh", HISTFILE: "/dev/null", PS1: "<marker>" }`. This skips the user's shell setup.
   **Never leave out `HISTFILE`.** Without it, every refresh is written to the user's `~/.bash_history` and pushes out their own commands.
2. Wait for the prompt marker before typing. Typing at once lost 9 of 232 runs: the shell quit without running anything. The cause wasn't found, so also retry once if the shell exits without an end marker.
3. Keep one helper open while the tab is visible, and close it with `deleteHistory: true`.
4. Print a start and an end marker around the output, with the exit code in the end marker. Build them with `printf '%s%s'` so the echoed command doesn't match. Use no spaces in marker ids.
5. Split lines on `\r*\n`: macOS sometimes sends `\r\r\n` when output is heavy.
6. In `docker inspect` templates use `.ID`, not `.Id`. With `.Id`, Docker fails for every container without a health check.
7. Give the terminal id a fixed prefix and drop it in `terminalMetadataIndex` in `apps/web/src/state/terminalSessions.ts`. That one filter hides it from the drawer and the sidebar.

| Check | Result |
| --- | --- |
| New helper per refresh, waiting for the prompt | 800 of 800, about 0.3 s for the container list |
| One helper kept open (sh, zsh, bash 3 and 5, fish) | 200 of 200, about 0.2 s with sh |
| 3.7 MB of output | Complete, apart from the extra `\r` |
| Docker engine down, Docker missing | Exit codes 1 and 127, with a readable message |
| Command that hangs | Gone after closing the terminal |
| Drawer and sidebar | Helper shows without the filter, hidden with it |

Not tested: Linux and Windows machines, the installed app, and losing the connection in the middle of a refresh. Reconnecting only replays the last 512 KB, so refresh again instead of reading old output.

## Build order

1. ~~Prove the helper terminal.~~ Done, see above.
2. ~~The tab with the list, states, ports, Start, Stop, Restart, Logs and Open shell.~~ Done.
3. Up, Rebuild and Down.
4. ~~Add to chat, and the details row.~~ Done. The row shows the tab's last result, so it is missing until the tab has been opened, and its tooltip says how old the result is.

Most of the patch would be new files. It also has to touch `rightPanelStore.ts`, `RightPanelTabs.tsx`, `ChatView.tsx` and the terminal lists, so it will need fixing after T3 Code updates more often than the current patches.
