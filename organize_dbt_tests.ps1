<#
.SYNOPSIS
    Preview or organize dbt singular tests by model layer.
.DESCRIPTION
    Reads ref('...') calls in tests/**/*.sql and picks the highest layer
    referenced: marts (dim_/fct_) > intermediate (int_) > staging (stg_).
    Shortens common verbose filenames. Skips tests it cannot classify.
    Never changes SQL contents. Default is PREVIEW ONLY.
.EXAMPLE
    .\organize_dbt_tests.ps1
.EXAMPLE
    .\organize_dbt_tests.ps1 -Apply
.EXAMPLE
    .\organize_dbt_tests.ps1 -ProjectDir "C:\Healthcare Data Project\healthcare-analytics-dbt" -Apply
#>
param(
    [switch]$Apply,
    [string]$ProjectDir = '.'
)

$ErrorActionPreference = 'Stop'

$projectRoot = (Resolve-Path -LiteralPath $ProjectDir).Path
if (-not (Test-Path -LiteralPath (Join-Path $projectRoot 'dbt_project.yml'))) {
    $nested = Join-Path $projectRoot 'healthcare_dbt'
    if (Test-Path -LiteralPath (Join-Path $nested 'dbt_project.yml')) {
        $projectRoot = $nested
    } else {
        throw "Cannot locate dbt_project.yml in '$projectRoot' or its healthcare_dbt subfolder. Use -ProjectDir."
    }
}

$testsRoot = Join-Path $projectRoot 'tests'
if (-not (Test-Path -LiteralPath $testsRoot)) {
    throw "Cannot find the tests directory at '$testsRoot'."
}

$files = @(Get-ChildItem -LiteralPath $testsRoot -Filter '*.sql' -File -Recurse |
    Sort-Object FullName)

$plannedDestinations = @{}
$planned = 0
$unchanged = 0
$review = 0
$conflicts = 0

Write-Host ''
Write-Host "Project: $projectRoot"
if ($Apply) {
    Write-Host 'MODE: APPLY (move and rename files)' -ForegroundColor Yellow
} else {
    Write-Host 'MODE: PREVIEW ONLY (no files changed)' -ForegroundColor Cyan
}
Write-Host ''

foreach ($file in $files) {
    $relativeSource = $file.FullName.Substring($testsRoot.Length).TrimStart([char[]]@('\', '/'))

    # dbt reserves tests/generic for generic-test definitions.
    if ($relativeSource -match '(^|[\\/])generic([\\/]|$)') {
        continue
    }

    $sql = Get-Content -LiteralPath $file.FullName -Raw
    $refNames = @([regex]::Matches($sql, 'ref\s*\(\s*[''"]([A-Za-z0-9_]+)[''"]') |
        ForEach-Object { $_.Groups[1].Value })

    # If a test refers to several models, classify by the highest modeled layer.
    $layer = if (@($refNames | Where-Object { $_ -match '^(dim_|fct_)' }).Count -gt 0) {
        'marts'
    } elseif (@($refNames | Where-Object { $_ -match '^int_' }).Count -gt 0) {
        'intermediate'
    } elseif (@($refNames | Where-Object { $_ -match '^stg_' }).Count -gt 0) {
        'staging'
    } else {
        $null
    }

    if ($null -eq $layer) {
        Write-Warning "REVIEW (no recognized ref): $relativeSource"
        $review++
        continue
    }

    # Safe, mechanical shortening; keep business meaning in the filename.
    $shortName = $file.BaseName
    $shortName = $shortName -replace '^assert_', ''
    $shortName = $shortName -replace '_aggregation_reconciles$', '_reconcile'
    $shortName = $shortName -replace '_fact_reconciles$', '_reconcile'
    $shortName = $shortName -replace '_locations_match_organizations$', '_locations_match'
    $shortName = $shortName + '.sql'

    $destinationDir = Join-Path $testsRoot $layer
    $destination = Join-Path $destinationDir $shortName
    $relativeDestination = "$layer\$shortName"

    if ($file.FullName -ieq $destination) {
        $unchanged++
        continue
    }

    # Protect existing targets and protect against two source files mapping to one target.
    $destinationKey = $destination.ToLowerInvariant()
    if ((Test-Path -LiteralPath $destination) -or $plannedDestinations.ContainsKey($destinationKey)) {
        Write-Warning "CONFLICT: $relativeSource -> $relativeDestination (left unchanged)"
        $conflicts++
        continue
    }
    $plannedDestinations[$destinationKey] = $file.FullName

    Write-Host "$relativeSource  -->  $relativeDestination"
    $planned++

    if ($Apply) {
        if (-not (Test-Path -LiteralPath $destinationDir)) {
            New-Item -ItemType Directory -Path $destinationDir -Force | Out-Null
        }
        Move-Item -LiteralPath $file.FullName -Destination $destination
    }
}

Write-Host ''
Write-Host "Summary: $planned proposed/moved, $unchanged already organized, $review need manual review, $conflicts conflicts."
if (-not $Apply) {
    Write-Host 'No files were changed. Review the proposals, then rerun with -Apply.' -ForegroundColor Cyan
} else {
    Write-Host 'Organization complete. Next: dbt ls --resource-type test --profiles-dir .'
    Write-Host 'Then run: dbt test --profiles-dir .'
}
