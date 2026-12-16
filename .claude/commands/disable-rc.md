---
description: Turn Remote Control off in settings.json and the fish env block
---

Disable Claude Code Remote Control in this repo's config, and return to the
stricter privacy posture where feature flags are not fetched.

Read the history first: `git log --grep='remote.control' -i` and
`git log --grep='tuning privacy'`. Those commits show the settings involved.

Edit both files and keep them in agreement:

1. `.claude/settings.json`
   - `remoteControlAtStartup` → `false`
   - `env.CLAUDE_CODE_ENABLE_REMOTE_CONTROL` → `"0"`
   - `env.CLAUDE_CODE_DISABLE_FEATURE_FLAGS` → `"1"` (add it if missing, in
     alphabetical position)
   - `env.DISABLE_GROWTHBOOK` → `"1"` (add it if missing, in alphabetical
     position)
   - Leave `disableRemoteControl` at `false`, so `/remote-control` can still
     be tried by hand in a session.
2. `.config/fish/conf.d/claude-code.fish`
   - `set -gx CLAUDE_CODE_ENABLE_REMOTE_CONTROL 0`
   - `set -gx CLAUDE_CODE_DISABLE_FEATURE_FLAGS 1`
   - `set -gx DISABLE_GROWTHBOOK 1`
   - Drop any "Remote Control requires" comment from those lines.

Do not set `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`. It was removed on
purpose so that live usage statistics keep working (see
`git log --grep='live stats'`).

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

Finish by telling the user that the change applies to new sessions only, and
that with feature flags off these are unavailable too: messaging sessions on
other machines, `claude import`, `/skill-doctor` and `/restart`.

Do not commit unless asked.

$ARGUMENTS
