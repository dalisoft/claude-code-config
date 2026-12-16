# Security

The sandbox around shell commands, the guards on destructive commands, and
auto mode. Config lives in
[`../.claude/settings.json`](../.claude/settings.json).

The model: Claude works without permission prompts (auto mode), and the OS
sandbox limits what a command can reach if a decision turns out wrong.

## Sandbox

| Key                                 | Value                | Effect                                                                                                       |
| ----------------------------------- | -------------------- | ------------------------------------------------------------------------------------------------------------ |
| `sandbox.enabled`                   | `true`               | Shell commands run inside the OS sandbox (Seatbelt on macOS).                                                |
| `sandbox.failIfUnavailable`         | `true`               | Refuse to start rather than run unsandboxed when the sandbox cannot start.                                   |
| `sandbox.autoAllowBashIfSandboxed`  | `true`               | Sandboxed commands run without a permission prompt.                                                          |
| `sandbox.allowUnsandboxedCommands`  | `true`               | Claude may retry a blocked command outside the sandbox. That retry goes through the normal permission check. |
| `sandbox.excludedCommands`          | `docker *`, `pnpm *` | These always run outside the sandbox.                                                                        |
| `sandbox.enableWeakerNestedSandbox` | `false`              | No weakened mode for nested containers.                                                                      |
| `sandbox.allowAppleEvents`          | `false`              | Commands cannot script other macOS apps.                                                                     |

For a stricter setup set `allowUnsandboxedCommands` to `false`; nothing then
leaves the sandbox except the excluded commands.

`docker` and `pnpm` are excluded because they do not work inside it. That is a
real gap: anything a `pnpm` script does runs unsandboxed. Remove them if you
do not need them.

### Filesystem

| Key          | Value                        | Effect                                                            |
| ------------ | ---------------------------- | ----------------------------------------------------------------- |
| `allowWrite` | `~/.gnupg`, `~/Library/pnpm` | Extra writable paths, on top of the project and temp directories. |
| `denyRead`   | `~/.ssh`                     | SSH keys are unreadable.                                          |
| `denyWrite`  | `/etc`, `~/.ssh`             | Never writable.                                                   |

`~/.gnupg` is writable so signed commits work: `gpg` needs its lock files and
its agent socket (below).

### Network

| Key                 | Value                                                                    |
| ------------------- | ------------------------------------------------------------------------ |
| `allowedDomains`    | `*.npmjs.org`, `github.com`, `*.github.com`, `raw.githubusercontent.com` |
| `allowUnixSockets`  | `~/.gnupg/S.gpg-agent`, `~/.gnupg/S.keyboxd`                             |
| `allowLocalBinding` | `true`, so dev servers can bind local ports                              |

Other hosts are refused by the sandbox proxy. Add a domain here when a tool
needs one permanently.

### Credentials

| Entry                             | Mode   | Effect                                                                                             |
| --------------------------------- | ------ | -------------------------------------------------------------------------------------------------- |
| `GITHUB_TOKEN`                    | `mask` | Commands see a placeholder; the proxy injects the real value only on requests to `api.github.com`. |
| `NPM_TOKEN`                       | `deny` | Removed from the environment of sandboxed commands.                                                |
| `~/.codex/auth.json`              | `deny` | Unreadable.                                                                                        |
| `~/.config/opencode/service.json` | `deny` | Unreadable.                                                                                        |
| `~/.pi/agent/auth.json`           | `deny` | Unreadable.                                                                                        |

Claude Code also hides common credential locations by default (SSH, cloud
provider CLIs and similar). `mask` entries are honoured only from user
settings, managed settings or `--settings`, not from a project file.

### Per-project override

To switch the sandbox off for one trusted repo, put this in that repo's
`.claude/settings.local.json`, which is gitignored:

```json
{
  "sandbox": {
    "autoAllowBashIfSandboxed": false,
    "enabled": false
  }
}
```

Commands then prompt again instead of being auto-allowed.

## Shell guards

Independent of the sandbox, Claude Code checks recursive removals of critical
paths. All of these guards are left **on**:

| Key                                           | Value | Guard                                                                              |
| --------------------------------------------- | ----- | ---------------------------------------------------------------------------------- |
| `CLAUDE_CODE_DISABLE_DANGEROUS_RM_TIMEOUT`    | `0`   | Time limit and denial on critical-path removals in `auto` and `bypassPermissions`. |
| `CLAUDE_CODE_DISABLE_INLINE_SHELL_RM_PROMPT`  | `0`   | Scripts passed with `bash -c '...'` are read for such removals.                    |
| `CLAUDE_CODE_DISABLE_SUBSTITUTION_RM_PROMPT`  | `0`   | `rm -rf "$(...)"` with a computed target.                                          |
| `CLAUDE_CODE_DISABLE_MOUNTED_DRIVE_RM_PROMPT` | `0`   | Prompt for paths on mounted drives such as `/Volumes/USB`.                         |

Other shell-related switches:

| Key                                                     | Value   | Effect                                                                                        |
| ------------------------------------------------------- | ------- | --------------------------------------------------------------------------------------------- |
| `permissions.allow` / `ask` / `deny`                    | `[]`    | No static rules. Add `deny` rules for commands that must never run; they apply in every mode. |
| `disableSkillShellExecution`                            | `false` | Skills and custom commands may run inline shell blocks.                                       |
| `disableAllHooks`                                       | `false` | Hooks run; none are defined here.                                                             |
| `CLAUDE_CODE_GLOB_HIDDEN`, `CLAUDE_CODE_GLOB_NO_IGNORE` | `false` | Glob skips dotfiles and gitignored files, where secrets tend to live.                         |

### Variables that only work from the shell

Claude Code ignores some variables in a settings `env` block, because a
settings file should not be able to switch them: the four `rm` guards above,
`CLAUDE_CODE_RESTRICTED` and `CLAUDE_CODE_DISABLE_ULTRAREVIEW_TRUST_CHECK`.
They only count in the environment that launches `claude`. This is why
[`claude-code.fish`](../.config/fish/conf.d/claude-code.fish) exists alongside
`settings.json`, and why it uses `set -e` for them: the guards are explicitly
unset, so nothing inherited from elsewhere can disable them.

## Auto mode

| Key                                        | Value       | Effect                                                         |
| ------------------------------------------ | ----------- | -------------------------------------------------------------- |
| `permissions.defaultMode`                  | `auto`      | A classifier decides on actions instead of prompting.          |
| `CLAUDE_CODE_AUTO_MODE_SERVER`             | `1`         | Ask the server to review actions as part of the model request. |
| `useAutoModeDuringPlan`                    | `false`     | Plan mode does not use the classifier for shell commands.      |
| `permissions.disableBypassPermissionsMode` | `disable`   | `bypassPermissions` cannot be entered at all.                  |
| `skipDangerousModePermissionPrompt`        | `false`     | The confirmation dialog for that mode is never skipped.        |
| `dialogExpiry`, `askUserQuestionTimeout`   | `5m`, `60s` | Unanswered dialogs and questions time out.                     |

Auto mode is a judgement, not a boundary. It reduces prompts; the sandbox is
what limits damage. Keep both on. To tell the classifier about hosts and repos
you trust, add an `autoMode` block in user settings.

## Isolation between sessions

| Key                           | Value     | Effect                                                                               |
| ----------------------------- | --------- | ------------------------------------------------------------------------------------ |
| `crossSessionInbound`         | `refuse`  | Other sessions cannot message this one.                                              |
| `isolatePeerMachines`         | `false`   | No extra approval step for cross-machine messages (they are refused inbound anyway). |
| `enableAllProjectMcpServers`  | `false`   | A cloned repo cannot add MCP servers without approval.                               |
| `disableDeepLinkRegistration` | `disable` | No `claude-cli://` links from other apps.                                            |
| `disableSideloadFlags`        | `false`   | `--plugin-dir`, `--agents`, `--mcp-config` stay usable.                              |

## Related

- [privacy.md](privacy.md), [mcp.md](mcp.md), [tools.md](tools.md#code-mode)
- Official: [sandboxing](https://code.claude.com/docs/en/sandboxing),
  [permission modes](https://code.claude.com/docs/en/permission-modes)
