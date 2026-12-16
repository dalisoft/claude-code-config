# Costs

Where the tokens go and which settings in this repo control them. On a
subscription "cost" means how fast the plan's usage limit is consumed; on an
API key it is money. The same levers apply to both. Config lives in
[`../.claude/settings.json`](../.claude/settings.json).

## The levers, by impact

| Lever                          | Set here                                | Guide                                                |
| ------------------------------ | --------------------------------------- | ---------------------------------------------------- |
| Model of the main conversation | `opus`                                  | [models.md](models.md)                               |
| Effort per model               | `medium` on Opus, `low` on Fable 5.2    | [models.md](models.md#effort)                        |
| Context size per turn          | Compact at 400K                         | [context.md](context.md#context-window)              |
| Cache hits                     | 1h TTL, stable prompt prefix            | [context.md](context.md#prompt-caching)              |
| Subagent model and fan-out     | Sonnet, 4 at once, no nesting           | [subagent.md](subagent.md)                           |
| Fixed prompt overhead          | Short system prompt, deferred MCP tools | [context.md](context.md#what-is-loaded-into-context) |
| Extras that bill separately    | Fast mode, advisor, workflows all off   | [experimental.md](experimental.md)                   |

## Models

| Plan or billing | Main model               | Subagents                 | Notes                                           |
| --------------- | ------------------------ | ------------------------- | ----------------------------------------------- |
| Max 5x / 10x    | `opus` at `medium`       | `sonnet`, forced          | What this repo ships.                           |
| Pro             | `sonnet` at `high`       | `sonnet` or `haiku`       | Switch to `/model opus` only for hard problems. |
| API key         | `sonnet`, Opus on demand | `haiku` for simple agents | Also set the cache TTLs to `5m`; see below.     |

Guidelines:

- Start with Opus for complex, multi-step work; use Sonnet for lighter,
  well-scoped tasks. Fable is for the hardest and longest tasks only, and is
  kept at `low` effort here for that reason.
- Raise effort for one task (`/effort xhigh`) instead of raising the default.
  Higher effort means more thinking tokens on every step.
- `fallbackModel: [sonnet]` keeps a turn alive when Opus is overloaded, on the
  cheaper model.
- Fast mode is disabled (`CLAUDE_CODE_DISABLE_FAST_MODE=1`): it costs more per
  token for the same output.
- `DISABLE_EXTRA_USAGE_COMMAND=1` hides `/usage-credits`, and
  `autoContinueAtUsageLimit: false` stops a session from resuming on its own
  after a limit resets. Hitting the limit stops work until you decide.

## Context

Every turn re-sends the conversation, so the size of the context is paid for
again on each message.

- **Window**: `CLAUDE_CODE_AUTO_COMPACT_WINDOW=400000`. Lower it (minimum
  `100000`) on Pro or on an API key; raise it only for work that needs one
  very large context.
- **Idle sessions**: with the cache expired, the first message back re-reads
  everything at the uncached price. `idleCompaction` from 160K tokens replaces
  that with a summary.
- **Habits** still matter more than settings: `/clear` between unrelated
  tasks, `/compact <what to keep>` before a long next step, and delegate wide
  searches to a subagent so the results stay out of the main context.
- **Fixed overhead**: `CLAUDE_CODE_SIMPLE_SYSTEM_PROMPT=1`, bundled skills
  off, a 1% skill-listing budget and `ENABLE_TOOL_SEARCH=1` shrink what is
  sent before your first word.

## Caching

Cached input is much cheaper than fresh input, so the goal is to keep hitting
the cache.

- **1h TTL** for the main conversation and for subagents. On a subscription
  this is the natural choice. On an API key, one-hour cache _writes_ are billed
  at a higher rate than five-minute ones: if you work in short bursts, set
  `promptCacheTtl`, `subagentPromptCacheTtl` and the two matching env vars to
  `5m`.
- **Stable prefix**: the attribution block and the git status snapshot are
  removed, so the start of the prompt does not change between requests.
- Do not set any `DISABLE_PROMPT_CACHING*` variable to `1` unless a backend
  cannot handle caching.

## Subagents

- All subagents run on Sonnet at `high` effort. Delegated exploration costs
  Sonnet prices and returns only a summary to Opus.
- `CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS=4` and
  `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH=1` bound the burst.
- Agent teams are on. Each teammate is a full session with its own context;
  use them deliberately.
- Workflows are off because one prompt can fan out into many agents.

## Background requests

Small requests that happen without you asking:

| Request                     | State here | Switch                                           |
| --------------------------- | ---------- | ------------------------------------------------ |
| Prompt suggestions          | Off        | `CLAUDE_CODE_ENABLE_PROMPT_SUGGESTION=false`     |
| Session recap               | Off        | `CLAUDE_CODE_ENABLE_AWAY_SUMMARY=0`              |
| Subagent progress summaries | On         | `CLAUDE_CODE_DISABLE_AGENT_PROGRESS_SUMMARIES=0` |
| Session titles              | On         | `CLAUDE_CODE_DISABLE_TERMINAL_TITLE=0`           |
| Precomputed compaction      | On         | `precomputeCompactionEnabled: true`              |

Set the "On" ones to their off value for the leanest possible session.
`DISABLE_COST_WARNINGS=0` keeps cost warnings visible.

## Third-party models

A cheaper backend changes the price per token, not the token count, so
everything above still applies. Two additions: lower the compact window to
fit the model, and expect the 1h cache setting to have no effect unless the
backend implements Anthropic-style caching. See
[third-party.md](third-party.md).

## Checking usage

`/usage` shows current usage in a session. Live usage statistics are the
reason `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` is not set; see
[privacy.md](privacy.md#feature-flags).

## Related

- [models.md](models.md), [context.md](context.md), [subagent.md](subagent.md),
  [third-party.md](third-party.md), [experimental.md](experimental.md)
- Official: [manage costs](https://code.claude.com/docs/en/costs),
  [prompt caching](https://code.claude.com/docs/en/prompt-caching)
