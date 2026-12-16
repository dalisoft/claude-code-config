# Subagents

Subagents, their limits, task tracking, agent teams and workflows. Config
lives in [`../.claude/settings.json`](../.claude/settings.json).

A subagent does a piece of work in its own context and returns a summary. The
main conversation keeps the conclusion and not the file dumps, which is the
main reason to use one; see [context.md](context.md).

## Model

| Key                                     | Value    | Effect                                                                        |
| --------------------------------------- | -------- | ----------------------------------------------------------------------------- |
| `CLAUDE_CODE_SUBAGENT_MODEL`            | `sonnet` | Default model for subagents, teammates and workflow agents.                   |
| `CLAUDE_CODE_SUBAGENT_MODEL_FORCE`      | `1`      | Make it the only model, whatever the definition or call asks for (v2.1.257+). |
| `CLAUDE_CODE_SUBAGENT_EFFORT`           | `high`   | Default effort. Not applied to forks, forked skills or teammates (v2.1.315+). |
| `CLAUDE_CODE_SUBAGENT_PROMPT_CACHE_TTL` | `1h`     | One-hour cache for requests outside the main conversation.                    |

Without the force flag, the order is: the `model` parameter Claude passes on
the call, the `model` field in the agent definition, this variable, then the
parent's model. With it, everything runs on Sonnet. That keeps delegated work
on the cheaper model while Opus orchestrates; see [costs.md](costs.md#models).

To let one agent use a stronger model again, remove the force flag and set
`model: opus` in that agent's definition.

## Limits

| Key                                     | Value | Effect                                                                 |
| --------------------------------------- | ----- | ---------------------------------------------------------------------- |
| `CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS`  | `4`   | At most 4 subagents at once (default is at least 20).                  |
| `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH`  | `1`   | Subagents cannot spawn their own subagents (default depth is 3).       |
| `CLAUDE_CODE_MAX_SUBAGENTS_PER_SESSION` | `20`  | **No-op since v2.1.224.** The concurrency and depth limits replace it. |

Parallel subagents spend tokens in a burst, and nested ones multiply it. Four
wide and one deep keeps a session inside a Max plan's rate limits.

## Built-in agents

| Key                                       | Value | Effect                                                                                                      |
| ----------------------------------------- | ----- | ----------------------------------------------------------------------------------------------------------- |
| `CLAUDE_CODE_DISABLE_EXPLORE_PLAN_AGENTS` | `0`   | The built-in Explore and Plan agents stay available in the terminal.                                        |
| `CLAUDE_AGENT_SDK_DISABLE_BUILTIN_AGENTS` | `1`   | In non-interactive mode (`-p`, Agent SDK) all built-in agent types are removed, `general-purpose` included. |

The second one matters for hosts that drive Claude Code through the SDK: an
Agent call without `subagent_type` fails with `subagent_type is required`, so
only agents you define, or forks, can be spawned. See [ade.md](ade.md).

## Output and progress

| Key                                            | Value    | Effect                                                                                         |
| ---------------------------------------------- | -------- | ---------------------------------------------------------------------------------------------- |
| `CLAUDE_CODE_FORWARD_SUBAGENT_TEXT`            | `1`      | Emit subagent text and thinking in `-p --output-format stream-json`, for hosts that render it. |
| `CLAUDE_CODE_DISABLE_AGENT_PROGRESS_SUMMARIES` | `0`      | Keep the short progress lines such as "Running auth module tests".                             |
| `CLAUDE_CODE_ENABLE_APPEND_SUBAGENT_PROMPT`    | `1`      | Present in the binary, not in the public reference.                                            |
| `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS`         | `600000` | A `-p` run waits up to 10 minutes for background work after its last turn.                     |

## Background agents and agent view

| Key                                                   | Value         | Effect                                          |
| ----------------------------------------------------- | ------------- | ----------------------------------------------- |
| `disableAgentView` / `CLAUDE_CODE_DISABLE_AGENT_VIEW` | `false` / `0` | `claude agents`, `--bg` and `/background` work. |
| `defaultToAgentsView`                                 | `false`       | Start in the normal view.                       |
| `leftArrowOpensAgents`                                | `true`        | Left arrow opens the agents view.               |
| `CLAUDE_CODE_DISABLE_BACKGROUND_TASKS`                | `0`           | Subagents may run in the background.            |
| `CLAUDE_CODE_DISABLE_CRON`                            | `0`           | `/loop` and scheduled tasks work.               |

## Sub tasks

Task tracking is separate from subagents: it is a checklist the model keeps
for itself. `CLAUDE_CODE_ENABLE_TASKS=1` selects the Task tools and
`CLAUDE_CODE_ENABLE_TODO_TOOLS=1` provides them on every model. See
[tools.md](tools.md#task-tracking).

## Agent teams

`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1` enables teams: several sessions that
work in parallel and message each other. `teammateMode` is `in-process`, so
teammates appear inside the main terminal pane rather than split panes.
Teammates are also forced onto Sonnet by the model settings above. See
[experimental.md](experimental.md#agent-teams).

## Workflows

Workflows are off: `disableWorkflows: true` and
`CLAUDE_CODE_DISABLE_WORKFLOWS=1`, with `workflowKeywordTriggerEnabled: false`.
A workflow can fan out into many agents from one prompt, which is hard to
predict in cost. Remove both switches to use them.

## Related

- [models.md](models.md), [costs.md](costs.md), [context.md](context.md)
- Official: [subagents](https://code.claude.com/docs/en/sub-agents),
  [agent teams](https://code.claude.com/docs/en/agent-teams)
