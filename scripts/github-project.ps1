# Creates the "pms roadmap" project board, links it to the repo, and adds every
# issue with its Deadline date. Run after github-setup.ps1. Safe to re-run.
# Needs the project scope once: gh auth refresh -s project
$ErrorActionPreference = 'Stop'
$owner = 'Migz-apps'
$repo = "$owner/pms"
$title = 'pms roadmap'

function Assert-Ok([string]$What) {
    if ($LASTEXITCODE -ne 0) { throw "Failed: $What" }
}

$project = (gh project list --owner $owner --format json | ConvertFrom-Json).projects |
    Where-Object { $_.title -eq $title }
Assert-Ok 'list projects'
if (-not $project) {
    $project = gh project create --owner $owner --title $title --format json | ConvertFrom-Json
    Assert-Ok 'create project'
}
gh project link $project.number --owner $owner --repo $repo | Out-Null

$deadlineField = (gh project field-list $project.number --owner $owner --format json | ConvertFrom-Json).fields |
    Where-Object { $_.name -eq 'Deadline' }
if (-not $deadlineField) {
    $deadlineField = gh project field-create $project.number --owner $owner --name Deadline --data-type DATE --format json | ConvertFrom-Json
    Assert-Ok 'create Deadline field'
}

$existingUrls = @((gh project item-list $project.number --owner $owner --limit 500 --format json | ConvertFrom-Json).items.content.url)
$issues = gh issue list --repo $repo --state all --limit 500 --json number,title,body,url | ConvertFrom-Json
Assert-Ok 'list issues'

foreach ($issue in ($issues | Sort-Object number)) {
    if ($existingUrls -contains $issue.url) { continue }
    $item = gh project item-add $project.number --owner $owner --url $issue.url --format json | ConvertFrom-Json
    Assert-Ok "add #$($issue.number)"
    if ($issue.body -match 'Deadline: \w{3} (\d{1,2} \w{3} \d{4})') {
        $date = [datetime]::ParseExact($Matches[1], 'd MMM yyyy', [cultureinfo]::InvariantCulture).ToString('yyyy-MM-dd')
        gh project item-edit --id $item.id --project-id $project.id --field-id $deadlineField.id --date $date | Out-Null
        Assert-Ok "deadline for #$($issue.number)"
    }
    Write-Host "added #$($issue.number) $($issue.title)"
}
Write-Host "Project board ready: https://github.com/users/$owner/projects/$($project.number)"
