---
description: Turn the advisor tool off in settings.json and the fish env block
---

Disable the Claude Code advisor tool in this repo's config. This repeats the
commit "fix(ai): `claude` disable Advisor mode" (find it with
`git log --grep='disable Advisor'` and read its diff before editing).

Edit both files and keep them in agreement:

1. `.claude/settings.json`
   - `env.CLAUDE_CODE_DISABLE_ADVISOR_TOOL` → `"1"` (add it if missing, in
     alphabetical position)
   - `env.CLAUDE_CODE_ENABLE_EXPERIMENTAL_ADVISOR_TOOL` → `"0"`
   - Leave `advisorModel` as it is. Claude Code ignores it while the tool is
     disabled, and keeping it makes `/enable-advisor` a two-line change.
2. `.config/fish/conf.d/claude-code.fish`
   - `set -gx CLAUDE_CODE_DISABLE_ADVISOR_TOOL 1`, replacing a
     `set -e CLAUDE_CODE_DISABLE_ADVISOR_TOOL` line if there is one and placed
     with the other `set -gx` lines of its section
   - `set -gx CLAUDE_CODE_ENABLE_EXPERIMENTAL_ADVISOR_TOOL 0`

Rules:

- Apart from adding that key and line, change values in place. Do not
  reorder keys or touch anything else.
- If a value is already correct, leave it and say so.
- Update the advisor rows and paragraphs in `docs/experimental.md`,
  `docs/models.md`, `docs/tools.md` and `docs/costs.md` so they describe the
  new state.

Validate and report the actual output:

- `python3 -m json.tool .claude/settings.json > /dev/null`
- `fish -n .config/fish/conf.d/claude-code.fish`
- `git status --short`

Finish by telling the user that the change applies to new sessions only. Do
not commit unless asked.

$ARGUMENTS
