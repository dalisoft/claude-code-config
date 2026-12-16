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

## Profiles

One recommended combination of context, models, effort and advisor per plan.
Apply one with `/profile <name>` from a session started in this repo; it edits
`settings.json` and the fish block together.

| Profile | Plan             | Context  | Main model         | Subagent model       | Advisor   |
| ------- | ---------------- | -------- | ------------------ | -------------------- | --------- |
| `pro`   | Pro              | `econom` | Opus 5.5, `medium` | Haiku 5.5, `xhigh`   | off       |
| `max5`  | Max 5x           | `smart`  | Opus 5.5, `medium` | Sonnet 5.5, `medium` | Fable 5.2 |
| `max20` | Max 20x or Ultra | `smart`  | Opus 5.5, `high`   | Sonnet 5.5, `high`   | off       |
| `vip`   | No usage concern | `max`    | Fable 5.2, `high`  | Sonnet 5.5, `high`   | off       |

Current profile: none exactly. The shipped config is `smart` context, Opus 5.5
at `medium`, Sonnet 5.5 subagents at `high`, advisor off, which sits between
`max5` and `max20`.

Why each one looks the way it does:

- **`pro`**: the plan limit is the constraint. A smaller window keeps every
  turn cheap, and delegated work goes to Haiku, with `xhigh` effort to make up
  for the smaller model. No advisor, since each consultation is extra usage.
- **`max5`**: enough room for the 400K window and Sonnet subagents. Effort
  stays at `medium` everywhere, and the Fable advisor covers the few decisions
  where more reasoning pays off, instead of paying for `high` on every step.
- **`max20`**: usage is no longer the constraint, so effort goes to `high` on
  both the main model and the subagents. With Opus already at `high`, the
  advisor adds little and is off.
- **`vip`**: for when usage does not matter at all. Fable 5.2 at `high` as
  the main model with the full 1M window; subagents stay on Sonnet at `high`.
  No advisor, because the main model is already the strongest one. This is
  the most expensive combination by a wide margin: Fable on every turn, and
  up to 1M tokens re-sent per turn.

Context presets, from the `ai-context` script in
[dalisoft/dotfiles](https://github.com/dalisoft/dotfiles):

| Preset    | Compact window | Idle compact from | Used by         |
| --------- | -------------- | ----------------- | --------------- |
| `minimal` | 200K           | 100K              |                 |
| `econom`  | 272K           | 128K              | `pro`           |
| `smart`   | 400K           | 160K              | `max5`, `max20` |
| `max`     | 1M             | 200K              | `vip`           |

On an API key, start from `pro` and also set the cache TTLs to `5m`; see
[Caching](#caching).

## Models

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
everything above still applies. See [third-party.md](third-party.md).

## Checking usage

`/usage` shows current usage in a session. Live usage statistics are the
reason `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` is not set; see
[privacy.md](privacy.md#feature-flags).

## Related

- [models.md](models.md), [context.md](context.md), [subagent.md](subagent.md),
  [third-party.md](third-party.md), [experimental.md](experimental.md)
- Official: [manage costs](https://code.claude.com/docs/en/costs),
  [prompt caching](https://code.claude.com/docs/en/prompt-caching)
