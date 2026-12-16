# OAuth: subscription login outside Claude Code

Using a Claude subscription login (Free, Pro, Max, Ultra) in anything other
than Claude Code itself.

## Do not do it

**Routing a Claude subscription through a third-party client is prohibited,
and it can get the account banned.** That is the paid account you were trying
to get more out of.

This covers every way of doing it:

- Signing in to Claude from another coding agent or harness with a "Claude
  Pro/Max" login option, plugin or patch.
- Copying the OAuth token out of Claude Code (`~/.claude/.credentials.json`,
  the keychain, `CLAUDE_CODE_OAUTH_TOKEN`) into another tool.
- Proxies and gateways that accept subscription credentials and present them
  as an API.
- A modified or repackaged `claude` binary.

What Anthropic's
[legal and compliance page](https://code.claude.com/docs/en/legal-and-compliance)
says, in short:

- OAuth authentication is intended exclusively for subscribers, for ordinary
  use of Claude Code and other native Anthropic applications.
- Third-party developers may not offer Claude.ai login in their own
  applications, route requests through Free, Pro, Max or Ultra credentials,
  or collect, store or intermediate Claude.ai credentials or session tokens.
- Anthropic reserves the right to enforce these restrictions, and may do so
  without prior notice.

"Without prior notice" is the part that matters: there is no warning step
before an account is restricted, and a subscription is not refunded for it.

## What to use instead

| You want                                 | Use                                                                    |
| ---------------------------------------- | ---------------------------------------------------------------------- |
| Your subscription in a terminal          | The `claude` CLI, signed in with `/login`.                             |
| Your subscription in a GUI, many agents  | An ADE that runs the unmodified `claude` binary. See [ade.md](ade.md). |
| Claude in another agent or your own tool | An API key from the Claude Console, billed per token.                  |
| A cheaper model in Claude Code           | A third-party backend. See [third-party.md](third-party.md).           |

The line is the binary, not the window around it. Signing in to the
unmodified Claude Code binary with your own subscription is explicitly
allowed, including where a platform hosts Claude Code for you. An ADE that
starts `claude` and lets it handle its own login is on the right side. A tool
that asks for your Claude login itself, or reads the token, is not.

How to tell which one a tool is:

- It needs Claude Code installed, and login happens through `claude` or its
  `/login` flow: fine.
- It has its own "Sign in with Claude" for a subscription, or asks you to
  paste a token: not fine.

## What this config does about it

| Key                                               | Value  | Effect                                                                                                                        |
| ------------------------------------------------- | ------ | ----------------------------------------------------------------------------------------------------------------------------- |
| Sandbox credential defaults                       | on     | Claude Code's own sign-in tokens are hidden from sandboxed commands.                                                          |
| `sandbox.credentials.files`                       | `deny` | Auth files of other agents (`~/.codex/auth.json`, `~/.config/opencode/service.json`, `~/.pi/agent/auth.json`) are unreadable. |
| `DISABLE_LOGIN_COMMAND`, `DISABLE_LOGOUT_COMMAND` | `0`    | `/login` and `/logout` stay available, so login always goes through Anthropic's own flow.                                     |

No token is stored in this repo, and none should be:
`.claude.json` and everything under `.claude/` except `settings.json` and
`commands/` are gitignored. Claude Code also ignores
`CLAUDE_CODE_OAUTH_TOKEN` when a project or local settings file tries to set
it.

## Related

- [ade.md](ade.md), [third-party.md](third-party.md), [security.md](security.md#credentials)
- Official: [legal and compliance](https://code.claude.com/docs/en/legal-and-compliance),
  [authentication](https://code.claude.com/docs/en/authentication)
