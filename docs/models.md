# Models: choice, effort, limits

Which model runs where, at what effort, and what happens when one is
unavailable. Config lives in
[`../.claude/settings.json`](../.claude/settings.json).

## Which model runs where

| Role              | Key                                                               | Value                        |
| ----------------- | ----------------------------------------------------------------- | ---------------------------- |
| Main conversation | `model`                                                           | `opus`                       |
| Fallback chain    | `fallbackModel`                                                   | `[sonnet]`                   |
| Subagents         | `CLAUDE_CODE_SUBAGENT_MODEL` + `CLAUDE_CODE_SUBAGENT_MODEL_FORCE` | `sonnet`, forced             |
| Advisor           | `advisorModel`                                                    | `fable`, but the tool is off |

Aliases (`opus`, `sonnet`, `haiku`, `fable`) are used rather than version IDs,
so the config follows new releases. On the Anthropic API they currently resolve
to Opus 5.5, Sonnet 5.5, Haiku 5.5 and the newest Fable.

### When to use which

| Model  | Use it for                                                                  |
| ------ | --------------------------------------------------------------------------- |
| Opus   | The default. Most coding and other multi-step work.                         |
| Sonnet | Lighter, well-scoped tasks; all subagents here; fallback when Opus is busy. |
| Haiku  | Simple, high-volume tasks. Not selected anywhere in this config.            |
| Fable  | The hardest and longest-running tasks. Switch with `/model fable`.          |

Switch per session with `/model`. `enforceAvailableModels` is `false`, so the
picker is not restricted.

## Effort

| Key                                                                                                     | Value  | Effect                                                                       |
| ------------------------------------------------------------------------------------------------------- | ------ | ---------------------------------------------------------------------------- |
| `effortLevel`                                                                                           | `high` | Default for models without a saved level.                                    |
| `maxEffortLevel`                                                                                        | `max`  | No cap; every level stays selectable.                                        |
| `CLAUDE_CODE_ALWAYS_ENABLE_EFFORT`                                                                      | `1`    | Send the effort parameter even for model IDs Claude Code does not recognise. |
| `CLAUDE_CODE_SUBAGENT_EFFORT`                                                                           | `high` | Default effort for subagents and workflow agents.                            |
| `alwaysThinkingEnabled`                                                                                 | `true` | Thinking stays on (the default).                                             |
| `CLAUDE_CODE_DISABLE_THINKING`, `CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING`, `DISABLE_INTERLEAVED_THINKING` | `0`    | Nothing about thinking is disabled.                                          |

Per-model levels saved in `modelSettings`:

| Model               | Effort   |
| ------------------- | -------- |
| `claude-fable-5-2`  | `low`    |
| `claude-fable-5-1`  | `medium` |
| `claude-opus-5-5`   | `medium` |
| `claude-opus-5`     | `medium` |
| `claude-sonnet-5-5` | `high`   |
| `claude-haiku-5-5`  | `high`   |

The pattern is inverse to capability: the stronger and more expensive the
model, the lower the default effort, because it needs less reasoning budget
to reach the same result. Cheaper models get `high` to close the gap. Raise it
for one task with `/effort xhigh` or `/effort max`; `/effort` and the `/model`
slider save the new default into `modelSettings`.

Resolution order is `CLAUDE_CODE_EFFORT_LEVEL` (not set here), then a level
picked in the session, then `--effort`, then settings (the level saved for the
model in `modelSettings`, or `effortLevel`), then the model's own default.

## Limits and failures

| Key                                                 | Value        | Effect                                                                                  |
| --------------------------------------------------- | ------------ | --------------------------------------------------------------------------------------- |
| `fallbackModel`                                     | `[sonnet]`   | When Opus is overloaded or unavailable, finish the turn on Sonnet.                      |
| `CLAUDE_CODE_DISABLE_REFUSAL_FALLBACK`              | `0`          | Automatic switch to an earlier model when a safety classifier flags a request stays on. |
| `CLAUDE_CODE_RETRY_WATCHDOG`                        | `1`          | Keep retrying `429`/`529` capacity errors instead of failing the turn.                  |
| `CLAUDE_CODE_RETRY_WATCHDOG_MAX_WAIT_MS`            | `600000`     | Give up waiting on those errors after 10 minutes per request.                           |
| `CLAUDE_CODE_RETRY_WATCHDOG_USAGE_LIMIT_RECHECK_MS` | `60000`      | Recheck once a minute whether a usage limit has lifted.                                 |
| `autoContinueAtUsageLimit`                          | `false`      | Do not resume automatically after a usage limit resets.                                 |
| `fastMode`, `CLAUDE_CODE_DISABLE_FAST_MODE`         | `false`, `1` | Fast mode is off: it trades a higher per-token price for speed.                         |
| `DISABLE_EXTRA_USAGE_COMMAND`                       | `1`          | Hide `/usage-credits`, so usage beyond the plan is not bought from a session.           |
| `API_TIMEOUT_MS`                                    | `3000000`    | 50 minutes for response headers, for slow local or third-party backends.                |

The right model, effort and advisor depend on the plan. Use `/profile pro`,
`/profile max5`, `/profile max20` or `/profile vip` to apply a matching set; see
[costs.md](costs.md#profiles).

## Subagent model

`CLAUDE_CODE_SUBAGENT_MODEL=sonnet` with `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1`
runs every subagent, teammate and workflow agent on Sonnet, regardless of what
the agent definition or the calling model asks for. Without the force flag the
variable is only a default, below the per-call `model` parameter and the
definition's `model` field. Details in [subagent.md](subagent.md#model).

## Advisor model

The advisor tool lets the main model consult a stronger one at key moments.
`advisorModel` is set to `fable`, which is an accepted advisor for Opus, but
`CLAUDE_CODE_DISABLE_ADVISOR_TOOL=1` turns the tool off and makes Claude Code
ignore `advisorModel`. To use it, remove that variable (from both
`settings.json` and the shell); `/advisor` then becomes available. An advisor
must rank at or above the main model, and each consultation is extra usage on
the stronger model. See [experimental.md](experimental.md#advisor-tool).

## Related

- [costs.md](costs.md), [context.md](context.md), [subagent.md](subagent.md)
- [third-party.md](third-party.md) for mapping these aliases to other models
- Official: [model configuration](https://code.claude.com/docs/en/model-config)
