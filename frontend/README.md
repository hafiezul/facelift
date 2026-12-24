# Custom frontend

T3 Code's own interface with small patches applied. There is one build, and it includes every patch. Each patch is one feature, so removing a feature means deleting its file and building again.

| Patch | What it does |
| --- | --- |
| [`01-context-breakdown`](./patches/01-context-breakdown.patch) | Shows cached input (with its share of all input), new input and output under **Context** in the thread details card. A cache miss reads `0 (0%)`. "New input" includes tokens written to the cache. |
| [`02-slack-layout`](./patches/02-slack-layout.patch) | Rearranges T3 Code like Slack while the [Slack theme](../themes/slack.json) is selected. Other themes keep the normal layout. |
| [`03-slack-navigation-bar`](./patches/03-slack-navigation-bar.patch) | Adds Slack's column of page icons to the left of the threads. |
| [`04-slack-new-messages-line`](./patches/04-slack-new-messages-line.patch) | Marks where you stopped reading with a red **New** line. |
| [`05-slack-working-badge`](./patches/05-slack-working-badge.patch) | Shows who is working above the message box, with **Stop**. |

Patches 03 to 05 also only show with the Slack theme. You can remove any of them on its own, but they need `02-slack-layout`.

## Theme layouts

A layout switches on with its theme, so there is nothing extra to turn on. It finds the theme by name, so keep the Slack theme named **Slack**.

The Slack layout changes:

- **Sidebar:** threads are one-line `#` channels under collapsible project headings, bold while unread. Details a row leaves out, such as the branch, are in its hover card.
- **Top bar:** `# thread title` first, then the project.
- **Messages:** one column on the left with an avatar, name and time, and a line for each new day. With a mouse, the message under the pointer lights up and its actions float at its top right.
- **Navigation bar:** Home, PRs, Issues, Workflows, Usage and Settings. Pages you have hidden or that are not available stay out. It replaces the page icons at the bottom of the sidebar, and hides with the sidebar.
- **New line:** sits above the first message that arrived while the thread was closed or T3 Code was in the background. It stays until you next come back to something new or reopen the thread.
- **Working badge:** says "Claude is working…" while the agent runs. Point at it to get **Stop**; on a touch screen **Stop** always shows.
- **Message box:** says `Message #thread-title` when T3 Code has no suggested prompt to show.

Your own sidebar row layout is not used while the Slack layout is on. It comes back when you pick another theme.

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
