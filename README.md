# claude-code-config

Claude Code configuration tuned for privacy, performance and cost.

| Config version | Compatible         |
| -------------- | ------------------ |
| v2.1.346       | v2.1.333 and later |

@dalisoft's [Claude Code](https://code.claude.com/docs) configuration: one
`settings.json`, a matching fish environment block, and a guide per feature
explaining what is set and why.

The history was extracted from
[dalisoft/dotfiles](https://github.com/dalisoft/dotfiles) with the original
commit dates.

## What is here

| Path                                                                           | Purpose                                                           |
| ------------------------------------------------------------------------------ | ----------------------------------------------------------------- |
| [`.claude/settings.json`](.claude/settings.json)                               | Config of record. Every setting and env var is pinned explicitly. |
| [`.config/fish/conf.d/claude-code.fish`](.config/fish/conf.d/claude-code.fish) | The same env vars for the launching shell, grouped by topic.      |
| [`docs/`](docs)                                                                | Per-feature guides, listed below.                                 |

## Compatibility

Configuration should mostly be compatible with the last 10 releases.

| Name        | Reference                                        | Version  | Compatible         |
| ----------- | ------------------------------------------------ | -------- | ------------------ |
| Claude Code | [`.claude/settings.json`](.claude/settings.json) | v2.1.346 | v2.1.333 and later |

"Compatible" is the oldest of the last 10 releases and rolls forward with each
audit. New keys are checked against the installed binary and the official
[settings](https://code.claude.com/docs/en/settings-reference) and
[env var](https://code.claude.com/docs/en/env-vars) references before they are
pinned.

## Install

```sh
git clone https://github.com/dalisoft/claude-code-config
cd claude-code-config

# Back up an existing ~/.claude/settings.json first.
ln -s "$PWD/.claude/settings.json" ~/.claude/settings.json

# fish only
ln -s "$PWD/.config/fish/conf.d/claude-code.fish" ~/.config/fish/conf.d/claude-code.fish
```

Why both files: `settings.json` reaches every launcher (terminal, IDE, desktop
apps), while a few variables are only honoured from the launching environment.
See [docs/security.md](docs/security.md#variables-that-only-work-from-the-shell).

## Guides

| Guide                                        | Covers                                                      |
| -------------------------------------------- | ----------------------------------------------------------- |
| [docs/context.md](docs/context.md)           | Prompt caching, context window, compaction, memory          |
| [docs/models.md](docs/models.md)             | Model choice, effort, limits, subagent model, advisor model |
| [docs/tools.md](docs/tools.md)               | Built-in tools, timeouts, concurrency, Code Mode            |
| [docs/mcp.md](docs/mcp.md)                   | MCP servers, auth, tool search, Code Mode with MCP          |
| [docs/privacy.md](docs/privacy.md)           | Telemetry, OpenTelemetry, feature flags, uploads            |
| [docs/security.md](docs/security.md)         | Sandbox, shell guards, auto mode, credentials               |
| [docs/subagent.md](docs/subagent.md)         | Subagents, limits, task tools, agent teams, workflows       |
| [docs/experimental.md](docs/experimental.md) | Feature flags, Code Mode, Remote Control, agent teams       |
| [docs/third-party.md](docs/third-party.md)   | DeepSeek, GLM and local models behind this config           |
| [docs/costs.md](docs/costs.md)               | Model and context recommendations, where the tokens go      |
| [docs/ade.md](docs/ade.md)                   | T3 Code, Orca and other hosts that embed Claude Code        |
| [docs/oauth.md](docs/oauth.md)               | Why not to use a subscription login outside Claude Code     |

## Commands

Project-scoped commands in [`.claude/commands`](.claude/commands). Run them
from a Claude Code session started in this repo. Each one edits
`settings.json` and the fish block together, updates the guides, and validates
both files.

| Command            | Effect                                                                                                      |
| ------------------ | ----------------------------------------------------------------------------------------------------------- |
| `/enable-advisor`  | Turn the [advisor tool](docs/models.md#advisor-model) on.                                                   |
| `/disable-advisor` | Turn it off (the shipped state).                                                                            |
| `/enable-rc`       | Turn [Remote Control](docs/experimental.md#remote-control) on, which also re-enables feature-flag fetching. |
| `/disable-rc`      | Turn it off and stop fetching feature flags.                                                                |
| `/profile <name>`  | Apply a [plan profile](docs/costs.md#profiles): `pro`, `max5`, `max20` or `vip`.                            |

## Formatting

[Biome](https://biomejs.dev) sorts and formats JSON, and
[rumdl](https://github.com/rvben/rumdl) formats and lints Markdown. Both are
dev dependencies, installed with [Bun](https://bun.sh).

```sh
bun install
bun run format   # sort keys, format JSON and Markdown in place
bun run lint     # check only
```

On commit, [lefthook](https://lefthook.dev) runs both on the staged files
and re-stages what they fixed. `bun install` sets the hook up.

On save, the same happens in the editor: the repo ships
[`.zed/settings.json`](.zed/settings.json) and
[`.vscode/settings.json`](.vscode/settings.json). VS Code needs the two
recommended extensions; Zed needs its Biome extension and runs rumdl through
`bun x`.

## MCP auth

| Agent    | Command        | Guide                                                                             |
| -------- | -------------- | --------------------------------------------------------------------------------- |
| `claude` | `/mcp` command | [Guide](https://code.claude.com/docs/en/mcp#authenticate-with-remote-mcp-servers) |

More in [docs/mcp.md](docs/mcp.md).

## License

[MIT](LICENSE)
