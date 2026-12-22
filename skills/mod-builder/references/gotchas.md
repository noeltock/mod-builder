# Gotchas

Each one cost a round of screenshots or a broken session.

## Animated SVG on the desktop
Observed on 2.1.287/288 and not re-tested since; the 2.1.354 docs neither confirm nor contradict most of it.

| Symptom | Cause | Fix |
|---|---|---|
| Animated bar is a white box | An `isInteractive` Svg draws in a sandboxed frame; Chromium paints it white when its colour scheme differs from the app's | `<style>:root{color-scheme:light dark}</style>` first in the SVG. Reproduce with `scripts/svg-check.sh` |
| No animation at all | `isInteractive` missing, so the Svg is a static image | Add `isInteractive` |
| Animation blanks, restarts or strobes | **Any redraw of the band reloads an `isInteractive` Svg, even with a byte-identical source.** A ticking countdown, a polled status or a live label inside the SVG each trigger it | No redraws while it animates. Schedule label changes and countdowns inside the SVG with SMIL (`<animate attributeName="opacity" begin="Ns">`); put live detail in Text; redraw only at phase boundaries |
| Bar jumps back to the start though the mod requested no redraw | The desktop redraws the band itself (layout, prop changes) and the SMIL clock restarts at zero | Build timed SVGs resumed: shift each `begin` back by the elapsed time (a negative begin plays as if started in the past) |
| Resumed SVG shows two labels at once | Chrome drops a SMIL interval that ended before load, `fill="freeze"` included | Clamp a finished animation to end 10 ms after load (`begin = 0.01 - dur`) |
| A footer Svg silently doesn't draw | An empty `alt` drops it | Give every Svg a real `alt` |
| Headless screenshots show SMIL frozen at the start | `--virtual-time-budget` doesn't advance non-repeating SMIL | Capture in real time with a browser automation tool (open, wait, screenshot) |

## Layout and text
| Symptom | Cause | Fix |
|---|---|---|
| Mod looks "injected" | Painted `backgroundColor`, hex text, emoji, the mod's name as a label | Theme keys + `dimColor`/`weight`, no backgrounds, no name ([design.md](design.md)) |
| Band's top is cut off; updates look like full refreshes | A tree taller than `maxRows` scrolls inside `scroll.bodyRows`, and desktop Svg rows sit taller than text rows | Fit under `min(maxRows, scroll.bodyRows) - 1`, count an Svg row as more than one, "+N more" for the rest |
| A link shows as plain text | A blank or refused `href`. The terminal keeps http links; outside it only https is safe to rely on. (Older builds refused the whole tree instead) | Use https links; fall back to Text on purpose, not by accident |
| Your row vanishes | Its tree doesn't validate (an element or prop this surface or build lacks), so that hook is skipped alone. If it throws while the terminal draws it, the whole band empties | Read the reason: `<plugin>: ui.render hook skipped: …` in the transcript while hot-reloading, else `claude --debug`. Give a hook that uses newer props a `.catch` that draws without them |
| Escape codes or newlines break a terminal row | Third-party text (PR titles, API fields) drawn as-is | Clean every outside string: C0, DEL and C1 controls to a space, collapse whitespace |
| A `[-]` overlaps the end of the terminal band | Fixed in 2.1.289 | Size to `e.props.bodyColumns`, which already leaves room for it; remove any `paddingRight={4}` workaround |
| A `▾`/`▴` Button shows as `[-]` in the terminal | The terminal can't draw that glyph as a label | Words in the terminal (`more`/`less`), glyphs on desktop |
| A `v:[-]` hint line appears above the band | A band Button with a `hotkey` | No hotkey on band toggles |
| Labels flash faster than a few per second | Fast events (hundreds per second) mapped straight to labels | Fold fast phases into one calm label; change visible text at most a couple of times a second |
| Row duplicated or stale error rows | Showing every run | Latest run per key; hide failures older than the retry window |
| Band shows a run from another host for the same path | Matching history by path across hosts | Match exact URLs; treat paths only as candidates |
| Toast reads "mymod: mymod: …" | The engine prefixes the mod name, except with `place: 'bar'` | Don't prefix toasts |
| "A hook blocked your prompt" notice | Any swallowed prompt (`{ drop }` or answering without `next`) | Use a slash command; if a word trigger stays, give the drop a reason |

## Lifecycle
| Symptom | Cause | Fix |
|---|---|---|
| Mod doesn't load, or `claude plugin test` says hooks modules are turned off | Usually an old build: stale saved settings caused this until 2.1.290. Otherwise an event name this build doesn't know (it refuses the whole module), or an organisation policy that turns mods off | Update, then check with `claude -p ok --debug` → "hooks module <name> loaded" |
| Mod does nothing in the desktop app | WSL sessions load no plugins, and SSH sessions don't load ones installed on your own machine | Use a local session; `/status` shows which Claude Code version the app runs |
| Drawing flashes, or a hook is skipped under load | Slow work inside `ui.render`. Mod code runs without a JIT since 2.1.339, and a hook over its time budget is skipped | Do the work in another event, keep the result in `$.state`, only read it while drawing |
| A poller runs in `claude -p`, or draws nothing on desktop | The desktop also starts with `isInteractive: false` and attaches later | Start background work when `e.isInteractive` or on `session.attach`, behind a run-once flag (the field is `isInteractive`, not `interactive`) |
| Desktop shows old code | A desktop session watches a dev folder only when told to | In the `env` block of `~/.claude/settings.json` (ask the user first): `CLAUDE_CODE_PLUGIN_DIRS=<absolute path>` and `CLAUDE_CODE_PLUGIN_DIR_WATCH=1`, then a new session. Documented in 2.1.354, not tried here; a new session after each edit still works |
| Dev-server detection picks the wrong port | Claude Code and headless browsers also listen from the project folder | Skip browser processes by command line, probe each candidate with `curl --max-time 2` for `text/html` 2xx/3xx, prefer preview/start/serve processes |
| A slash command treats a word as a URL (`https://pricing`) | Bare words parsed as hosts | Only `x.y`, `host:port` or dev hosts are URLs; words are hints |

## Tests
| Symptom | Cause | Fix |
|---|---|---|
| How to assert a hidden state | `next(e)` in `ui.render` now answers a stand-in for the engine's drawing (older kits threw "no implementation") | `expect(await ui.keepsBeneath()).toBe(true)`; drop any `.catch(() => null)` around `next(e)` |
| `findAll({ type: 'Progress' })` finds nothing | The kit shows `Progress` as Box and Text on terminal, desktop and VS Code, and as `Progress` only on mobile | Find it by its label text |
| An exact-tree assertion fails after updating | Roots carry `part: { plugin }` since 2.1.299 | Include it, or assert on what's inside |
| Hook throws in collapsed view only | Reaching into an element's `props.children` | Build rows as data, draw with one function |
| "no implementation for fs.write" (or `process.run`, `command.register`…) | Nothing real sits under a test, so every `$` call the mod makes needs a stand-in | `mock.env`, `mock.store`, `mock.clock`, or a stub: `on('process.run', () => ({ value: { exitCode: 0, stdout: '', stderr: '' } }))` |
| Svg has no `key` in tests | Desktop, VS Code and mobile drop `key` on Svg | Find it by content (`findAll({ type: 'Svg' })` + source match) |
| "no implementation for tool.call" | Same cause | `on('tool.call', () => ({ result: {} }))` |
| Asserting `module: './x.tsx'` gets `hooks/x.tsx` | Client module paths resolve relative to the plugin | `toContain('x.tsx')` |

## Verification habits
- Drive a real terminal: `tmux new-session -d -s t -x 170 -y 45 -c <project> "claude --session-id $(uuidgen)"`, `tmux send-keys -t t "/cmd" Enter`, `tmux capture-pane -t t -p`. Wait on the captured text, not a fixed sleep.
- After a visual change, ask for a screenshot from a **new** session.
- For a visual bug, find the mechanism (frame reload, sandbox, width source), not a cosmetic patch, then add a test that fails without the fix.
