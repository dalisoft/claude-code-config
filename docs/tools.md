# Tools

Built-in tool behaviour: shell timeouts, web fetch, concurrency, task
tracking, and Code Mode. Config lives in
[`../.claude/settings.json`](../.claude/settings.json).

## Shell

| Key                                    | Value      | Effect                                                                   |
| -------------------------------------- | ---------- | ------------------------------------------------------------------------ |
| `defaultShell`                         | `bash`     | Bash, not PowerShell, runs the commands you type with the `!` prefix.    |
| `BASH_DEFAULT_TIMEOUT_MS`              | `86400000` | A foreground command may run for 24 hours (default is 2 minutes).        |
| `BASH_MAX_TIMEOUT_MS`                  | `86400000` | The model may request up to 24 hours (default is 10 minutes).            |
| `BASH_DEFAULT_BACKGROUND_TIMEOUT_MS`   | `0`        | Background commands. Present in the binary, not in the public reference. |
| `bashOutputMaxChars`                   | `30000`    | Claude gets 30K characters inline; longer output is saved to a file.     |
| `CLAUDE_CODE_DISABLE_BACKGROUND_TASKS` | `0`        | `run_in_background` and automatic backgrounding stay available.          |
| `respondToBashCommands`                | `true`     | Claude responds to `!` shell commands you run from the prompt.           |
| `bashEditDiffEnabled`                  | `true`     | Record and show the diff of files a shell command changed in a repo.     |

The long timeouts exist for builds, test suites and training-style jobs that
would otherwise be killed mid-run. The sandbox, not the timeout, is the safety
net: see [security.md](security.md).

## Files and search

| Key                                                                    | Value   | Effect                                       |
| ---------------------------------------------------------------------- | ------- | -------------------------------------------- |
| `CLAUDE_CODE_GLOB_HIDDEN`                                              | `false` | Glob skips dotfiles.                         |
| `CLAUDE_CODE_GLOB_NO_IGNORE`                                           | `false` | Glob respects `.gitignore`.                  |
| `respectGitignore`                                                     | `true`  | `@` file autocomplete respects `.gitignore`. |
| `CLAUDE_CODE_DISABLE_FILE_MENTIONS`, `CLAUDE_CODE_DISABLE_ATTACHMENTS` | `0`     | `@` mentions expand into file content.       |

## Web

| Key                                 | Value    | Effect                                                                                    |
| ----------------------------------- | -------- | ----------------------------------------------------------------------------------------- |
| `CLAUDE_CODE_DISABLE_WEB_FETCH`     | `0`      | WebFetch stays on.                                                                        |
| `CLAUDE_CODE_WEBFETCH_CACHE_TTL_MS` | `900000` | Fetched pages are cached for 15 minutes (default).                                        |
| `CLAUDE_CODE_WEBFETCH_DEADLINE_MS`  | `300000` | A download may take 5 minutes in total (default).                                         |
| `CLAUDE_CODE_WEBFETCH_SILENCE_MS`   | `30000`  | Fail after 30 seconds without data (default).                                             |
| `skipWebFetchPreflight`             | `false`  | Keep the domain safety check. See [privacy.md](privacy.md#what-still-leaves-the-machine). |

These are pinned at their defaults on purpose: a changed upstream default then
shows up as a decision rather than a silent change.

## Concurrency and reliability

| Key                                         | Value | Effect                                                                    |
| ------------------------------------------- | ----- | ------------------------------------------------------------------------- |
| `CLAUDE_CODE_MAX_TOOL_USE_CONCURRENCY`      | `6`   | At most 6 tool calls from one reply run at once. Needs v2.1.348 or later. |
| `CLAUDE_CODE_DISABLE_STRUCTURED_OUTPUTS`    | `0`   | Structured outputs stay on.                                               |
| `CLAUDE_CODE_DISABLE_NONSTREAMING_FALLBACK` | `0`   | Fall back to a non-streaming request when a stream breaks.                |
| `CLAUDE_ENABLE_STREAM_WATCHDOG`             | `1`   | Abort streams that go idle.                                               |
| `CLAUDE_CODE_STOP_HOOK_BLOCK_CAP`           | `8`   | A Stop hook can block the end of a turn 8 times in a row (default).       |

## Task tracking

| Key                             | Value  | Effect                                                                        |
| ------------------------------- | ------ | ----------------------------------------------------------------------------- |
| `CLAUDE_CODE_ENABLE_TASKS`      | `1`    | Use the Task tools (`TaskCreate`, `TaskUpdate`, ...) rather than `TodoWrite`. |
| `CLAUDE_CODE_ENABLE_TODO_TOOLS` | `1`    | Provide task tracking on every model, not only the default list.              |
| `todoFeatureEnabled`            | `true` | Task list on. Not in the public settings reference.                           |

## Disabled tools

| Key                                                 | Value        | Effect                                                     |
| --------------------------------------------------- | ------------ | ---------------------------------------------------------- |
| `enableArtifact`, `CLAUDE_CODE_DISABLE_ARTIFACT`    | `false`, `1` | No Artifact tool; nothing is published to claude.ai.       |
| `CLAUDE_CODE_DISABLE_ADVISOR_TOOL`                  | `1`          | No advisor tool. See [models.md](models.md#advisor-model). |
| `disableWorkflows`, `CLAUDE_CODE_DISABLE_WORKFLOWS` | `true`, `1`  | No workflows. See [subagent.md](subagent.md#workflows).    |
| `CLAUDE_CODE_DISABLE_FILE_CHECKPOINTING`            | `1`          | No checkpoints for `/rewind`.                              |

## Code Mode

In Code Mode, Claude writes one piece of JavaScript that makes several tool
calls, instead of asking for each call and reading each result. It helps on
changes repeated across many files and on searches whose results need
filtering before Claude reads them.

It is **off** here: `CLAUDE_CODE_EXPERIMENTAL_CODE_MODE=0`. It has been
switched on and off several times in this repo's history, for privacy and then
for reliability. To try it, set the variable to `1` in both `settings.json`
and the shell block and start a new session. A `0` in any one place keeps it
off even when another place says `1`.

What to know before enabling:

- It is experimental and may change or be removed in any release.
- The sandbox applies to the shell commands the code runs. The JavaScript
  itself and its file, web and MCP calls run outside the sandbox.
- In auto mode the classifier reviews the code as a whole, not each command.
- You see the tool calls in the conversation; press `Ctrl+O` to read the code.

See [mcp.md](mcp.md#code-mode-with-mcp) and
[experimental.md](experimental.md#code-mode).

## Related

- [security.md](security.md), [mcp.md](mcp.md), [subagent.md](subagent.md)
- Official: [tools reference](https://code.claude.com/docs/en/tools-reference),
  [Code Mode](https://code.claude.com/docs/en/code-mode)
