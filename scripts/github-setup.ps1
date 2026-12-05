# One-time GitHub setup: repo settings, labels, milestones, and one issue per
# ROADMAP.md step plus a tracking issue for the Later section.
# Safe to re-run: existing labels are updated, existing milestones and issues are kept.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$repo = 'Migz-apps/pms'
$notDone = [string][char]0x274C  # the "not done" mark used in ROADMAP.md
$bodyFile = Join-Path $root '.local\issue-body.md'
New-Item -ItemType Directory -Force (Split-Path $bodyFile) | Out-Null

function Assert-Ok([string]$What) {
    if ($LASTEXITCODE -ne 0) { throw "Failed: $What" }
}

function ConvertTo-Date([string]$Deadline) {
    # "Fri 11 Dec 2026" -> date
    [datetime]::ParseExact($Deadline.Substring(4), 'd MMM yyyy', [cultureinfo]::InvariantCulture)
}

function Write-Body([string[]]$Lines) {
    # A file avoids Windows PowerShell mangling quotes and newlines in arguments.
    [IO.File]::WriteAllText($bodyFile, ($Lines -join "`n"), (New-Object Text.UTF8Encoding $false))
}

Write-Host '==> Repository settings'
gh repo edit $repo --enable-squash-merge --enable-merge-commit=false --enable-rebase-merge=false --delete-branch-on-merge --enable-auto-merge=false
Assert-Ok 'repo settings'
# Squash commits take the PR title as their single-line message.
gh api -X PATCH "repos/$repo" -f squash_merge_commit_title=PR_TITLE -f squash_merge_commit_message=BLANK | Out-Null
Assert-Ok 'squash commit message settings'

Write-Host '==> Labels'
$labels = @(
    @('type: feature', '1D76DB', 'New functionality'),
    @('type: bug', 'D73A4A', 'Something is broken'),
    @('type: chore', 'C5DEF5', 'Tooling, CI, maintenance'),
    @('type: docs', '0075CA', 'Documentation'),
    @('area: backend', '5319E7', 'Django API'),
    @('area: app', '0E8A16', 'Flutter app'),
    @('area: ci', 'BFD4F2', 'GitHub Actions and local checks'),
    @('area: docs', 'D4C5F9', 'docs/ and ROADMAP.md'),
    @('phase: 0', 'FEF2C0', 'Foundations'),
    @('phase: 1', 'FEF2C0', 'Property management'),
    @('phase: 2', 'FEF2C0', 'Web app and business features'),
    @('phase: 3', 'FEF2C0', 'Listings marketplace'),
    @('later', 'EDEDED', 'Needs an outside party'),
    @('wip', 'FBCA04', 'Work in progress, do not merge'),
    @('blocked', 'B60205', 'Waiting on something else'),
    @('dependencies', '0366D6', 'Dependency updates')
)
foreach ($label in $labels) {
    gh label create $label[0] --repo $repo --color $label[1] --description $label[2] --force | Out-Null
    Assert-Ok "label $($label[0])"
}

Write-Host '==> Reading ROADMAP.md'
$steps = @()
$laterLines = @()
$current = $null
$milestone = $null
$phase = $null
$inLater = $false
foreach ($line in (Get-Content -Path (Join-Path $root 'ROADMAP.md') -Encoding UTF8)) {
    if ($line -match '^## Phase (\d+): (.+)$') {
        $phase = $Matches[1]; $milestone = "Phase $($Matches[1]): $($Matches[2])"
        $inLater = $false; $current = $null; continue
    }
    if ($line -match '^## Later') { $inLater = $true; $current = $null; continue }
    if ($inLater) {
        if ($line -match '^### (.+)$') { $laterLines += ''; $laterLines += "**$($Matches[1])**" }
        elseif ($line -match "^- $notDone (.+)$") { $laterLines += "- [ ] $($Matches[1])" }
        continue
    }
    if ($line -match "^### $notDone (\d+)\. (.+)$") {
        $current = @{ Number = [int]$Matches[1]; Title = $Matches[2]; Phase = $phase; Milestone = $milestone; Deadline = ''; Items = @() }
        $steps += $current; continue
    }
    if ($current -and $line -match '^Deadline: (.+)$') { $current.Deadline = $Matches[1]; continue }
    if ($current -and $line -match "^- $notDone (.+)$") { $current.Items += $Matches[1]; continue }
    if ($line -match '^(---|## )') { $current = $null }
}
Write-Host "Found $($steps.Count) steps."

Write-Host '==> Milestones'
$existingMilestones = @((gh api "repos/$repo/milestones?state=all&per_page=100" | ConvertFrom-Json).title)
Assert-Ok 'list milestones'
foreach ($group in ($steps | Group-Object { $_.Milestone })) {
    if ($existingMilestones -contains $group.Name) { Write-Host "exists: $($group.Name)"; continue }
    $due = $group.Group | ForEach-Object { ConvertTo-Date $_.Deadline } | Sort-Object | Select-Object -Last 1
    gh api -X POST "repos/$repo/milestones" -f "title=$($group.Name)" -f "due_on=$($due.ToString('yyyy-MM-dd'))T17:00:00Z" | Out-Null
    Assert-Ok "milestone $($group.Name)"
}

Write-Host '==> Issues'
$existingTitles = @((gh issue list --repo $repo --state all --limit 500 --json title | ConvertFrom-Json).title)
Assert-Ok 'list issues'
foreach ($step in ($steps | Sort-Object { $_.Number })) {
    $title = "Step $($step.Number): $($step.Title)"
    if ($existingTitles -contains $title) { Write-Host "exists: $title"; continue }
    Write-Body (@("Deadline: $($step.Deadline)", '', 'Checklist (mirrors ROADMAP.md):') +
        ($step.Items | ForEach-Object { "- [ ] $_" }) +
        @('', 'Done when every item is implemented, checked and merged.'))
    gh issue create --repo $repo --title $title --body-file $bodyFile --label 'type: feature' --label "phase: $($step.Phase)" --milestone $step.Milestone | Out-Null
    Assert-Ok "issue $title"
    Write-Host "created: $title"
}

$laterTitle = 'Later: work that needs outside parties'
if ($existingTitles -notcontains $laterTitle) {
    Write-Body (@('Tracking issue for ROADMAP.md "Later". Each item gets its own issue and deadline once its partner is confirmed.') + $laterLines)
    gh issue create --repo $repo --title $laterTitle --body-file $bodyFile --label 'later' | Out-Null
    Assert-Ok 'later tracking issue'
    Write-Host "created: $laterTitle"
}

Remove-Item $bodyFile -ErrorAction SilentlyContinue
Write-Host 'GitHub setup complete.'
