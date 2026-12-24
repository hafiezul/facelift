# t3-cosplay 🎭

> One custom look for T3 Code.

Two parts that go together:

- **[Custom frontend](./frontend):** [T3 Code](https://github.com/pingdotgg/t3code)'s own interface with small patches on top.
- **[Theme](./theme/t3-cosplay.json):** its colors and shapes, in light and dark. The palette starts from Linear's.

<table>
  <tr>
    <th>Light</th>
    <th>Dark</th>
  </tr>
  <tr>
    <td><img src="./theme/light.svg" alt="T3 Cosplay theme, light mode" width="420"></td>
    <td><img src="./theme/dark.svg" alt="T3 Cosplay theme, dark mode" width="420"></td>
  </tr>
</table>

These are mock windows, not real screenshots, and don't show the frontend patches. To redraw them after you change the theme, run `python3 theme/preview.py`.

## Install

1. **Build the custom frontend.** Follow [its guide](./frontend). It needs macOS, git and Vite+, and runs with your T3 Code permissions.
2. **Add the theme.** Download [`t3-cosplay.json`](./theme/t3-cosplay.json). In T3 Code, open **Settings → Themes**, click **Add theme**, then **Choose files** and pick it.

> **Don't copy the theme into `~/.t3/userdata/themes/`.** T3 Code treats themes in that folder as part of the environment, so you can't edit or remove them from Settings, only by deleting the file.

After T3 Code updates, build the frontend again. The theme needs nothing.

## Undo

- **Theme:** click the trash icon on its card in **Settings → Themes**, or switch back to **T3 Code**.
- **Frontend:** **View > Restore Bundled Frontend**.

## Disclaimer

This is a fan-made project. It isn't affiliated with or endorsed by T3 Code or Linear.

## License

MIT
