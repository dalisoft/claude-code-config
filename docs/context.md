# Context: caching, window, compaction

How much conversation Claude Code keeps, when it summarises it, and how long
the prompt cache survives. Config lives in
[`../.claude/settings.json`](../.claude/settings.json).

## Context window

| Key                                                    | Value    | Effect                                                                                      |
| ------------------------------------------------------ | -------- | ------------------------------------------------------------------------------------------- |
| `CLAUDE_CODE_DISABLE_1M_CONTEXT`                       | `0`      | 1M context stays available. Current Opus, Sonnet, Haiku and Fable models use it by default. |
| `CLAUDE_CODE_AUTO_COMPACT_WINDOW`                      | `400000` | Compaction starts around 400K tokens rather than near the model's full window.              |
| `CLAUDE_CODE_DISABLE_UNKNOWN_MODEL_WINDOW_ENFORCEMENT` | `0`      | Unknown model IDs (gateway aliases) are still compacted at the window Claude Code assumes.  |

The window is deliberately lower than the 1M the model allows. Every turn
re-sends the whole conversation, so a session parked at 800K costs roughly
twice a session parked at 400K for the same work, and quality tends to drop
long before the hard limit. 400K is the middle ground after earlier attempts at
200K (compacted too often) and unrestricted 1M (too expensive). See
[costs.md](costs.md#context).

To change it for one session use `/autocompact 500k` or
`claude --autocompact 500k`. The env var wins over both the command and the
`autoCompactWindow` setting, so edit the env var to change it permanently. The
minimum is `100000`.

The window and the idle threshold below are set as a pair by the context
preset of a plan profile (`econom` 272K/128K, `smart` 400K/160K, `max`
1M/200K). This repo
ships `smart`. See [costs.md](costs.md#profiles) and `/profile`.

## Compaction

| Key                                   | Value    | Effect                                                                                    |
| ------------------------------------- | -------- | ----------------------------------------------------------------------------------------- |
| `autoCompactEnabled`                  | `true`   | Compact automatically when context reaches the window above.                              |
| `DISABLE_AUTO_COMPACT`                | `0`      | Not disabled. Setting `1` would also turn off idle compaction.                            |
| `idleCompaction`                      | `true`   | Compact a long conversation you stepped away from, so the next message sends a summary.   |
| `CLAUDE_CODE_IDLE_COMPACT_MIN_TOKENS` | `160000` | Idle compaction applies from 160K tokens (default 200K, floor 100K).                      |
| `precomputeCompactionEnabled`         | `true`   | Summarise in the background before the window fills, so compaction does not block a turn. |
| `showClearContextOnPlanAccept`        | `true`   | Offer to clear context when a plan is accepted.                                           |

Idle compaction pairs with the one-hour cache below: once the cache has
expired, resuming a 300K conversation would re-read all of it at full price,
so a summary is cheaper.

Manual control still works: `/compact <what to keep>` and `/clear` between
unrelated tasks.

## Prompt caching

| Key                                                                | Value | Effect                                                  |
| ------------------------------------------------------------------ | ----- | ------------------------------------------------------- |
| `promptCacheTtl` / `CLAUDE_CODE_PROMPT_CACHE_TTL`                  | `1h`  | Main conversation cache survives a one-hour gap.        |
| `subagentPromptCacheTtl` / `CLAUDE_CODE_SUBAGENT_PROMPT_CACHE_TTL` | `1h`  | Same for subagents, compaction and background requests. |
| `DISABLE_PROMPT_CACHING` and the per-model variants                | `0`   | Caching stays on for Fable, Opus, Sonnet and Haiku.     |

Only `5m` and `1h` are accepted. The env var wins over the setting; both are
pinned so either source gives the same result.

The one-hour lifetime suits a subscription, where Claude Code already requests
it for the main conversation within plan usage. On an API key the API bills
one-hour cache writes at a higher rate than five-minute ones, so on pay-as-you-go
with short bursts of work, set both back to `5m`. Extending the hour to
subagents is a choice made here, not a default.

Things that keep the cached prefix stable, and so keep cache hits high:

- `CLAUDE_CODE_ATTRIBUTION_HEADER=0` removes the per-request fingerprint from
  the start of the system prompt. It matters for local and third-party
  backends; see [third-party.md](third-party.md#prompt-caching).
- `CLAUDE_CODE_DISABLE_GIT_INSTRUCTIONS=1` and `includeGitInstructions: false`
  drop the git status snapshot from the prompt.
- `ENABLE_TOOL_SEARCH=1` keeps MCP tool definitions out of the prefix; see
  [mcp.md](mcp.md#tool-search).

## What is loaded into context

| Key                                                     | Value         | Effect                                                                 |
| ------------------------------------------------------- | ------------- | ---------------------------------------------------------------------- |
| `CLAUDE_CODE_SIMPLE_SYSTEM_PROMPT`                      | `1`           | Shorter system prompt with abbreviated tool descriptions on any model. |
| `CLAUDE_CODE_DISABLE_CLAUDE_MDS`                        | `0`           | `CLAUDE.md` files are loaded.                                          |
| `autoMemoryEnabled` / `CLAUDE_CODE_DISABLE_AUTO_MEMORY` | `false` / `1` | No auto memory files are written or read.                              |
| `CLAUDE_CODE_DISABLE_BUNDLED_SKILLS`                    | `1`           | Bundled skills and workflows are removed from the listing.             |
| `skillListingBudgetFraction`                            | `0.01`        | The skill listing may use at most 1% of the window.                    |
| `skillListingMaxDescChars`                              | `1536`        | Cap on each skill description.                                         |
| `bashOutputMaxChars`                                    | `30000`       | Shell output Claude receives inline; the rest is saved to a file.      |
| `CLAUDE_CODE_DISABLE_FILE_CHECKPOINTING`                | `1`           | No file checkpoints, so `/rewind` cannot restore code. Use git.        |

## Related

- [costs.md](costs.md) for what these choices cost
- [models.md](models.md) for the models that fill the window
- [subagent.md](subagent.md) for keeping exploration out of the main context
