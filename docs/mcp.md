# MCP

MCP servers, authentication, tool search and how Code Mode relates to them.
Config lives in [`../.claude/settings.json`](../.claude/settings.json).

This repo ships no MCP servers. It only sets the policy for servers you add
with `claude mcp add` or a project `.mcp.json`.

## Authentication

| Agent    | Command        | Guide                                                                             |
| -------- | -------------- | --------------------------------------------------------------------------------- |
| `claude` | `/mcp` command | [Guide](https://code.claude.com/docs/en/mcp#authenticate-with-remote-mcp-servers) |

Run `/mcp` in a session, pick the server, and complete the OAuth flow in the
browser. Tokens are stored by Claude Code outside this repo.

## Which servers load

| Key                                                    | Value   | Effect                                                                       |
| ------------------------------------------------------ | ------- | ---------------------------------------------------------------------------- |
| `enableAllProjectMcpServers`                           | `false` | Servers from a project `.mcp.json` need approval, one by one.                |
| `enabledMcpjsonServers` / `disabledMcpjsonServers`     | `[]`    | No project server is pre-approved or pre-rejected.                           |
| `ENABLE_CLAUDEAI_MCP_SERVERS`                          | `false` | Do not fetch the connectors configured on your claude.ai account.            |
| `disableClaudeAiConnectors`                            | `false` | The settings-file switch for the same thing; the env var does the work here. |
| `allowAllClaudeAiMcps`                                 | `false` | Managed-settings key, no effect in user settings.                            |
| `allowClaudeInChromeWithManagedMcp`                    | `false` | Same.                                                                        |
| `syncClaudeAiPlugins`, `syncClaudeAiSkills`            | `false` | Do not download plugins or skills enabled on claude.ai.                      |
| `CLAUDE_CODE_DISABLE_OFFICIAL_MARKETPLACE_AUTOINSTALL` | `1`     | Do not register the official plugin marketplace automatically.               |

The intent: the only MCP servers in a session are the ones added on this
machine, on purpose.

## Tool search

`ENABLE_TOOL_SEARCH=1` defers MCP tool definitions. Claude sees tool names and
loads a tool's full schema only when it needs it. With several servers
connected this saves a large, fixed chunk of every request and keeps the
cached prefix stable; see [context.md](context.md#prompt-caching).

Two things turn tool search off regardless of this variable:

- `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1`. `settings.json` has `0`, but the
  fish block sets `1`. Keep the two in agreement; see
  [experimental.md](experimental.md#known-inconsistencies).
- A gateway or third-party backend that rejects the beta header. Use
  `ENABLE_TOOL_SEARCH=false` there to load all tools upfront; see
  [third-party.md](third-party.md).

## Startup and long calls

| Key                                       | Value | Effect                                                                         |
| ----------------------------------------- | ----- | ------------------------------------------------------------------------------ |
| `CLAUDE_CODE_MCP_STARTUP_WAIT_MS`         | `0`   | A non-interactive session does not wait for servers that are still connecting. |
| `CLAUDE_CODE_DISABLE_MCP_TASK_BACKGROUND` | `0`   | Long MCP tasks may move to the background.                                     |

With a wait of `0`, the first turn of a `claude -p` run can start before a
slow server is ready. Raise it if a script depends on an MCP tool in its first
turn.

## Code Mode with MCP

Code Mode lets Claude call tools, MCP tools included, from JavaScript, so a
chain of MCP calls becomes one step and only the final result enters context.
It is off here (`CLAUDE_CODE_EXPERIMENTAL_CODE_MODE=0`). If you enable it,
note that MCP calls made from code run outside the sandbox, like any other MCP
call. See [tools.md](tools.md#code-mode).

## Sandbox and MCP

The sandbox in [security.md](security.md) covers shell commands. MCP servers
are separate processes and are not sandboxed by it, so only add servers you
trust.

## Related

- [tools.md](tools.md), [security.md](security.md), [privacy.md](privacy.md)
- Official: [MCP](https://code.claude.com/docs/en/mcp)
