#!/usr/bin/env sh
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT

user_skills="$work_dir/user-skills"
user_claude="$work_dir/user-claude"
opencode_user_codex="$work_dir/opencode-user-codex"
opencode_user_claude="$work_dir/opencode-user-claude"
opencode_user_config="$work_dir/opencode-user-config"
xdg_config_home="$work_dir/xdg-config"

assert_target_rejected() {
  if message=$(CODEX_SKILLS_DIR="$1" CLAUDE_CONFIG_DIR="$work_dir/collision-claude" OPENCODE_CONFIG_DIR="$2" \
      sh "$repo_root/install.sh" --opencode-scope user --force 2>&1); then
    echo "expected rejection before staging: $1, $2" >&2
    exit 1
  fi
  case "$message" in
    "${3:-Installation targets overlap:}"*) ;;
    *) echo "unexpected rejection: $message" >&2; exit 1 ;;
  esac
  test ! -e "$work_dir/collision-claude"
}

CODEX_SKILLS_DIR="$user_skills" CLAUDE_CONFIG_DIR="$user_claude" sh "$repo_root/install.sh"
test -f "$user_skills/sovetwave/SKILL.md"
test -f "$user_claude/skills/sovetwave/SKILL.md"
test -f "$user_claude/output-styles/sovetwave.md"

if CODEX_SKILLS_DIR="$user_skills" CLAUDE_CONFIG_DIR="$user_claude" sh "$repo_root/install.sh"; then
  echo "second user-scope installation unexpectedly succeeded" >&2
  exit 1
fi

CODEX_SKILLS_DIR="$user_skills" CLAUDE_CONFIG_DIR="$user_claude" sh "$repo_root/install.sh" --force
test -f "$user_skills/sovetwave/scripts/select_voice_cards.py"
test -f "$user_claude/skills/sovetwave/scripts/select_voice_cards.py"

printf '%s\n' 'sentinel' > "$user_skills/sovetwave/.installer-sentinel"
printf '%s\n' 'claude-skill-sentinel' > "$user_claude/skills/sovetwave/.installer-sentinel"
style_target="$user_claude/output-styles/sovetwave.md"
  printf '%s\n' 'old-style-sentinel' > "$style_target"
  for failure_point in codex claude-skill claude-style; do
  if SOVETWAVE_TEST_FAIL_AFTER="$failure_point" CODEX_SKILLS_DIR="$user_skills" CLAUDE_CONFIG_DIR="$user_claude" sh "$repo_root/install.sh" --force; then
    echo "injected $failure_point installer failure unexpectedly succeeded" >&2
    exit 1
  fi
  test -f "$user_skills/sovetwave/.installer-sentinel"
  grep -qx 'claude-skill-sentinel' "$user_claude/skills/sovetwave/.installer-sentinel"
    grep -qx 'old-style-sentinel' "$style_target"
  if find "$user_skills" "$user_claude" -type d -name '.sovetwave-stage*' -print -quit | grep -q .; then
    echo "staging directory survived rollback" >&2
    exit 1
  fi
done

CODEX_SKILLS_DIR="$opencode_user_codex" CLAUDE_CONFIG_DIR="$opencode_user_claude" sh "$repo_root/install.sh" --opencode-scope user --opencode-config-dir "$opencode_user_config"
test -f "$opencode_user_config/skills/sovetwave/SKILL.md"
test -f "$opencode_user_codex/sovetwave/SKILL.md"

OPENCODE_CONFIG_DIR= CODEX_SKILLS_DIR="$work_dir/xdg-codex" CLAUDE_CONFIG_DIR="$work_dir/xdg-claude" XDG_CONFIG_HOME="$xdg_config_home" sh "$repo_root/install.sh" --opencode-scope user
test -f "$xdg_config_home/opencode/skills/sovetwave/SKILL.md"

collision_root="$work_dir/collision"
mkdir -p "$collision_root/real" "$work_dir/no-realpath"
ln -s "$collision_root/real" "$collision_root/link"
# Shadow realpath with a command that fails, including for existing files.
ln -s /usr/bin/false "$work_dir/no-realpath/realpath"
(
  cd "$collision_root"
  for mode in native fallback; do
    if [ "$mode" = fallback ]; then
      export PATH="$work_dir/no-realpath:$PATH"
      if realpath -m . >/dev/null 2>&1; then exit 1; fi
      CODEX_SKILLS_DIR="$user_skills" CLAUDE_CONFIG_DIR="$user_claude" sh "$repo_root/install.sh" --force
      cmp "$style_target" "$repo_root/output-styles/sovetwave.md"
    fi
    assert_target_rejected ./real/skills "$collision_root/real"
    assert_target_rejected ./real/skills "$collision_root/real/skills/sovetwave/child"
    assert_target_rejected ./real/skills "$collision_root/link"
    assert_target_rejected "$opencode_user_config/skills" "$opencode_user_config"
    test ! -e "$collision_root/real/skills"
  done
  ln -s "$opencode_user_config/skills/sovetwave" ./real/sovetwave
  assert_target_rejected ./real "$opencode_user_config" 'Installation target is a symbolic link:'
  test -L ./real/sovetwave
)

target_repo="$work_dir/target-repo"
repo_claude="$work_dir/repo-claude"
mkdir -p "$target_repo/.git"
CLAUDE_CONFIG_DIR="$repo_claude" sh "$repo_root/install.sh" --codex-scope repo --opencode-scope repo --repo-path "$target_repo"
test -f "$target_repo/.agents/skills/sovetwave/SKILL.md"
test -f "$repo_claude/skills/sovetwave/SKILL.md"
test -f "$target_repo/.opencode/skills/sovetwave/SKILL.md"

if CLAUDE_CONFIG_DIR="$repo_claude" sh "$repo_root/install.sh" --codex-scope repo --opencode-scope repo --repo-path "$target_repo"; then
  echo "second repo-scope installation unexpectedly succeeded" >&2
  exit 1
fi

CLAUDE_CONFIG_DIR="$repo_claude" sh "$repo_root/install.sh" --codex-scope repo --opencode-scope repo --repo-path "$target_repo" --force
test -f "$target_repo/.agents/skills/sovetwave/references/voice-core.md"

repo_codex_sentinel="$target_repo/.agents/skills/sovetwave/.installer-sentinel"
repo_claude_sentinel="$repo_claude/skills/sovetwave/.installer-sentinel"
repo_style_target="$repo_claude/output-styles/sovetwave.md"
repo_opencode_target="$target_repo/.opencode/skills/sovetwave"
printf '%s\n' 'repo-codex-sentinel' > "$repo_codex_sentinel"
printf '%s\n' 'repo-claude-sentinel' > "$repo_claude_sentinel"
printf '%s\n' 'repo-style-sentinel' > "$repo_style_target"
printf '%s\n' 'repo-opencode-sentinel' > "$repo_opencode_target/.installer-sentinel"

if SOVETWAVE_TEST_FAIL_AFTER=opencode CLAUDE_CONFIG_DIR="$repo_claude" sh "$repo_root/install.sh" --codex-scope repo --opencode-scope repo --repo-path "$target_repo" --force; then
  echo 'injected OpenCode installer failure unexpectedly succeeded' >&2
  exit 1
fi
grep -qx 'repo-codex-sentinel' "$repo_codex_sentinel"
grep -qx 'repo-claude-sentinel' "$repo_claude_sentinel"
grep -qx 'repo-style-sentinel' "$repo_style_target"
grep -qx 'repo-opencode-sentinel' "$repo_opencode_target/.installer-sentinel"
if find "$target_repo" "$repo_claude" -type d -name '.sovetwave-stage*' -print -quit | grep -q .; then
  echo 'OpenCode rollback left a staging directory' >&2
  exit 1
fi
