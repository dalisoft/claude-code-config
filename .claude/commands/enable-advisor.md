---
description: Turn the advisor tool on in settings.json and the fish env block
---

Enable the Claude Code advisor tool in this repo's config. This is the inverse
of the commit "fix(ai): `claude` disable Advisor mode" (find it with
`git log --grep='disable Advisor'` and read its diff before editing).

Edit both files and keep them in agreement:

1. `.claude/settings.json`
   - Remove `env.CLAUDE_CODE_DISABLE_ADVISOR_TOOL`. The key did not exist
     before the disable commit, and the reference only defines the value `1`.
   - `env.CLAUDE_CODE_ENABLE_EXPERIMENTAL_ADVISOR_TOOL` → `"1"`
   - `advisorModel` must be set. Keep the current value; if it is missing, set
     `"fable"`. The advisor must rank at or above the main `model`.
2. `.config/fish/conf.d/claude-code.fish`
   - `set -e CLAUDE_CODE_DISABLE_ADVISOR_TOOL`, placed with the other
     `set -e` lines at the top of its section
   - `set -gx CLAUDE_CODE_ENABLE_EXPERIMENTAL_ADVISOR_TOOL 1`

Rules:

- Apart from the removal and the `set -e` line above, change values in
  place. Do not reorder keys or touch anything else.
- If a value is already correct, leave it and say so.
- Update the advisor rows and paragraphs in `docs/experimental.md`,
  `docs/models.md`, `docs/tools.md` and `docs/costs.md` so they describe the
  new state.

Validate and report the actual output:

- `python3 -m json.tool .claude/settings.json > /dev/null`
- `fish -n .config/fish/conf.d/claude-code.fish`
- `git status --short`

Finish by telling the user that the change applies to new sessions only, that
each consultation is extra usage on the advisor model, and that the advisor is
unavailable with a custom `ANTHROPIC_BASE_URL`. Do not commit unless asked.

$ARGUMENTS
