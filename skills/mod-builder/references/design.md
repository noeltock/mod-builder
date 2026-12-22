# Designing a mod that looks native

Counts below are out of 224 UI-drawing mods scanned in October 2026, alongside Anthropic's first-party mods.

## What native looks like
Anthropic's own (`diff`, `next-steps`, Token Weather, Blast Radius, Replay Theater) share one register:
- **Text is the app's.** No custom fonts. `weight="semibold"` for the thing (a file name, a value; `bold` still works but is deprecated), `dimColor` for everything around it (labels, asides, ages, hints). `dimColor` appears in 191/224 UI mods; it is the main tool.
- **Colour comes from the theme**, by key: `success`, `warning`, `error`, `inactive`, `permission`, `claude`, `subtle`, `suggestion`, `text`. Raw hex in Text is how mods end up looking pasted in (60/224 do it; none of the first-party ones do).
- **No painted backgrounds or borders in a band or pane.** The band and pane are already containers. A `Box backgroundColor` reads as a box inside a box (47/224 do it; the polished ones don't). One exception: on mobile, a border or background on the Box holding a `ToolUse` row is how you ask for a card, worth it for a chart or report people should see without a tap.
- **Your row only.** Since 2.1.323 `AbovePrompt` is asked once per mod: return your own row, or `next(e)` to draw nothing. Other mods' rows are stacked for you (`AbovePromptList` orders or hides them), so don't nest `await next(e)` in the band. Rows share one height limit, so stay short. Everywhere else (`SessionMode`, `ToolUse`, messages) there is one drawing: keep `await next(e)` in your tree or you erase what was there.
- **Quiet controls.** `Button plain` (often `dimColor`), with `hotkey` digits for choices ("1/2/3, 0 dismiss" in next-steps). Two mods claiming one hotkey means it presses neither, so every action needs a clickable label too. The row's name is the link; no separate "Open" column.
- **No product name on screen.** Not the mod's own name, not "Scores are…". Column headers or nothing.
- **No toasts.** Changes show in the row: a mark changes colour, a count changes, "as of 14:02" goes dim. If the user names an event worth one, `$.ui.toast(text, { place: 'bar' })` (2.1.333+) is the quiet form, one line by the prompt with no mod name; `$.ui.notify` (2.1.295+) is a native notification for when they're away.
- **Appear only when there is something to say.** next-steps hides while Claude works and when it has nothing; a survey (`e.props.hasSurvey`) always wins the band.

## Placement
Choose per mod; several can combine (a glance below that opens detail above).
- **Under the prompt (`SessionMode`):** a glance. A few marks and a count in microcopy (`● ● ○ 5 need you`), drawn after `await next(e)` so the model/effort controls keep their place. The count can be the toggle on desktop; the terminal footer isn't clickable, so pair it with a slash command.
- **Status bar above the prompt (`AbovePrompt`, always on):** one compact row of the numbers that matter while working in that context. Fine to leave up permanently when it's scoped to the right sessions and stays one row.
- **Detail above the prompt (`AbovePrompt`, on request):** a table or list opened by a toggle or command, growing upward; the transcript must not jump.
- **Beside the prompt (`BesidePrompt`, 2.1.331+):** a very small meter or status glyph to the right of the input, in the terminal's fullscreen layout and the desktop Code tab. `Box`, `Text` and `Client` only (plus `Image` in the terminal), so nothing to press. Keep its width steady, return `next(e)` when `e.props.maxColumns` is too small, and don't make it the only place the information lives.
- **`Pane`:** only when the content needs scrolling, inputs or more than a band's rows. Branch on `e.props.placement`: `dock` and `inline` get the full view, `widget` (a minimised pane on desktop, where clicks may not land) gets a glance, `full` (2.1.334+) is the whole window and only when the user asked for it. Treat anything else as `dock`.
- **Right-click menu (`ContextMenu`, desktop):** an action on a message, link, selection or code block with no footprint on screen. Return a `Button` or `Link` per row, `next(e)` when nothing applies, and give terminal users a slash command for the same thing.
- **A row of your own in the transcript (`$.ui.place`, drawn at `Placed`, terminal, 2.1.314+):** display only; Claude never reads it and `--resume` doesn't restore it. Check `isPlaced`.
- **Avoid:** a painted card with its own background, and anything that hides or replaces the engine's own controls.

### Every site
Where the [official docs](https://code.claude.com/docs/en/plugins/mods/reference#render-sites) list a site, this follows them; the rest come from the 2.1.354 types. New since 2.1.288 in *italics*.

| Drawn on | Sites |
|---|---|
| Terminal, desktop, VS Code | `UserMessage`, `AssistantMessage`, `ToolUse`, `ToolResult`, `ToolGroup`, `CommandOutput`, `AskUserQuestion`, `AbovePrompt`, `Pane`, `Spinner`, *`AbovePromptList`* |
| Terminal and desktop | `SessionMode`, `PromptHint`, *`BesidePrompt`*, *`BesidePromptList`*, *`CommandRow`* (slash menu) |
| Desktop and mobile | *`Backdrop`* (themes) |
| Desktop only | *`ContextMenu`* |
| Terminal and VS Code's Focus view | *`AgentRow`* |
| Terminal only | *`Placed`*, `ToolProgress`, `TurnDuration`, `InfoNotice`, *`Ask`* (above a permission prompt), *`StatusLine`*, *`Placeholder`*, *`Welcome`*, *`CodeBlock`*, *`Underlay`*, *`UnderlayList`* |

**Mobile is unsettled.** The types say most of these reach mobile, but the docs' table never lists it. Return something sensible for `e.surface === 'mobile'`, and don't promise it until you've seen it.

The band used to be terminal and desktop only. It now reaches VS Code too, so decide what it does there: draw, or `next(e)`.

## No reflow
Every jump is the layout changing under the user: a pill widening with its label, columns resizing as rows arrive, a full redraw when one job finishes.
- Size each column for its largest *possible* value (longest label in the set, widest number, clipped title), known before the first row arrives; never from the data on screen.
- Labels in a changing slot share one length: pick 4-5 character words (`Boot Load Scan Calc Done`) so the pill never resizes.
- Loading rows use the loaded row's cells (dashes or a dim placeholder in the same width).
- A batch of results lands together at its end, after the bar reaches 100% and a beat's pause, not one redraw per item.
- Compare before writing state (`JSON.stringify(next) !== JSON.stringify(prev)`): an unchanged poll must not redraw.
- A failed refresh keeps the last rows, dimmed with their age, rather than clearing to an error and back.

## Text details
- Errors and failures are grey (`dimColor`), never red. Red is for a state the source itself calls bad.
- Links stay in the text colour (underlined), not link blue.
- Short units: `6d ago` → `6d`, `this week` → `wk`. Drop a qualifier once it's implied (show `13 in 7d` once, then bare numbers).
- Numbers right-aligned, groups equidistant, with `tabular` on any number that changes or stacks.
- `size` runs from `caption` to `title`; leave most text at the default. The terminal ignores `size`, `mono` and `tabular`; VS Code does too. All four `Text` props need 2.1.299+.

## Layout
- **Band row:** `Box flexDirection="row" gap={2} alignItems="center"`, content, `<Box flexGrow={1} />`, then the quiet control on the right.
- **Metrics (desktop):** an icon or ring at about twice the text height (36-44px), then a column of dim label over semibold value (wavy-usage). Spread with `gap={2..3}`, not `space-between` over the whole width.
- **Tables:** fixed widths for every numeric column, `columnGap={2}`, right-aligned numbers (`justifyContent="flex-end"`), the name column `flexGrow={1}` with `wrap="truncate-end"` (or `truncate-start` for paths, as diff does), `rowGap={1}` between rows, padding around the block. Every row type (running, queued, done, failed) uses the same columns, so they align.
- **Truncation, not overflow.** Cut from the side that loses least: paths from the start, sentences from the end. Desktop and VS Code may cut at the end whatever you ask for, so shorten a path in code when its tail matters.
- **Wide tables:** `<Box overflowX="scroll">` around one `Text` per row (2.1.326+) keeps rows lined up; desktop and mobile slide sideways, terminal and VS Code cut.
- **Width:** size to `e.props.bodyColumns` (the band's real width; narrower when a pane is docked). Drop columns from the right as it shrinks; don't wrap rows.

## Colour inside drawings (Svg)
An Svg is an isolated image with no theme variables. Use mid tones that read on light and dark (wavy-usage: calm `#1D9E75`, warn `#BA7517`, hot `#E24B4A`, track `#888780` at 0.16-0.3 opacity). A product colour is fine when the mod represents that product (its brand green, say), but only in the drawing, never in the Text.

## Motion
- **One moving thing.** A pill gliding, a ring filling, a dither shimmering. Never redraw the whole row to animate.
- **Smooth means the renderer animates**, not you: SMIL/CSS inside an `isInteractive` Svg, or a `Client` module with its own `surface.every` clock. Hook-driven frames (`$.clock.every` plus `invalidate`) step visibly, and on the desktop any band redraw reloads every animated Svg in it.
- **Respect the viewer.** In a `Client`, hold a still frame when `surface.isMotionReduced` and skip ticks when `surface.isWindowFocused` is false; timers keep running either way.
- **Progress honesty:** estimate from history (median of recent durations), creep to about 95%, snap to done when the real result lands.
- **Respect the shape of states:** queued (dim text in the bar's column) → running (the bar) → done (the result row in the same place) → failed (dim `✕ short cause`, never red text; full message in a log).

## Terminal vs desktop
- Terminal draws whole character cells: no rounded corners, no sub-cell detail except through glyphs (quadrant blocks `▘▝▀▖▌▞▛▗▚▐▜▄▙▟█`, braille, `█░` meters). `Raster` for grids (repaint with `$.ui.blit`), background `0x01000000` (the terminal's own) so it never paints a box.
- Desktop draws real layout plus `Svg` (and `Client`). The polished look lives here; design it first when the user works in the app, then make the terminal a faithful text version.
- Elements per surface: all four have `Box`, `Text`, `Button`, `Input`, `Select`, `Link`, `Code`, `Markdown`, `Progress` and `Image`. Terminal adds `Client` and `Raster` (no `Svg`); desktop adds `Svg`, `Client` and `Shader`; VS Code adds `Svg`; mobile adds `Svg` and `Shader`. `Shader` is for theme backdrops only. Branch on `e.surface`.
- `Image` draws its `alt` in VS Code and mobile. A mobile app may show nothing for `Input` or `Select`, so don't depend on them there.
- VS Code ignores Button hotkeys and `isInteractive`, and labels each drawing with the plugin's name. Visible labels, no hover-only information.

## Themes are a different job
"Make Claude look like X" is `$.theme.set({ colors, backdrop, sound, style })`, not a band with painted boxes. It restyles the desktop and mobile apps (row style and sound are desktop only); the terminal and editors draw none of it. The no-hex, no-background rules above are for what `ui.render` draws, not for themes. Read `look.md` in the `plugin-authoring` skill first, generate colours with its `makeColors` helper, send everything in one `set` from `session.start`, and have the user check light and dark.

## Self-check before showing the user
- Any hex text, painted background, mod name or explanatory sentence? Remove.
- Do loading and loaded rows share columns, and does anything shift when data lands?
- Is colour in exactly one element per row?
- Does it vanish when it has nothing to say, and outside its scope?
- Did you render the SVG and look at it on dark?
