# Privacy

What Claude Code sends anywhere other than the model API, and what this config
turns off. Config lives in
[`../.claude/settings.json`](../.claude/settings.json).

Model requests themselves always go to the provider you are signed in to.
Nothing here changes that; see [third-party.md](third-party.md) for other
providers.

## Telemetry and error reporting

| Key                                   | Value | Effect                                                                     |
| ------------------------------------- | ----- | -------------------------------------------------------------------------- |
| `DISABLE_TELEMETRY`                   | `1`   | Opt out of telemetry. Any non-empty value opts out, **including `0`**.     |
| `DO_NOT_TRACK`                        | `1`   | The cross-tool convention, same effect. Here `0` would leave telemetry on. |
| `DISABLE_ERROR_REPORTING`             | `1`   | Opt out of error reporting. Any non-empty value opts out, including `0`.   |
| `CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY` | `1`   | No "How is Claude doing?" surveys.                                         |
| `DISABLE_FEEDBACK_COMMAND`            | `1`   | No `/feedback`, `/bug` or `/share`, and no Claude-drafted feedback.        |
| `feedbackDrafts`                      | `off` | Claude does not queue feedback drafts.                                     |

To turn telemetry or error reporting back on, remove the variable. Changing it
to `0` does not work for the two marked above.

## Feature flags

| Key                                 | Value | Effect                                                   |
| ----------------------------------- | ----- | -------------------------------------------------------- |
| `CLAUDE_CODE_DISABLE_FEATURE_FLAGS` | `1`   | Do not fetch feature flags from Anthropic (v2.1.319+).   |
| `DISABLE_GROWTHBOOK`                | `1`   | Older name for the same switch, kept for older releases. |

`DISABLE_TELEMETRY` and `DO_NOT_TRACK` also turn flag fetching off on their
own. With fetching off, features rolled out by flag are unavailable: Remote
Control, messaging sessions on other machines, `claude import`, `/skill-doctor`
and `/restart`. That conflicts with the Remote Control settings in this repo;
see [experimental.md](experimental.md#remote-control).

`CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` is intentionally **not** set. It is
the broadest switch, and it was removed here so that live usage statistics keep
working. The narrower variables above cover telemetry, error reports, surveys
and flags individually.

## OpenTelemetry

Claude Code can export metrics, logs and traces to your own collector. It is
fully off:

| Key                                                                   | Value   | Effect                                                                          |
| --------------------------------------------------------------------- | ------- | ------------------------------------------------------------------------------- |
| `CLAUDE_CODE_ENABLE_TELEMETRY`                                        | `0`     | OpenTelemetry collection is not enabled.                                        |
| `OTEL_SDK_DISABLED`                                                   | `true`  | Standard OTel switch: SDK off.                                                  |
| `OTEL_LOGS_EXPORTER`, `OTEL_METRICS_EXPORTER`, `OTEL_TRACES_EXPORTER` | `none`  | No exporter for any signal.                                                     |
| `OTEL_LOG_USER_PROMPTS`                                               | `0`     | Prompt text is never included.                                                  |
| `OTEL_METRICS_INCLUDE_REPOSITORY`                                     | `0`     | No repository attributes.                                                       |
| `OTEL_RESOURCE_INCLUDE_HOST`                                          | `0`     | No machine name or ID.                                                          |
| `CLAUDE_CODE_ENABLE_FEEDBACK_SURVEY_FOR_OTEL`                         | `0`     | Surveys are not routed to a collector.                                          |
| `OTEL_LOG_MESSAGE_CONTENT`                                            | `false` | Not found in the v2.1.348 binary or reference. Harmless; candidate for removal. |

The `OTEL_*` variables are standard names, so they also switch off OTel export
in other tools started from the same shell, which is the reason the fish block
labels them "Overall Privacy".

These values are safe to commit into a project's settings too: project and
local settings may only turn these variables _off_, never on.

To send data to your own collector, set `CLAUDE_CODE_ENABLE_TELEMETRY=1`,
remove `OTEL_SDK_DISABLED`, and choose exporters, in user settings or the
shell. See
[monitoring](https://code.claude.com/docs/en/monitoring-usage).

## Accounts, sync and uploads

| Key                                               | Value                      | Effect                                                               |
| ------------------------------------------------- | -------------------------- | -------------------------------------------------------------------- |
| `enableArtifact` / `CLAUDE_CODE_DISABLE_ARTIFACT` | `false` / `1`              | Nothing is published to claude.ai as an artifact.                    |
| `autoUploadSessions`                              | `false`                    | No automatic session upload. Not in the public settings reference.   |
| `ENABLE_CLAUDEAI_MCP_SERVERS`                     | `false`                    | claude.ai connectors are not fetched. See [mcp.md](mcp.md).          |
| `syncClaudeAiPlugins`, `syncClaudeAiSkills`       | `false`                    | No plugin or skill sync from claude.ai.                              |
| `crossSessionInbound`                             | `refuse`                   | Messages from other Claude Code sessions are refused.                |
| `attribution`                                     | empty, `sessionUrl: false` | No `Co-Authored-By` trailer, PR text or session URL.                 |
| `CLAUDE_CODE_ATTRIBUTION_HEADER`                  | `0`                        | No client version and prompt fingerprint block in the system prompt. |
| `disableDeepLinkRegistration`                     | `disable`                  | The `claude-cli://` handler is not registered with the OS.           |
| `autoMemoryEnabled`                               | `false`                    | No auto memory files on disk.                                        |
| `cleanupPeriodDays`                               | `180`                      | Local transcripts are kept for 180 days, then deleted.               |

## Updates and background requests

| Key                                      | Value   | Effect                                                          |
| ---------------------------------------- | ------- | --------------------------------------------------------------- |
| `DISABLE_AUTOUPDATER`, `DISABLE_UPDATES` | `1`     | No background or manual self-update; Homebrew owns the version. |
| `FORCE_AUTOUPDATE_PLUGINS`               | `0`     | Plugins are not auto-updated either.                            |
| `CLAUDE_CODE_ENABLE_PROMPT_SUGGESTION`   | `false` | No prompt suggestion requests.                                  |
| `CLAUDE_CODE_ENABLE_AWAY_SUMMARY`        | `0`     | No session recap requests.                                      |
| `spinnerTipsEnabled`                     | `false` | No tips.                                                        |

## What still leaves the machine

- Model requests, to the configured provider.
- The WebFetch domain safety check: `skipWebFetchPreflight` is `false`, so each
  hostname Claude wants to fetch is sent to `api.anthropic.com` first. Set it
  to `true` to stop that, at the cost of the check.
- Auto mode review: `CLAUDE_CODE_AUTO_MODE_SERVER=1` asks the server to review
  actions as part of the session's model requests. See
  [security.md](security.md#auto-mode).
- Session titles: `CLAUDE_CODE_DISABLE_TERMINAL_TITLE` is `0`, so a small
  background request names each session.
- Remote Control and push notifications, when they are connected.

## Related

- [security.md](security.md), [experimental.md](experimental.md), [ade.md](ade.md)
- Official: [data usage](https://code.claude.com/docs/en/data-usage)
