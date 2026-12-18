#!/usr/bin/env sh
set -eu

force=false
legacy_codex=false
codex_scope=user
repo_path=
opencode_scope=none
opencode_config_dir=${OPENCODE_CONFIG_DIR:-}

while [ "$#" -gt 0 ]; do
  argument=$1
  case "$argument" in
    --force) force=true ;;
    --legacy-codex) legacy_codex=true ;;
    --codex-scope)
      shift
      [ "$#" -gt 0 ] || { printf '%s\n' '--codex-scope requires user or repo' >&2; exit 2; }
      codex_scope=$1
      ;;
    --repo-path)
      shift
      [ "$#" -gt 0 ] || { printf '%s\n' '--repo-path requires a Git repository path' >&2; exit 2; }
      repo_path=$1
      ;;
    --opencode-scope)
      shift
      [ "$#" -gt 0 ] || { printf '%s\n' '--opencode-scope requires none, user or repo' >&2; exit 2; }
      opencode_scope=$1
      ;;
    --opencode-config-dir)
      shift
      [ "$#" -gt 0 ] || { printf '%s\n' '--opencode-config-dir requires a directory' >&2; exit 2; }
      opencode_config_dir=$1
      ;;
    *) printf '%s\n' "Unknown option: $argument" >&2; exit 2 ;;
  esac
  shift
done

case "$codex_scope" in user|repo) ;; *) printf '%s\n' '--codex-scope must be user or repo' >&2; exit 2 ;; esac
case "$opencode_scope" in none|user|repo) ;; *) printf '%s\n' '--opencode-scope must be none, user or repo' >&2; exit 2 ;; esac
if [ "$legacy_codex" = true ] && [ "$codex_scope" = repo ]; then
  printf '%s\n' '--legacy-codex cannot be combined with --codex-scope repo' >&2
  exit 2
fi

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ "$legacy_codex" = true ]; then
  codex_home=${CODEX_HOME:-"$HOME/.codex"}
  codex_skills_dir="$codex_home/skills"
elif [ "$codex_scope" = repo ]; then
  [ -n "$repo_path" ] || { printf '%s\n' '--repo-path is required when --codex-scope repo' >&2; exit 2; }
  repo_path=$(CDPATH= cd -- "$repo_path" && pwd)
  [ -e "$repo_path/.git" ] || { printf '%s\n' "--repo-path must point to a Git repository: $repo_path" >&2; exit 2; }
  codex_skills_dir="$repo_path/.agents/skills"
else
  codex_skills_dir=${CODEX_SKILLS_DIR:-"$HOME/.agents/skills"}
fi
if [ "$opencode_scope" = user ] && [ -z "$opencode_config_dir" ]; then
  if [ -n "${XDG_CONFIG_HOME:-}" ]; then opencode_config_dir="$XDG_CONFIG_HOME/opencode"; else opencode_config_dir="$HOME/.config/opencode"; fi
fi
if [ "$opencode_scope" = repo ]; then
  [ -n "$repo_path" ] || { printf '%s\n' '--repo-path is required when --opencode-scope repo' >&2; exit 2; }
  repo_path=$(CDPATH= cd -- "$repo_path" && pwd)
  [ -e "$repo_path/.git" ] || { printf '%s\n' "--repo-path must point to a Git repository: $repo_path" >&2; exit 2; }
fi
claude_dir=${CLAUDE_CONFIG_DIR:-"$HOME/.claude"}
codex_target="$codex_skills_dir/sovetwave"
claude_skill_target="$claude_dir/skills/sovetwave"
claude_target="$claude_dir/output-styles/sovetwave.md"
opencode_target=
if [ "$opencode_scope" = user ]; then opencode_target="$opencode_config_dir/skills/sovetwave"; fi
if [ "$opencode_scope" = repo ]; then opencode_target="$repo_path/.opencode/skills/sovetwave"; fi

canonical_target() {
  target=$1
  # Replacement moves the directory entry, not a final symlink's referent.
  if [ -L "$target" ]; then
    printf '%s\n' "Installation target is a symbolic link: $target. Use the physical path." >&2
    return 1
  fi
  if command -v realpath >/dev/null 2>&1; then
    if canonical=$(realpath -m -- "$target" 2>/dev/null); then printf '%s\n' "$canonical"; return; fi
  fi
  # The leaf may already be a regular file (Claude output style). Only cd
  # into its nearest existing directory, never into the leaf itself.
  current=$(dirname -- "$target")
  suffix="/$(basename -- "$target")"
  while [ ! -d "$current" ]; do
    if [ -e "$current" ] || [ -L "$current" ]; then return 1; fi
    parent=$(dirname -- "$current")
    name=$(basename -- "$current")
    [ "$parent" != "$current" ] || return 1
    case "$name" in
      ..) return 1 ;; # Cannot resolve a missing component followed by "..".
      .) ;;
      *) suffix="/$name$suffix" ;;
    esac
    current=$parent
  done
  current=$(CDPATH= cd -P -- "$current" 2>/dev/null && pwd -P) || return 1
  printf '%s%s\n' "${current%/}" "$suffix"
}
path_overlaps() {
  left=$1
  right=$2
  if [ "$left" = "$right" ]; then return 0; fi
  case "$left/" in "$right/"*) return 0;; esac
  case "$right/" in "$left/"*) return 0;; esac
  return 1
}
check_target_pair() {
  left=$1
  right=$2
  [ -n "$right" ] || return 0
  if path_overlaps "$left" "$right"; then
    printf '%s\n' "Installation targets overlap: $left and $right" >&2
    exit 2
  fi
}
codex_canonical=$(canonical_target "$codex_target") || { printf '%s\n' "Could not canonicalize target: $codex_target" >&2; exit 2; }
claude_skill_canonical=$(canonical_target "$claude_skill_target") || { printf '%s\n' "Could not canonicalize target: $claude_skill_target" >&2; exit 2; }
claude_canonical=$(canonical_target "$claude_target") || { printf '%s\n' "Could not canonicalize target: $claude_target" >&2; exit 2; }
opencode_canonical=
if [ -n "$opencode_target" ]; then opencode_canonical=$(canonical_target "$opencode_target") || { printf '%s\n' "Could not canonicalize target: $opencode_target" >&2; exit 2; }; fi
check_target_pair "$codex_canonical" "$claude_skill_canonical"
check_target_pair "$codex_canonical" "$claude_canonical"
check_target_pair "$codex_canonical" "$opencode_canonical"
check_target_pair "$claude_skill_canonical" "$claude_canonical"
check_target_pair "$claude_skill_canonical" "$opencode_canonical"
check_target_pair "$claude_canonical" "$opencode_canonical"

# Preflight every destination before changing any installation target.
for destination in "$codex_target" "$claude_skill_target" "$claude_target" "$opencode_target"; do
  [ -n "$destination" ] || continue
  if [ -e "$destination" ] && [ "$force" != true ]; then
    printf '%s\n' "Target exists: $destination. Run again with --force to replace it." >&2
    exit 1
  fi
done

codex_parent=$(dirname -- "$codex_target")
claude_skill_parent=$(dirname -- "$claude_skill_target")
claude_parent=$(dirname -- "$claude_target")
opencode_parent=
if [ -n "$opencode_target" ]; then opencode_parent=$(dirname -- "$opencode_target"); fi
mkdir -p "$codex_parent" "$claude_skill_parent" "$claude_parent"
stage_root=
stage_claude_skill=
stage_claude=
codex_stage=
claude_skill_stage=
claude_stage=
codex_backup=
claude_skill_backup=
claude_backup=
opencode_backup=
opencode_stage_root=
opencode_stage=
codex_installed=false
claude_skill_installed=false
claude_installed=false
opencode_installed=false
committed=false
test_fail_after=${SOVETWAVE_TEST_FAIL_AFTER:-}
cleanup_staging() {
  [ -z "$stage_root" ] || rm -rf -- "$stage_root" || true
  [ -z "$stage_claude_skill" ] || rm -rf -- "$stage_claude_skill" || true
  [ -z "$stage_claude" ] || rm -rf -- "$stage_claude" || true
  [ -z "$opencode_stage_root" ] || rm -rf -- "$opencode_stage_root" || true
}
rollback() {
  if [ "$committed" = true ]; then return; fi
  if [ "$codex_installed" = true ] && [ -e "$codex_target" ]; then rm -rf -- "$codex_target" || true; fi
  if [ "$claude_skill_installed" = true ] && [ -e "$claude_skill_target" ]; then rm -rf -- "$claude_skill_target" || true; fi
  if [ "$claude_installed" = true ] && [ -e "$claude_target" ]; then rm -rf -- "$claude_target" || true; fi
  if [ -n "$codex_backup" ] && [ -e "$codex_backup" ]; then mv -- "$codex_backup" "$codex_target" || true; fi
  if [ -n "$claude_skill_backup" ] && [ -e "$claude_skill_backup" ]; then mv -- "$claude_skill_backup" "$claude_skill_target" || true; fi
  if [ -n "$claude_backup" ] && [ -e "$claude_backup" ]; then mv -- "$claude_backup" "$claude_target" || true; fi
  if [ "$opencode_installed" = true ] && [ -e "$opencode_target" ]; then rm -rf -- "$opencode_target" || true; fi
  if [ -n "$opencode_backup" ] && [ -e "$opencode_backup" ]; then mv -- "$opencode_backup" "$opencode_target" || true; fi
  cleanup_staging
}
trap rollback EXIT
stage_root=$(mktemp -d "$codex_parent/.sovetwave-stage.XXXXXX")
stage_claude_skill=$(mktemp -d "$claude_skill_parent/.sovetwave-stage.XXXXXX")
stage_claude=$(mktemp -d "$claude_parent/.sovetwave-stage.XXXXXX")
codex_stage="$stage_root/sovetwave"
claude_skill_stage="$stage_claude_skill/sovetwave"
claude_stage="$stage_claude/sovetwave.md"
if [ -n "$opencode_target" ]; then
  mkdir -p "$opencode_parent"
  opencode_stage_root=$(mktemp -d "$opencode_parent/.sovetwave-stage.XXXXXX")
  opencode_stage="$opencode_stage_root/sovetwave"
  cp -R -- "$repo_dir/skills/sovetwave" "$opencode_stage"
fi

cp -R -- "$repo_dir/skills/sovetwave" "$codex_stage"
cp -R -- "$repo_dir/skills/sovetwave" "$claude_skill_stage"
cp -- "$repo_dir/output-styles/sovetwave.md" "$claude_stage"
test -f "$codex_stage/SKILL.md" -a -f "$claude_skill_stage/SKILL.md" -a -f "$claude_stage"

if [ -e "$codex_target" ]; then
  codex_backup="$codex_target.sovetwave-backup.$$"
  mv -- "$codex_target" "$codex_backup"
fi
if [ -e "$claude_target" ]; then
  claude_backup="$claude_target.sovetwave-backup.$$"
  mv -- "$claude_target" "$claude_backup"
fi
if [ -e "$claude_skill_target" ]; then
  claude_skill_backup="$claude_skill_target.sovetwave-backup.$$"
  mv -- "$claude_skill_target" "$claude_skill_backup"
fi
if [ -n "$opencode_target" ] && [ -e "$opencode_target" ]; then
  opencode_backup="$opencode_target.sovetwave-backup.$$"
  mv -- "$opencode_target" "$opencode_backup"
fi
mv -- "$codex_stage" "$codex_target"
codex_installed=true
if [ "$test_fail_after" = codex ]; then
  printf '%s\n' 'Injected installer failure after Codex replacement.' >&2
  exit 97
fi
mv -- "$claude_skill_stage" "$claude_skill_target"
claude_skill_installed=true
if [ "$test_fail_after" = claude-skill ]; then
  printf '%s\n' 'Injected installer failure after claude-skill replacement.' >&2
  exit 97
fi
mv -- "$claude_stage" "$claude_target"
claude_installed=true
if [ "$test_fail_after" = claude-style ]; then
  printf '%s\n' 'Injected installer failure after claude-style replacement.' >&2
  exit 97
fi
if [ -n "$opencode_target" ]; then
  mv -- "$opencode_stage" "$opencode_target"
  opencode_installed=true
  if [ "$test_fail_after" = opencode ]; then
    printf '%s\n' 'Injected installer failure after OpenCode replacement.' >&2
    exit 97
  fi
fi
committed=true
trap - EXIT
if [ -n "$codex_backup" ] && ! rm -rf -- "$codex_backup"; then printf '%s\n' "Warning: could not remove backup $codex_backup" >&2; fi
if [ -n "$claude_skill_backup" ] && ! rm -rf -- "$claude_skill_backup"; then printf '%s\n' "Warning: could not remove backup $claude_skill_backup" >&2; fi
if [ -n "$claude_backup" ] && ! rm -rf -- "$claude_backup"; then printf '%s\n' "Warning: could not remove backup $claude_backup" >&2; fi
if [ -n "$opencode_backup" ] && ! rm -rf -- "$opencode_backup"; then printf '%s\n' "Warning: could not remove backup $opencode_backup" >&2; fi
if ! cleanup_staging; then printf '%s\n' 'Warning: could not remove installer staging directory.' >&2; fi
printf '%s\n' "Installed $codex_target" "Installed $claude_skill_target" "Installed $claude_target"
[ -z "$opencode_target" ] || printf '%s\n' "Installed $opencode_target"
printf '%s\n' 'Installed Sovetwave output style. In Claude Code run /config, choose Sovetwave under Output style, then run /clear or start a new session.'
