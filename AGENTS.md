# PoE2 wiki

## Replies

Reply in Traditional Chinese using conversational Cantonese, even when the user writes in English. Keep PoE2 terms in English exactly as shown in game, including Skills, Supports, Passives, Items, stats and mechanics. Mix English terms into Chinese explanations.

## Freehand MCP

Freehand does not read `.codex/config.toml`. From the repo root, use the local Freehand MCP config:

```sh
FREEHAND_HOME="$PWD/.freehand" freehand mcp tools poe2brain
FREEHAND_HOME="$PWD/.freehand" freehand mcp call poe2brain poe2_status '{}'
```

Set `FREEHAND_HOME` only for MCP commands so Freehand keeps using your normal model sign-in. If a tool is not listed directly, check `poe2_module` for its schema and call it through that tool.

## Character imports

- For character reviews, inspect the existing poe2brain `main` slot first. Treat it as a snapshot. Verify the character when identifiable, Level, Class and Ascendancy against the user's latest details. File modification time only tells you when the slot was written.
- For a personal poe.ninja profile, prefer a fresh PoB code exported from the character page or a current local PoB2 XML. Direct URL imports can work. Preview with `poe2_ninja_character(force_refresh=true, load_into_pob=false)` and check `source_kind`, notes and Level before replacing a slot. A live lookup returning 404 can silently fall back to `poeninja_archived_corpus` even after refresh. Treat that result as historical and request a fresh export if needed.

## Build reviews

- Run `poe2_pob_audit` with `full=true` and the user's actual skill group. Confirm the active Weapon Set. Reconcile Spirit, Resistances and other disputed stats with in-game values before recommending changes. Check quest rewards, active reservations, equipped Item modifiers and unparsed effects. Use the user's confirmed totals and label any remaining PoB estimates. For example, an unchecked King in the Mists reward can leave PoB short by 30 Spirit.
- For Passive Tree allocations and proposed paths, match the active Spec's tree version and Weapon Set. Resolve each `isSwitchable` node as PoB2 does in `Classes/PassiveSpec.lua` using `options[className]`, then `options[ascendClassName]`, then the base node. Check overrides and report the resolved name and stats. Verify allocation separately from reachability. On tree 1.0, node 41210 is Armed to the Teeth for Duelist and Ricochet for Mercenary.
