$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$temporaryRoot = if ([string]::IsNullOrWhiteSpace($env:RUNNER_TEMP)) { [System.IO.Path]::GetTempPath() } else { $env:RUNNER_TEMP }
$workDir = Join-Path $temporaryRoot ('sovetwave-installer-' + [guid]::NewGuid().ToString('N'))
$userSkills = Join-Path $workDir 'user-skills'
$userClaude = Join-Path $workDir 'user-claude'
$targetRepo = Join-Path $workDir 'target-repo'
$repoClaude = Join-Path $workDir 'repo-claude'
$opencodeUserCodex = Join-Path $workDir 'opencode-user-codex'
$opencodeUserClaude = Join-Path $workDir 'opencode-user-claude'
$opencodeUserConfig = Join-Path $workDir 'opencode-user-config'
$xdgConfigHome = Join-Path $workDir 'xdg-config'

try {
    New-Item -ItemType Directory -Force -Path (Join-Path $targetRepo '.git') | Out-Null

    $previousSkillsDir = $env:CODEX_SKILLS_DIR
    $env:CODEX_SKILLS_DIR = $userSkills
    try {
        & (Join-Path $repoRoot 'install.ps1') -ClaudeHome $userClaude
        if (-not (Test-Path -LiteralPath (Join-Path $userSkills 'sovetwave\SKILL.md'))) { throw 'User-scope skill was not installed.' }
        if (-not (Test-Path -LiteralPath (Join-Path $userClaude 'skills\sovetwave\SKILL.md'))) { throw 'Standalone Claude skill was not installed.' }
        if (-not (Test-Path -LiteralPath (Join-Path $userClaude 'output-styles\sovetwave.md'))) { throw 'Claude output style was not installed.' }

        $rejected = $false
        try { & (Join-Path $repoRoot 'install.ps1') -ClaudeHome $userClaude } catch { $rejected = $true }
        if (-not $rejected) { throw 'Second user-scope installation unexpectedly succeeded.' }

        & (Join-Path $repoRoot 'install.ps1') -ClaudeHome $userClaude -Force
        if (-not (Test-Path -LiteralPath (Join-Path $userSkills 'sovetwave\scripts\select_voice_cards.py'))) { throw 'Forced user-scope installation is incomplete.' }
        if (-not (Test-Path -LiteralPath (Join-Path $userClaude 'skills\sovetwave\scripts\select_voice_cards.py'))) { throw 'Forced Claude skill installation is incomplete.' }

        Set-Content -LiteralPath (Join-Path $userSkills 'sovetwave\.installer-sentinel') -Value 'codex-sentinel'
        $claudeSkillSentinel = Join-Path $userClaude 'skills\sovetwave\.installer-sentinel'
        Set-Content -LiteralPath $claudeSkillSentinel -Value 'claude-skill-sentinel'
        $styleTarget = Join-Path $userClaude 'output-styles\sovetwave.md'
        Set-Content -LiteralPath $styleTarget -Value 'old-style-sentinel'
        foreach ($failurePoint in @('codex', 'claude-skill', 'claude-style')) {
            $previousFailure = $env:SOVETWAVE_TEST_FAIL_AFTER
            $env:SOVETWAVE_TEST_FAIL_AFTER = $failurePoint
            $injectedFailure = $false
            try { & (Join-Path $repoRoot 'install.ps1') -ClaudeHome $userClaude -Force } catch { $injectedFailure = $true }
            finally { $env:SOVETWAVE_TEST_FAIL_AFTER = $previousFailure }
            if (-not $injectedFailure) { throw "Injected $failurePoint failure unexpectedly succeeded." }
            if (-not (Test-Path -LiteralPath (Join-Path $userSkills 'sovetwave\.installer-sentinel'))) { throw "Rollback did not restore the previous Codex installation after $failurePoint." }
            if ((Get-Content -LiteralPath $claudeSkillSentinel -Raw) -notmatch '^claude-skill-sentinel\s*$') { throw "Rollback did not restore the previous Claude skill after $failurePoint." }
              if ((Get-Content -LiteralPath $styleTarget -Raw) -notmatch '^old-style-sentinel\s*$') { throw "Rollback did not restore the previous Claude style after $failurePoint." }
              $staging = Get-ChildItem -LiteralPath $userSkills, $userClaude -Recurse -Force -Directory -ErrorAction SilentlyContinue | Where-Object Name -like '.sovetwave-stage-*'
            if ($staging) { throw "Staging directory survived $failurePoint rollback." }
        }
    }
    finally {
        $env:CODEX_SKILLS_DIR = $previousSkillsDir
    }

    & (Join-Path $repoRoot 'install.ps1') -CodexSkillsHome $opencodeUserCodex -ClaudeHome $opencodeUserClaude -OpenCodeScope User -OpenCodeConfigHome $opencodeUserConfig
    if (-not (Test-Path -LiteralPath (Join-Path $opencodeUserConfig 'skills\sovetwave\SKILL.md'))) { throw 'User-scope OpenCode skill was not installed.' }
    if (-not (Test-Path -LiteralPath (Join-Path $opencodeUserCodex 'sovetwave\SKILL.md'))) { throw 'User-scope OpenCode installation changed the Codex target unexpectedly.' }

    $previousXdg = $env:XDG_CONFIG_HOME
    $env:XDG_CONFIG_HOME = $xdgConfigHome
    try { & (Join-Path $repoRoot 'install.ps1') -CodexSkillsHome (Join-Path $workDir 'xdg-codex') -ClaudeHome (Join-Path $workDir 'xdg-claude') -OpenCodeScope User }
    finally { $env:XDG_CONFIG_HOME = $previousXdg }
    if (-not (Test-Path -LiteralPath (Join-Path $xdgConfigHome 'opencode\skills\sovetwave\SKILL.md'))) { throw 'XDG_CONFIG_HOME was not used for the default OpenCode user target.' }

    $collisionRoot = Join-Path $workDir 'collision'
    New-Item -ItemType Directory -Force -Path $collisionRoot | Out-Null
    $collision = $false
    try { & (Join-Path $repoRoot 'install.ps1') -CodexSkillsHome (Join-Path $collisionRoot 'shared\skills') -ClaudeHome (Join-Path $workDir 'collision-claude') -OpenCodeScope User -OpenCodeConfigHome (Join-Path $collisionRoot 'shared') } catch { $collision = $true }
    if (-not $collision) { throw 'Overlapping installation targets unexpectedly succeeded.' }
    if (Test-Path -LiteralPath (Join-Path $collisionRoot 'shared\skills\sovetwave')) { throw 'Overlapping target was created before rejection.' }

    & (Join-Path $repoRoot 'install.ps1') -CodexScope Repo -RepoPath $targetRepo -ClaudeHome $repoClaude -OpenCodeScope Repo
    if (-not (Test-Path -LiteralPath (Join-Path $targetRepo '.agents\skills\sovetwave\SKILL.md'))) { throw 'Repo-scope skill was not installed.' }
    if (-not (Test-Path -LiteralPath (Join-Path $repoClaude 'skills\sovetwave\SKILL.md'))) { throw 'Repo-scope Claude skill was not installed.' }
    if (-not (Test-Path -LiteralPath (Join-Path $targetRepo '.opencode\skills\sovetwave\SKILL.md'))) { throw 'Repo-scope OpenCode skill was not installed.' }

    $rejected = $false
    try { & (Join-Path $repoRoot 'install.ps1') -CodexScope Repo -RepoPath $targetRepo -ClaudeHome $repoClaude -OpenCodeScope Repo } catch { $rejected = $true }
    if (-not $rejected) { throw 'Second repo-scope installation unexpectedly succeeded.' }

    & (Join-Path $repoRoot 'install.ps1') -CodexScope Repo -RepoPath $targetRepo -ClaudeHome $repoClaude -OpenCodeScope Repo -Force
    if (-not (Test-Path -LiteralPath (Join-Path $targetRepo '.agents\skills\sovetwave\references\voice-core.md'))) { throw 'Forced repo-scope installation is incomplete.' }

    $repoCodexSentinel = Join-Path $targetRepo '.agents\skills\sovetwave\.installer-sentinel'
    $repoClaudeSentinel = Join-Path $repoClaude 'skills\sovetwave\.installer-sentinel'
    $repoStyleTarget = Join-Path $repoClaude 'output-styles\sovetwave.md'
    $repoOpenCodeTarget = Join-Path $targetRepo '.opencode\skills\sovetwave'
    Set-Content -LiteralPath $repoCodexSentinel -Value 'repo-codex-sentinel'
    Set-Content -LiteralPath $repoClaudeSentinel -Value 'repo-claude-sentinel'
    Set-Content -LiteralPath $repoStyleTarget -Value 'repo-style-sentinel'
    Set-Content -LiteralPath (Join-Path $repoOpenCodeTarget '.installer-sentinel') -Value 'repo-opencode-sentinel'

    $previousFailure = $env:SOVETWAVE_TEST_FAIL_AFTER
    $env:SOVETWAVE_TEST_FAIL_AFTER = 'opencode'
    $injectedFailure = $false
    try { & (Join-Path $repoRoot 'install.ps1') -CodexScope Repo -RepoPath $targetRepo -ClaudeHome $repoClaude -OpenCodeScope Repo -Force } catch { $injectedFailure = $true }
    finally { $env:SOVETWAVE_TEST_FAIL_AFTER = $previousFailure }
    if (-not $injectedFailure) { throw 'Injected OpenCode failure unexpectedly succeeded.' }
    if ((Get-Content -LiteralPath $repoCodexSentinel -Raw) -notmatch '^repo-codex-sentinel\s*$') { throw 'Rollback did not restore the previous repo Codex installation.' }
    if ((Get-Content -LiteralPath $repoClaudeSentinel -Raw) -notmatch '^repo-claude-sentinel\s*$') { throw 'Rollback did not restore the previous repo Claude skill.' }
    if ((Get-Content -LiteralPath $repoStyleTarget -Raw) -notmatch '^repo-style-sentinel\s*$') { throw 'Rollback did not restore the previous repo Claude style.' }
    if ((Get-Content -LiteralPath (Join-Path $repoOpenCodeTarget '.installer-sentinel') -Raw) -notmatch '^repo-opencode-sentinel\s*$') { throw 'Rollback did not restore the previous repo OpenCode skill.' }
    $staging = Get-ChildItem -LiteralPath $targetRepo, $repoClaude -Recurse -Force -Directory -ErrorAction SilentlyContinue | Where-Object Name -like '.sovetwave-stage-*'
    if ($staging) { throw 'OpenCode rollback left a staging directory.' }
}
finally {
    Remove-Item -LiteralPath $workDir -Recurse -Force -ErrorAction SilentlyContinue
}
