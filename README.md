# Facelift

> A custom frontend and theme for T3 Code.

Two parts that go together:

- **[Custom frontend](./frontend):** [T3 Code](https://github.com/pingdotgg/t3code)'s own interface with small patches on top.
- **[Theme](./theme/facelift.json):** its colors and shapes, in light and dark.

<table>
  <tr>
    <th>Light</th>
    <th>Dark</th>
  </tr>
  <tr>
    <td><img src="./theme/light.svg" alt="Facelift theme, light mode" width="420"></td>
    <td><img src="./theme/dark.svg" alt="Facelift theme, dark mode" width="420"></td>
  </tr>
</table>

These are mock windows, not real screenshots, and don't show the frontend patches. To redraw them after you change the theme, run `python3 theme/preview.py`.

## What the frontend adds

In the thread details card:

- **Token breakdown:** cached input (with its share of all input), new input and output under **Context**. Click **Context** to hide or show these rows.
- **Prompt cache countdown:** how long until the provider drops its cache. Works for Claude, and for Claude models on Pi when the provider reports a cache lifetime.
- **Usage limits on Pi threads:** your subscription's limits, taken from the matching provider in T3 Code.
- **Hairline usage limits:** replaces the filled limit tiles with thin rows that match **Context**, starts collapsed with `5h · 7d` at a glance (Gemini by default on Antigravity), and groups Antigravity's pools cleanly when expanded.

In and above the message box:

- **Auto-continue on Pi threads:** when a usage limit stops a thread, it continues by itself after the reset. If the reset time isn't known, one click continues every thread that hit the same limit.
- **Compact idle Pi threads:** T3 Code's idle compaction setting for Claude works on Pi too, either when you return or just before the prompt cache expires.

On one **Operations** page, open from any thread with `⌘⇧U` or from the sidebar, which also shows what failed:

- **Overview:** what needs attention across Docker, Kubernetes and CI, and what can't be checked.
- **Docker:** see and control containers on your machine. Start a whole stack, run Compose up, open logs or a shell, and clean up volumes, images, builds and networks.
- **Kubernetes:** see whether Argo CD apps are synced and healthy, why pods fail, and their events and logs. It only reads and needs `kubectl`, not an Argo CD login.
- **CI:** see GitHub Actions and Azure Pipelines runs of your projects, open a failed run at the step that failed, and rerun or cancel runs.
- **Logs and chats:** find text in a log, show only errors, add a failure to any thread, or keep a list or log open beside a chat.
- **Tools for agents:** agents can see your workspace's containers and the cluster you picked, and offer to open these views. The build [sets this up](./frontend/README.md#tools-for-agents).

The [frontend guide](./frontend) has the details and limitations of each.

## Install

1. **Build the custom frontend.** Follow [its guide](./frontend). It needs macOS, git and Vite+, and runs with your T3 Code permissions.
2. **Add the theme.** Download [`facelift.json`](./theme/facelift.json). In T3 Code, open **Settings → Themes**, click **Add theme**, then **Choose files** and pick it.

> **Don't copy the theme into `~/.t3/userdata/themes/`.** T3 Code treats themes in that folder as part of the environment, so you can't edit or remove them from Settings, only by deleting the file.

After T3 Code updates, build the frontend again. The theme needs nothing.

## Undo

- **Theme:** click the trash icon on its card in **Settings → Themes**, or switch back to **T3 Code**.
- **Frontend:** **View > Restore Bundled Frontend**.

## Disclaimer

This is a fan-made project. It isn't affiliated with or endorsed by T3 Code.

## License

MIT
