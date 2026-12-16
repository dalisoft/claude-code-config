---
description: Turn Remote Control on in settings.json and the fish env block
---

Enable Claude Code Remote Control in this repo's config.

Read the history first: `git log --grep='remote.control' -i` and
`git log --grep='traffic'`. Those commits show the settings involved:
`remoteControlAtStartup`, `CLAUDE_CODE_ENABLE_REMOTE_CONTROL` and
`CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`.

The history also added `CLAUDE_CODE_DISABLE_FEATURE_FLAGS=1` and
`DISABLE_GROWTHBOOK=1` with the comment "Remote Control requires". That is
backwards: the official requirements say Remote Control is **unavailable**
while either `CLAUDE_CODE_DISABLE_FEATURE_FLAGS` or
`CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` is set. Confirm this against
<https://code.claude.com/docs/en/remote-control#requirements> before editing,
and follow the documentation if it has changed.

Edit both files and keep them in agreement:

1. `.claude/settings.json`
   - `remoteControlAtStartup` → `true`
   - `disableRemoteControl` → `false`
   - `env.CLAUDE_CODE_ENABLE_REMOTE_CONTROL` → `"1"`
   - Remove `env.CLAUDE_CODE_DISABLE_FEATURE_FLAGS`
   - Remove `env.DISABLE_GROWTHBOOK`
   - `env.CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` must be absent
2. `.config/fish/conf.d/claude-code.fish`
   - `set -gx CLAUDE_CODE_ENABLE_REMOTE_CONTROL 1`
   - `set -e CLAUDE_CODE_DISABLE_FEATURE_FLAGS`
   - `set -e DISABLE_GROWTHBOOK`
   - `set -e CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`
   - Drop the "Remote Control requires" comments from those lines.

Leave `DISABLE_TELEMETRY=1` and `DO_NOT_TRACK=1` alone. Remote Control works
with only those two set (v2.1.283 or later), and they keep telemetry off.

Rules:

- Change values in place. Do not reorder keys or touch anything else.
- If a value is already correct, leave it and say so.
- Update the Remote Control and feature-flag sections in
  `docs/experimental.md` and `docs/privacy.md` so they describe the new state,
  including the rows in "Known inconsistencies".

Validate and report the actual output:

- `python3 -m json.tool .claude/settings.json > /dev/null`
- `fish -n .config/fish/conf.d/claude-code.fish`
- `git status --short`

Finish by telling the user:

- The change applies to new sessions only.
- The privacy trade-off: feature flags are fetched from Anthropic again, so
  flag-gated behaviour can change without a config change.
- Remote Control also needs a claude.ai subscription login and the default API
  endpoint (no `ANTHROPIC_BASE_URL`).

Do not commit unless asked.

$ARGUMENTS
