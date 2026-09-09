# ********************************
# ********* Claude Code **********
# ********************************
# Structure:
# Bash, Model API / connections, Updater settings
# Privacy, IDE, Memory, Skills, Tricks / Optimizations
# Disk performance, TUI performance, TUI behavior
# Model behavior, Tool calling improvements
# Subscriptions / Accounts, Subagents

# Bash commands
set -gx BASH_DEFAULT_TIMEOUT_MS 86400000
set -gx BASH_MAX_TIMEOUT_MS 86400000

# Model API connections
set -gx API_TIMEOUT_MS 3000000
set -gx CLAUDE_CODE_PROXY_RESOLVES_HOSTS 1

# Updater settings
set -gx DISABLE_UPDATES 1
set -gx DISABLE_AUTOUPDATER 1
set -gx FORCE_AUTOUPDATE_PLUGINS 0

# Privacy
set -gx CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY 1
set -gx DISABLE_FEEDBACK_COMMAND 1
set -gx DISABLE_ERROR_REPORTING 1
set -gx DISABLE_TELEMETRY 1

# IDE
set -gx CLAUDE_CODE_AUTO_CONNECT_IDE false
set -gx CLAUDE_CODE_IDE_SKIP_AUTO_INSTALL 1
set -gx CLAUDE_CODE_IDE_SKIP_VALID_CHECK 1

# Memory
set -gx CLAUDE_CODE_DISABLE_AUTO_MEMORY 1

# Skills
set -gx CLAUDE_CODE_DISABLE_BUNDLED_SKILLS 1

# Local AI models caching
# See link for more info
# https://unsloth.ai/docs/basics/claude-code#fixing-90-slower-inference-in-claude-code
set -gx CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC 1
set -gx CLAUDE_CODE_ATTRIBUTION_HEADER 0
set -gx CLAUDE_CODE_ENABLE_TELEMETRY 0

# Disk performance
set -gx CLAUDE_CODE_DISABLE_FILE_CHECKPOINTING 1

# TUI performance
set -gx CLAUDE_CODE_DISABLE_ALTERNATE_SCREEN 0
set -gx CLAUDE_CODE_NO_FLICKER 1
set -gx CLAUDE_CODE_SIMPLE_SYSTEM_PROMPT 1

# TUI behavior
set -gx CLAUDE_CODE_ENABLE_AWAY_SUMMARY 0
set -gx CLAUDE_CODE_ENABLE_PROMPT_SUGGESTION false
set -gx CLAUDE_CODE_ENABLE_TASKS 1
set -gx CLAUDE_AGENT_SDK_DISABLE_BUILTIN_AGENTS 1
set -gx CLAUDE_CODE_ENABLE_TODO_TOOLS 1

# Model behavior
set -gx CLAUDE_CODE_DISABLE_1M_CONTEXT 1
set -gx CLAUDE_CODE_DISABLE_FAST_MODE 1
set -gx CLAUDE_CODE_ALWAYS_ENABLE_EFFORT 1

# Tool calling improvements
set -gx ENABLE_TOOL_SEARCH 1

# Subscription (Pro/Max)
set -gx DISABLE_EXTRA_USAGE_COMMAND 1

# Subagents
set -gx CLAUDE_CODE_SUBAGENT_MODEL sonnet
set -gx CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS 4
set -gx CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH 1
set -gx CLAUDE_CODE_MAX_SUBAGENTS_PER_SESSION 20
set -gx CLAUDE_CODE_SUBAGENT_MODEL_FORCE 1
