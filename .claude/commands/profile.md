---
description: Apply a plan profile (context, models, effort, advisor) to settings.json and the fish env block
argument-hint: "<pro|max5|max20|vip> [--dry-run]"
---

Apply one plan profile to this repo's config. The profile is the first word of
the arguments: `$ARGUMENTS`

If it is missing or not one of `pro`, `max5`, `max20`, `vip` (`ultra` is an
alias of `max20`), show the table below, say which profile the config
currently matches, if any, and stop without editing.

## Profiles

| Profile | Plan             | Context  | Main model         | Subagent model       | Advisor   |
| ------- | ---------------- | -------- | ------------------ | -------------------- | --------- |
| `pro`   | Pro              | `econom` | Opus 5.5, `medium` | Haiku 5.5, `xhigh`   | off       |
| `max5`  | Max 5x           | `smart`  | Opus 5.5, `medium` | Sonnet 5.5, `medium` | Fable 5.2 |
| `max20` | Max 20x or Ultra | `smart`  | Opus 5.5, `high`   | Sonnet 5.5, `high`   | off       |
| `vip`   | No usage concern | `max`    | Fable 5.2, `high`  | Sonnet 5.5, `high`   | off       |

Context presets:

| Preset   | `CLAUDE_CODE_AUTO_COMPACT_WINDOW` | `CLAUDE_CODE_IDLE_COMPACT_MIN_TOKENS` |
| -------- | --------------------------------- | ------------------------------------- |
| `econom` | `272000`                          | `128000`                              |
| `smart`  | `400000`                          | `160000`                              |
| `max`    | `1000000`                         | `200000`                              |

## What to set

Edit `.claude/settings.json` and `.config/fish/conf.d/claude-code.fish`
together and keep them in agreement. Env values in `settings.json` are
strings.

1. **Context** (both files)
   - `CLAUDE_CODE_AUTO_COMPACT_WINDOW` and
     `CLAUDE_CODE_IDLE_COMPACT_MIN_TOKENS` from the preset.
2. **Main model** (`settings.json` only)
   - Opus 5.5: `model` → `"opus"`, and
     `modelSettings["claude-opus-5-5"].effortLevel` → the profile's level
   - Fable 5.2: `model` → `"fable"`, and
     `modelSettings["claude-fable-5-2"].effortLevel` → the profile's level.
     Check that the `fable` alias resolves to Fable 5.2 on the installed
     version; if it resolves to something else, set `model` to
     `"claude-fable-5-2"` and say so.
   - Leave the other `modelSettings` entries and `effortLevel` alone. In
     particular, do not reset the entry of the model the profile is moving
     away from.
3. **Subagent model** (both files)
   - `CLAUDE_CODE_SUBAGENT_MODEL` → `haiku` or `sonnet`
   - `CLAUDE_CODE_SUBAGENT_EFFORT` → the profile's level
   - `CLAUDE_CODE_SUBAGENT_MODEL_FORCE` stays `1`.
4. **Advisor**
   - Off: follow `.claude/commands/disable-advisor.md`.
   - Fable 5.2: follow `.claude/commands/enable-advisor.md`, and set
     `advisorModel` to `"fable"`, with the same alias check as above.

Rules:

- With `--dry-run`, list every change as `key: old → new` and edit nothing.
- Change values in place. Do not reorder keys or touch anything else, apart
  from what the advisor commands require.
- If a value is already correct, leave it and say so.
- Update the "Current profile" line in `docs/costs.md`, and any value in
  `docs/context.md`, `docs/models.md`, `docs/subagent.md` and `docs/costs.md`
  that the profile changed.

Validate and report the actual output:

- `python3 -m json.tool .claude/settings.json > /dev/null`
- `fish -n .config/fish/conf.d/claude-code.fish`
- `git status --short`

Finish with a table of what changed, and tell the user that it applies to new
sessions only. Do not commit unless asked.
