# Experimental features and feature flags

Features that are experimental, in preview, or gated behind flags, and where
each one stands in this config. Config lives in
[`../.claude/settings.json`](../.claude/settings.json).

## Status

| Feature               | State here                              | Switch                                                      |
| --------------------- | --------------------------------------- | ----------------------------------------------------------- |
| Code Mode             | Off                                     | `CLAUDE_CODE_EXPERIMENTAL_CODE_MODE=0`                      |
| Agent teams           | On                                      | `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`                    |
| Remote Control        | Requested, but blocked                  | `remoteControlAtStartup: true`; see below                   |
| Advisor tool          | Off                                     | `CLAUDE_CODE_DISABLE_ADVISOR_TOOL=1`                        |
| Workflows             | Off                                     | `disableWorkflows: true`, `CLAUDE_CODE_DISABLE_WORKFLOWS=1` |
| Fullscreen rendering  | On                                      | `CLAUDE_CODE_NO_FLICKER=1`                                  |
| MCP tool search       | On                                      | `ENABLE_TOOL_SEARCH=1`                                      |
| Fast mode             | Off                                     | `CLAUDE_CODE_DISABLE_FAST_MODE=1`                           |
| Artifacts             | Off                                     | `enableArtifact: false`, `CLAUDE_CODE_DISABLE_ARTIFACT=1`   |
| Channels              | Off                                     | `channelsEnabled: false`                                    |
| Pre-release API betas | On in `settings.json`, stripped in fish | `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS`                    |
| Server feature flags  | Not fetched                             | `CLAUDE_CODE_DISABLE_FEATURE_FLAGS=1`                       |

## Feature flags

Claude Code turns some features on through flags it fetches from Anthropic.
This config skips the fetch (`CLAUDE_CODE_DISABLE_FEATURE_FLAGS=1`,
`DISABLE_GROWTHBOOK=1`, and `DISABLE_TELEMETRY` / `DO_NOT_TRACK` also imply
it). The result is a predictable client: behaviour changes only when the
binary or this file changes. The price is that flag-gated features are
unavailable:

- Remote Control
- Messaging sessions on other machines
- `claude import` and `/import`
- `claude --cloud` uploading a local repository
- `/skill-doctor`
- `/restart` on Pro, Max and Ultra plans

See [privacy.md](privacy.md#feature-flags).

## Code Mode

Claude writes JavaScript that makes several tool calls in one step. Off here
after being tried twice; the commit history records the reasons (privacy
first, then reliability). How to enable it and what changes for the sandbox
is in [tools.md](tools.md#code-mode); the MCP side is in
[mcp.md](mcp.md#code-mode-with-mcp).

## Remote Control

Remote Control lets you continue a local session from claude.ai or the mobile
app.

| Key                                                | Value   | Effect                                                        |
| -------------------------------------------------- | ------- | ------------------------------------------------------------- |
| `remoteControlAtStartup`                           | `true`  | Connect automatically when a session starts.                  |
| `disableRemoteControl`                             | `false` | Not blocked by settings.                                      |
| `agentPushNotifEnabled`, `inputNeededNotifEnabled` | `true`  | Push notifications while it is connected.                     |
| `CLAUDE_CODE_ENABLE_REMOTE_CONTROL`                | `1`     | Not found in the v2.1.348 binary or reference; has no effect. |

Requirements: a Pro, Max, Ultra, Team or Enterprise login (no API keys), the
default API endpoint (no `ANTHROPIC_BASE_URL`), and feature-flag fetching.

**As configured, Remote Control cannot connect.** The official requirements
say it is unavailable while `CLAUDE_CODE_DISABLE_FEATURE_FLAGS` (or
`CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`) is set, and this config sets the
former together with its old name `DISABLE_GROWTHBOOK`. The comment "Remote
Control requires" next to those two lines in the fish block has it backwards.
Pick one:

- **Remote Control on**: remove `CLAUDE_CODE_DISABLE_FEATURE_FLAGS` and
  `DISABLE_GROWTHBOOK` from `settings.json` and the fish block. Keeping
  `DISABLE_TELEMETRY=1` and `DO_NOT_TRACK=1` is fine: with only those set it
  stays available (v2.1.283+), unless an organization requires Trusted Devices.
- **Flags off**: set `remoteControlAtStartup` to `false` and drop
  `CLAUDE_CODE_ENABLE_REMOTE_CONTROL`, so the config says what it does.

## Agent teams

Experimental and off by default upstream; on here. Several sessions work in
parallel and message each other. `teammateMode: in-process` shows them in the
main pane. They inherit the forced Sonnet model and the limits in
[subagent.md](subagent.md#agent-teams). Expect higher usage than a single
session: each teammate has its own context.

## Advisor tool

Experimental. The main model consults a stronger model at key moments, on
Anthropic's servers. `advisorModel: fable` is ready, but
`CLAUDE_CODE_DISABLE_ADVISOR_TOOL=1` ignores it. It is not available on
Bedrock, Agent Platform or Foundry, so it does not apply to
[third-party backends](third-party.md) either.
`CLAUDE_CODE_ENABLE_EXPERIMENTAL_ADVISOR_TOOL=0` is an older switch that is
still in the binary but not in the public reference. See
[models.md](models.md#advisor-model).

## Fullscreen rendering

`CLAUDE_CODE_NO_FLICKER=1` enables the fullscreen renderer, a research
preview that reduces flicker and keeps memory flat in long conversations.
`CLAUDE_CODE_DISABLE_ALTERNATE_SCREEN=0`, `CLAUDE_CODE_DISABLE_VIRTUAL_SCROLL=0`
and the mouse switches leave its defaults alone. If scrolling shows blank
regions, set `CLAUDE_CODE_DISABLE_VIRTUAL_SCROLL=1`; to go back to the classic
renderer, `/tui default`.

## Known inconsistencies

Things in the config that do not do what they appear to, found while writing
these guides:

| Item                                                            | Problem                                                                                                                                         |
| --------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------- |
| Remote Control vs feature flags                                 | Enabled and blocked at once; see above.                                                                                                         |
| `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS`                        | `0` in `settings.json`, `1` in the fish block. `1` strips beta headers and keeps MCP tool search off, which contradicts `ENABLE_TOOL_SEARCH=1`. |
| `DISABLE_INSTALL_GITHUB_APP_COMMAND`                            | `1` in `settings.json`, unset in the fish block.                                                                                                |
| `CLAUDE_CODE_MAX_SUBAGENTS_PER_SESSION`                         | Removed upstream in v2.1.224; a no-op.                                                                                                          |
| `CLAUDE_CODE_ENABLE_REMOTE_CONTROL`, `OTEL_LOG_MESSAGE_CONTENT` | Not present in the v2.1.348 binary.                                                                                                             |
| `CLAUDE_CODE_MAX_TOOL_USE_CONCURRENCY`                          | Needs v2.1.348, newer than the README's compatible floor; ignored below that.                                                                   |

## Related

- [privacy.md](privacy.md), [tools.md](tools.md), [subagent.md](subagent.md)
- Official: [Code Mode](https://code.claude.com/docs/en/code-mode),
  [Remote Control](https://code.claude.com/docs/en/remote-control),
  [advisor](https://code.claude.com/docs/en/advisor)
