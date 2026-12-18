# Installs the same Claude Code skills as install-skills.sh, on Windows. Skips what is already installed.
# ASCII only: Windows PowerShell 5.1 misreads Korean text in files without a BOM.

function Install-ClaudeSkills {
  $failed = New-Object System.Collections.ArrayList

  # Real .exe/.cmd only: the npm .ps1 shims are blocked by the default execution policy.
  $cmd = @{}
  foreach ($name in 'claude', 'git', 'npx', 'uv') {
    $cmd[$name] = (Get-Command $name -CommandType Application -All -ErrorAction SilentlyContinue |
      Where-Object { $_.Extension -in '.exe', '.cmd' } | Select-Object -First 1).Source
    if (-not $cmd[$name] -and $name -ne 'uv') {
      Write-Host "'$name' not found. Install the requirements listed in the README first." -ForegroundColor Red
      return
    }
  }
  $claude = $cmd['claude']
  $skillsDir = Join-Path $env:USERPROFILE '.claude\skills'
  $plugins = @((& $claude plugin list --json | Out-String | ConvertFrom-Json) | ForEach-Object { $_.id })
  $markets = @((& $claude plugin marketplace list --json | Out-String | ConvertFrom-Json) | ForEach-Object { $_.name })

  function Add-Plugin($plugin, $source) {
    $market = $plugin.Split('@')[1]
    if ($plugins -contains $plugin) { Write-Host "already installed: $plugin"; return }
    Write-Host "installing: $plugin" -ForegroundColor Cyan
    if ($markets -notcontains $market) {
      & $claude plugin marketplace add $source | Out-Host
      if ($LASTEXITCODE -ne 0) { [void]$failed.Add($plugin); return }
    }
    & $claude plugin install $plugin --scope user | Out-Host
    if ($LASTEXITCODE -ne 0) { [void]$failed.Add($plugin) }
  }

  function Test-Skill($name) { Test-Path (Join-Path $skillsDir "$name\SKILL.md") }

  function Add-Skill($name, [string[]]$source) {
    if (Test-Skill $name) { Write-Host "already installed: $name"; return }
    Write-Host "installing: $name" -ForegroundColor Cyan
    & $cmd['npx'] -y skills@latest add @source --agent claude-code --global --copy --yes | Out-Host
    # The skills CLI can exit 0 on failure, so check the file.
    if (-not (Test-Skill $name)) { [void]$failed.Add($name) }
  }

  Add-Plugin 'mattpocock-skills@claude-plugins-official' 'anthropics/claude-plugins-official'
  Add-Plugin 'ponytail@ponytail' 'DietrichGebert/ponytail'
  Add-Plugin 'ui-ux-pro-max@ui-ux-pro-max-skill' 'nextlevelbuilder/ui-ux-pro-max-skill'
  Add-Plugin 'marketing-skills@marketingskills' 'coreyhaines31/marketingskills'
  Add-Plugin 'humanizer@humanizer' 'blader/humanizer'
  Add-Plugin 'humanize-korean@im-not-ai' 'epoko77-ai/im-not-ai'

  # Git for Windows ships git-lfs. Skip its downloads: hyperframes only keeps test videos there.
  $oldLfs = $env:GIT_LFS_SKIP_SMUDGE
  $env:GIT_LFS_SKIP_SMUDGE = '1'
  Add-Plugin 'hyperframes@hyperframes' 'https://github.com/heygen-com/hyperframes.git'
  $env:GIT_LFS_SKIP_SMUDGE = $oldLfs

  Add-Skill 'interview-me' @('addyosmani/agent-skills', '--skill', 'interview-me')
  Add-Skill 'archify' @('https://archify.si', '--skill', 'archify', '--skill', 'archify-pr')

  if (Test-Skill 'graphify') {
    Write-Host 'already installed: graphify'
  } elseif (-not $cmd['uv']) {
    Write-Host 'skipped: graphify (needs uv: https://docs.astral.sh/uv/)' -ForegroundColor Yellow
  } else {
    Write-Host 'installing: graphify' -ForegroundColor Cyan
    & $cmd['uv'] tool install graphifyy | Out-Host
    if ($LASTEXITCODE -eq 0) {
      $bin = (& $cmd['uv'] tool dir --bin | Out-String).Trim()
      & (Join-Path $bin 'graphify.exe') install | Out-Host
    }
    if ($LASTEXITCODE -ne 0) {
      [void]$failed.Add('graphify')
    } else {
      & $cmd['uv'] tool update-shell | Out-Host  # lets new terminals find graphify
    }
  }

  Write-Host ''
  if ($failed.Count -gt 0) {
    Write-Host "FAILED: $($failed -join ', ')" -ForegroundColor Red
    Write-Host 'Run it again to retry only the failed ones.'
  } else {
    Write-Host 'Done! Restart Claude Code to use the skills.' -ForegroundColor Green
  }
}

Install-ClaudeSkills
