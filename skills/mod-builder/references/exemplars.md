# Exemplars: which mod to read before building

Picked by fit to the job, then craft (tests, theme keys, no painted backgrounds), then stars. Stars as of 2026-12-23; a mod inside a big repo inherits that repo's stars. Two low-star mods stay because they are the cleanest example of a technique nothing better-starred shows. Test counts are from October except for the mods added in December, which were picked by reading, not running. Mods written before 2.1.323 may still nest `await next(e)` in the band; don't copy that. Read from a scratch clone:
`git clone --depth 1 --filter=blob:none --sparse https://github.com/<repo>.git /tmp/x && git -C /tmp/x sparse-checkout set <path>`

## First-party (the native register; read one before any UI work)
| Mod | Repo / path | ★ | Read it for |
|---|---|---|---|
| next-steps | anthropics/claude-plugins-community `next-steps/` | 5.0k | The whole band idiom in one file: hide when idle, dim label, plain hotkey buttons, `$.model.fork`, cleaning model text, `$.prompt.fill/suggest` |
| token-weather, blast-radius, replay-theater | anthropics/claude-code-playground `claude-code/mods/` | 1.8k | Band from state; holding a tool call with a Proceed/Cancel pane; recording and replaying edits; pane → band when narrow |
| diff | anthropics/claude-code `mods/diff` | 160k | Pane craft (bold name cut from the start, dim asides, flexGrow spacer, theme keys, no hex), a deep test suite, files by noun |
| easel | anthropics/claude-code `mods/easel` | 160k | Charts drawn in the transcript |
| theme-examples | anthropics/claude-plugins-official `plugins/theme-examples` | 50k | Themes: colours, backdrops, `Shader`, sound |
| agents-md, sec-default, telemetry | anthropics/claude-code `mods/` | 160k | Behaviour-only mods: instructions, policy, the `engine.create` fold |

## By shape
| Shape | Mod | Repo / path | ★ · tests | Read it for |
|---|---|---|---|---|
| Animated band (Client) | mindful-claude | halluton/Mindful-Claude | 111 · 3 | Smallest complete `Client`: own frame clock, `surface.post` driving the spinner, keyed per turn |
| Games above the prompt | cc-arcade | sezaakgun/cc-arcade (also in davila7/claude-code-templates) | 50 · 6 | Client games paused on `turn.complete`, input via Client presses |
| Tool row drawing | secrets-veil, lesson-cards | yonatangross/orchestkit `mods/` | 324 | Masking in `ToolResult`; cards on `ToolUse` |
| File tree pane | claude-code-filetree | data-goblin/claude-code-filetree | 578 · 6 | A pane that works in terminal and desktop with no hex or backgrounds |
| Drawn map | lot-map | alexeyw/lot-map | 1.3k · 5 | A drawing with a proper terminal fallback |
| Transcript restyling | prismantis | NahumLitvin/prismantis | 586 · 22 | Messages and tool rows redrawn, heavily tested |
| Agents tree pane | agent-flow | davila7/claude-code-templates `cli-tool/components/mods/ui/agent-flow` | 35k host · 1 | Subagent tree beside the transcript |
| Pane dashboard | linear-tickets, vercel-deploys | davila7/claude-code-templates `cli-tool/components/mods/integrations/` | 35k host · 1 | Small, clean list panes over an outside service (no hex, no backgrounds) |
| Multi-agent pane | claude-council | hex/claude-council | 1.0k · 14 | Band + pane with Input, Select, Markdown answers from several CLIs (ignore its painted backgrounds) |
| Pane with Input/Code | hope | saadshahd/moo.md `hope/` | 39 · 1 | Compact pane with Input, Code and Buttons; same repo `hunch` restyles messages with a Client + Markdown |
| Context hygiene, Raster | contextsaver, compact-adviser | AlmogBaku/ContextSaver; kunchenguid/compact-adviser `packages/claude-mod` | 28 / 237 · 109 / 3 | The deepest test suite in the ecosystem; Raster in a pane; advising `/compact` |
| Transcript rail | prompt-rail | oikon48/prompt-rail | 85 · 1 | A rail of the session's prompts with hover, across seven render components |
| Browser in a pane | terminal-browser | zenbu-labs/terminal-browser `claude-code-plugin` | 5.5k · 0 | Client + Image streaming a real browser |
| Behaviour (no UI) | fast-jev-compaction, shunt, cache-tax | tamaratran/fast-jev-compaction; pleaseai/shunt; karanb192/cache-tax | 8.1k / 279 / 532 | Compaction replacement, per-agent model routing proxy, cache keep-warm with cost preview |
| Desktop metric band (low ★, kept) | wavy-usage | BatuhanCakmakk/wavy-usage | 5 · 6 | One of only two mods that drew Svg in the October scan: 36-44px rings, dim label over bold value, SMIL with byte-stable sources, terminal text fallback |
| Terminal meter band (low ★, kept) | context-view | kongyo2/context-view | 2 · 55 | Meters drawn like Claude Code's own: theme keys (`permission/warning/error`), `█░` glyphs, tiny files by noun, heavy tests |

## Ecosystem habits (224 UI mods, early October 2026)
A snapshot, not re-measured: the list had passed 9,800 mods by mid-December. Surfaces: Pane 139, AbovePrompt 96, PromptHint 14, AssistantMessage 13. Elements beyond Box/Text: Button 146, Client 37, Input 35, Raster 21, Select 15, Link 12, Svg 2. Only 14 use theme keys alone; 60 use raw hex and 47 paint backgrounds. Find newer mods in [awesome-claude-code-mods](https://github.com/karanb192/awesome-claude-code-mods).
