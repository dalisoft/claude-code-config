# Agent development environments

Using this config under T3 Code, Orca and other hosts that start Claude Code
for you instead of a terminal. Config lives in
[`../.claude/settings.json`](../.claude/settings.json).

## How a host picks up this config

A host runs the same `claude` binary, usually in non-interactive mode
(`-p` with `stream-json`) or through the Agent SDK. Two consequences:

1. **`~/.claude/settings.json` applies.** Model, sandbox, permissions and the
   `env` block are the same as in the terminal.
2. **The fish block may not.** A GUI app is not started from your shell, so
   variables set in `claude-code.fish` are missing unless the host launches a
   login shell. That is the reason every variable is mirrored in the `env`
   block of `settings.json`.

The exception is the small set of variables Claude Code only accepts from the
launching environment, such as the `rm` guards. They default to the safe
value, so a host loses nothing by not having them. See
[security.md](security.md#variables-that-only-work-from-the-shell).

To check from inside a hosted session, have it run `env | grep CLAUDE_CODE`.

## Settings that exist for hosts

| Key                                                  | Value      | Effect in a hosted session                                                                                                                        |
| ---------------------------------------------------- | ---------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| `CLAUDE_AGENT_SDK_DISABLE_BUILTIN_AGENTS`            | `1`        | No built-in subagent types, `general-purpose` included. The host or your own agent definitions supply them. Applies only to non-interactive mode. |
| `CLAUDE_CODE_FORWARD_SUBAGENT_TEXT`                  | `1`        | Subagent text and thinking appear in `stream-json` output, so the host can show them.                                                             |
| `CLAUDE_CODE_RESUME_INTERRUPTED_TURN`                | `1`        | A session that ended mid-turn continues when the host resumes it.                                                                                 |
| `CLAUDE_CODE_RESUME_INTERRUPTED_TURN_MAX_AGE_MS`     | `21600000` | Only when the last message is under 6 hours old, so a stale prompt is not acted on.                                                               |
| `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS`               | `600000`   | After its final turn, a run waits up to 10 minutes for background work.                                                                           |
| `CLAUDE_CODE_MCP_STARTUP_WAIT_MS`                    | `0`        | The first turn does not wait for MCP servers that are still connecting.                                                                           |
| `CLAUDE_CODE_RETRY_WATCHDOG`                         | `1`        | Capacity errors are retried instead of ending an unattended run.                                                                                  |
| `CLAUDE_CODE_DISABLE_UNCHECKED_ACTIONS_ERROR`        | `0`        | A run is still marked as an error when auto mode could not check an action.                                                                       |
| `CLAUDE_CODE_DISABLE_PERMISSION_PROMPT_NOTIFY_HOOKS` | `0`        | `Notification` hooks still run for unanswered permission requests.                                                                                |
| `BASH_DEFAULT_TIMEOUT_MS`, `BASH_MAX_TIMEOUT_MS`     | 24h        | Long commands are not killed in unattended sessions.                                                                                              |

With built-in agents disabled, an Agent call that omits `subagent_type` fails
with `subagent_type is required`. If a host relies on the built-in
`general-purpose` agent, remove that variable.

## Permissions and sandbox under a host

`permissions.defaultMode: auto` and the sandbox apply unchanged; a host may
layer its own permission mode on top for a given thread. Sandboxed commands
are auto-allowed, and a retry outside the sandbox goes back through the
permission check, which the host surfaces as a prompt or sends to the auto
mode classifier. See [security.md](security.md).

`disableBypassPermissionsMode: disable` holds under a host too, so a host
that asks for `bypassPermissions` should not get it.

## IDE integration

Kept manual, so a host or a terminal inside an editor does not attach to it
by accident:

| Key                                                            | Value        | Effect                                                       |
| -------------------------------------------------------------- | ------------ | ------------------------------------------------------------ |
| `autoConnectIde`, `CLAUDE_CODE_AUTO_CONNECT_IDE`               | `false`      | No automatic IDE connection; use `/ide`.                     |
| `autoInstallIdeExtension`, `CLAUDE_CODE_IDE_SKIP_AUTO_INSTALL` | `false`, `1` | The IDE extension is never installed for you.                |
| `CLAUDE_CODE_IDE_SKIP_VALID_CHECK`                             | `1`          | Skip lockfile validation when connecting.                    |
| `externalEditorContext`                                        | `false`      | `Ctrl+G` opens an empty buffer, without Claude's last reply. |

## T3 Code

T3 Code runs Claude Code through the Claude Agent SDK and adds its own
orchestration tools over MCP. What to expect with this config:

- The model, effort, sandbox and subagent limits in this repo apply to its
  threads.

- Built-in subagent types are absent (see above); forks and delegated tasks
  still work.

- T3 Code's own telemetry is separate from Claude Code's. In the shell that
  launches it:

  ```fish
  set -gx T3CODE_TELEMETRY_ENABLED false
  set -gx T3CODE_OTEL_SDK_DISABLED true
  ```

## Orca and other hosts

Nothing in this repo is specific to Orca or to any other host. Anything that
starts the `claude` binary under your user account reads the same
`~/.claude/settings.json`, so the checklist is the same:

1. Confirm the host uses your user settings and not a private config
   directory (`CLAUDE_CONFIG_DIR`).
2. Confirm it does not set `ANTHROPIC_BASE_URL` or its own model, or decide
   that it should; see [third-party.md](third-party.md).
3. If it runs several agents at once, remember that
   `CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS=4` is per session, not per machine.
   Parallel sessions multiply usage; see [costs.md](costs.md#subagents).
4. If it uses git worktrees, the sandbox's writable area follows each
   session's working directory.
5. Turn off the host's own telemetry separately.

## Subscription login

An ADE is fine to use with a subscription as long as it runs the unmodified
`claude` binary and leaves the login to it. One that asks for your Claude
login itself is not; see [oauth.md](oauth.md).

## Related

- [subagent.md](subagent.md), [security.md](security.md), [privacy.md](privacy.md)
- Official: [headless mode](https://code.claude.com/docs/en/headless)
