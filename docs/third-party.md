# Third-party and local models

Running Claude Code against DeepSeek, GLM (Z.ai) or a local model, and which
parts of this config matter when you do. Config lives in
[`../.claude/settings.json`](../.claude/settings.json).

The config targets a Claude subscription. Nothing in it points at another
provider; several settings exist so that switching to one works without
surprises.

## How it works

Claude Code speaks the Anthropic Messages API. Any backend that exposes an
Anthropic-compatible endpoint can stand in:

| Variable                         | Purpose                                       |
| -------------------------------- | --------------------------------------------- |
| `ANTHROPIC_BASE_URL`             | The endpoint.                                 |
| `ANTHROPIC_AUTH_TOKEN`           | Sent as `Authorization: Bearer ...`.          |
| `ANTHROPIC_DEFAULT_OPUS_MODEL`   | Model ID the `opus` alias resolves to.        |
| `ANTHROPIC_DEFAULT_SONNET_MODEL` | Model ID the `sonnet` alias resolves to.      |
| `ANTHROPIC_DEFAULT_HAIKU_MODEL`  | Model ID for `haiku` and background requests. |
| `CLAUDE_CODE_MAX_CONTEXT_TOKENS` | The model's real context window.              |

This config selects models by alias (`model: opus`, subagents forced to
`sonnet`), so mapping the three aliases is enough: the main conversation goes
to whatever you map `opus` to, and subagents to whatever you map `sonnet` to.

## Keep it per launch

Do not put a provider in `settings.json` or the fish block; that would move
every session off the subscription. Use a separate settings file per provider
and pass it with `--settings`, which overrides user settings for that launch:

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "<provider endpoint>",
    "ANTHROPIC_DEFAULT_OPUS_MODEL": "<strong model id>",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "<fast model id>",
    "ANTHROPIC_DEFAULT_HAIKU_MODEL": "<fast model id>",
    "CLAUDE_CODE_MAX_CONTEXT_TOKENS": "<model window>",
    "CLAUDE_CODE_AUTO_COMPACT_WINDOW": "<about 75% of the window, at least 100000>",
    "CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS": "1",
    "ENABLE_TOOL_SEARCH": "false"
  },
  "permissions": { "defaultMode": "default" },
  "remoteControlAtStartup": false
}
```

```fish
function claude-deepseek
    ANTHROPIC_AUTH_TOKEN=$DEEPSEEK_API_KEY claude --settings ~/.claude/providers/deepseek.json $argv
end
```

The API key stays in the shell (or a secret manager), never in a file in this
repo.

## Providers

Endpoints and model IDs change; confirm them in the provider's own
documentation before use.

| Provider             | Endpoint                             | Notes                                                                    |
| -------------------- | ------------------------------------ | ------------------------------------------------------------------------ |
| DeepSeek             | `https://api.deepseek.com/anthropic` | Map `opus` to the reasoning model, `sonnet`/`haiku` to the chat model.   |
| GLM (Z.ai)           | `https://api.z.ai/api/anthropic`     | The coding plan uses the same endpoint with its own key.                 |
| Ollama               | `http://localhost:11434`             | Recent versions serve the Anthropic API directly; any token value works. |
| llama.cpp, LM Studio | the local server's address           | Both expose an Anthropic-compatible `/v1/messages`.                      |

For a backend that only speaks the OpenAI API, put a translating gateway such
as LiteLLM in between and point `ANTHROPIC_BASE_URL` at the gateway.

## What in this config matters

| Setting                                                        | Value here | On a third-party backend                                                                                                     |
| -------------------------------------------------------------- | ---------- | ---------------------------------------------------------------------------------------------------------------------------- |
| `API_TIMEOUT_MS`                                               | `3000000`  | Already generous. Local models can take minutes to start answering.                                                          |
| `CLAUDE_CODE_ATTRIBUTION_HEADER`                               | `0`        | Keep. See prompt caching below.                                                                                              |
| `CLAUDE_CODE_ALWAYS_ENABLE_EFFORT`                             | `1`        | Sends the effort parameter for unknown model IDs. Set `0` if the backend rejects it.                                         |
| `CLAUDE_CODE_AUTO_COMPACT_WINDOW`                              | `400000`   | Too large for most of these models. Lower it per launch.                                                                     |
| `CLAUDE_CODE_DISABLE_UNKNOWN_MODEL_WINDOW_ENFORCEMENT`         | `0`        | Claude Code assumes a window for IDs it does not know, up to 1M. Give it the real one with `CLAUDE_CODE_MAX_CONTEXT_TOKENS`. |
| `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS`                       | `0`        | Set `1` when the backend rejects `anthropic-beta` headers or unknown fields.                                                 |
| `ENABLE_TOOL_SEARCH`                                           | `1`        | Depends on a beta. Set `false` to load MCP tools upfront.                                                                    |
| `CLAUDE_CODE_DISABLE_THINKING`, `DISABLE_INTERLEAVED_THINKING` | `0`        | Set `1` if the backend rejects the `thinking` parameter.                                                                     |
| `CLAUDE_CODE_DISABLE_NONSTREAMING_FALLBACK`                    | `0`        | Set `1` if a proxy makes the fallback run tools twice.                                                                       |
| `CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY`                   | `0`        | Set `1` to fill `/model` from the gateway's `/v1/models`.                                                                    |
| `CLAUDE_CODE_GATEWAY_HINT_HEADERS`                             | `0`        | No `x-claude-code-*` hint headers are sent.                                                                                  |
| `CLAUDE_CODE_PROXY_RESOLVES_HOSTS`                             | `1`        | An HTTP proxy, if any, does the DNS resolution.                                                                              |
| `promptCacheTtl`                                               | `1h`       | Only meaningful where the backend implements Anthropic-style caching.                                                        |
| `fallbackModel`                                                | `[sonnet]` | Falls back to whatever `sonnet` is mapped to.                                                                                |

Unavailable with a custom `ANTHROPIC_BASE_URL`: Remote Control and the advisor
tool. Auto mode relies on a Claude classifier, so on a non-Claude backend
treat it as unavailable: use the default permission mode and let the
[sandbox](security.md#sandbox) do the work, as in the example above.

## Prompt caching

Local servers cache by prompt prefix: if the start of the prompt changes, the
whole prompt is processed again. Claude Code's attribution block sits at the
start of the system prompt and carries a prompt fingerprint, which defeats
that cache and makes local inference far slower.
`CLAUDE_CODE_ATTRIBUTION_HEADER=0` removes the block. Background on the effect:
[Unsloth's note on slow inference in Claude Code](https://unsloth.ai/docs/basics/claude-code#fixing-90-slower-inference-in-claude-code).

The same reasoning applies to the git status snapshot, which this config also
removes (`CLAUDE_CODE_DISABLE_GIT_INSTRUCTIONS=1`). See
[context.md](context.md#prompt-caching).

## Local models

Useful settings on the serving side, from the same dotfiles this repo was
extracted from (Ollama):

```fish
set -gx OLLAMA_FLASH_ATTENTION 1
set -gx OLLAMA_KV_CACHE_TYPE q8_0
set -gx OLLAMA_KEEP_ALIVE 5m
set -gx OLLAMA_MAX_LOADED_MODELS 1
set -gx OLLAMA_NUM_PARALLEL 1
set -gx OLLAMA_HOST "127.0.0.1"
```

`OLLAMA_NUM_PARALLEL 1` means one request at a time, so also lower
`CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS` to `1` for local runs, or subagents
queue behind each other. Claude Code's system prompt and tool definitions are
large; give the model a context of at least 32K, more if the hardware allows.

## Related

- [models.md](models.md), [context.md](context.md), [costs.md](costs.md#third-party-models)
- Official: [LLM gateway](https://code.claude.com/docs/en/llm-gateway),
  [gateway protocol](https://code.claude.com/docs/en/llm-gateway-protocol)
