# Capy desktop — thread-page wallpaper patch

Local, reversible patch for **Capy desktop 0.14.1** (Windows). It makes Capy's
configured wallpaper (Settings → Appearance → "Dashboard background") show
behind the main thread panel too, not only on the home screen.

> Upstream caveat: this edits the installed renderer bundle. A Capy app update
> overwrites the patch, and the wallpaper is baked into the generated CSS, so a
> wallpaper change needs a rebuild.

## Why

- Capy renders its wallpaper through `HomeFabric` (`home-background-*.js`) and
  the fabric host (`Swt` in the main bundle). The host is only mounted by
  `HomePage` (`new-*.js`), so thread routes (`/thread/...`) never render the
  wallpaper — the setting is labelled "Dashboard background" for that reason.
- Separately, a custom theme that stores its own `background` overrides the
  appearance-level background; changing the background in Settings while such
  a theme is selected looks like it "didn't take effect".

## What the patch does

1. Adds `assets/capy-wallpaper.css` to the renderer: the wallpaper is embedded
   as a `data:` URL and painted on the main panel selector
   `div.overflow-clip.bg-panel`, with a top-to-bottom panel-coloured gradient
   for text contrast. The sidebar keeps its own background.
2. Adds one `<link>` to `_shell.html`:

   ```html
   <link rel="stylesheet" href="/assets/capy-wallpaper.css"/>
   ```

Other pages that use the same panel (issues, pulls, settings, …) pick up the
background as well.

## Files

| File | Purpose |
| --- | --- |
| `capy-wallpaper.template.css` | The CSS rules with a `__WALLPAPER_DATA_URL__` placeholder |
| `build-css.mjs` | Reads a wallpaper image and produces `capy-wallpaper.css` |
| `apply.ps1` | Backs up `_shell.html`, copies the CSS, injects the `<link>` |
| `revert.ps1` | Restores `_shell.html` and removes the CSS |

## Usage (Windows, PowerShell)

```powershell
# 1. Build the stylesheet from your own wallpaper image (png / webp / jpg / gif)
node build-css.mjs "C:\path\to\wallpaper.webp"

# 2. Patch the installed Capy app (creates _shell.html.bak-capy-wallpaper)
powershell -ExecutionPolicy Bypass -File .\apply.ps1

# 3. Restart Capy
```

To roll back:

```powershell
powershell -ExecutionPolicy Bypass -File .\revert.ps1
```

The scripts default to `%LOCALAPPDATA%\Programs\Capy\resources\renderer`; pass
`-RendererDir` if Capy is installed elsewhere.

## Screenshots

Native dashboard background (works out of the box):

![Native dashboard background](docs/native-dashboard-wallpaper.jpg)

Before the patch — thread page has no wallpaper:

![Thread page before patch](docs/before-thread-no-wallpaper.jpg)

After the patch — same wallpaper behind the thread panel:

![Thread page after patch](docs/after-thread-with-wallpaper.jpg)

## Verification

- Before: opening a thread shows a solid dark panel even with a wallpaper set.
- After: the wallpaper renders behind the thread panel; sidebar unchanged;
  survives a reload and a full app restart.
- Tested on Capy desktop 0.14.1, Windows 11 (Electron 45.3.3).

## Notes

- The wallpaper image is not included in this repository; supply your own.
- The generated `capy-wallpaper.css` contains your wallpaper as base64, so
  treat it as your own asset (consider `.gitignore` if you generate it here).
- This is a local workaround, not an upstream fix. The underlying request
  (show wallpapers on thread pages natively) was sent to the Capy team.
