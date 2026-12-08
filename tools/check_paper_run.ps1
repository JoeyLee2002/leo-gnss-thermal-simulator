# SPDX-FileCopyrightText: 2026 LEO GNSS Thermal Simulator contributors
# SPDX-License-Identifier: MIT
param(
    [Parameter(Mandatory)][string]$Directory,
    [Parameter(Mandatory)][int]$ProcessExitCode,
    [ValidateSet('en','zh','both')][string]$Language='en'
)
$ErrorActionPreference='Stop'
if ($ProcessExitCode -ne 0) { throw "Abnormal process exit: $ProcessExitCode" }
$status=Get-Content -LiteralPath (Join-Path $Directory 'paper_study_status.json') -Raw -Encoding UTF8 | ConvertFrom-Json
if ($status.version -ne '1.6' -or $status.status -ne 'complete' -or
    $status.solveJobsCompleted -ne 40 -or $status.caseCount -ne 36 -or $status.refinementCount -ne 3) {
    throw 'Study status or job counts do not match v1.6.'
}
$rows=@(Import-Csv -LiteralPath (Join-Path $Directory 'paper_results.csv'))
if ($rows.Count -ne 36) { throw 'Expected 36 cases.' }
for ($i=0;$i -lt 36;$i++) {
    if ($rows[$i].case_id -ne [string]($i+1)) { throw 'Case IDs missing or out of order.' }
    foreach ($field in 'rf_temperature_p95_p5_k','orbital_phase_delay_s') {
        $value=[double]::Parse($rows[$i].$field,[Globalization.NumberStyles]::Float,[Globalization.CultureInfo]::InvariantCulture)
        if ([double]::IsNaN($value) -or [double]::IsInfinity($value)) { throw "Nonfinite $field" }
    }
}
if ((Get-Item -LiteralPath (Join-Path $Directory 'paper_study.mat')).Length -le 128) { throw 'Missing MAT payload.' }
$languages=if ($Language -eq 'both') { 'en','zh' } else { $Language }
foreach ($lang in $languages) {
    $pdf=[IO.File]::ReadAllBytes((Resolve-Path -LiteralPath (Join-Path $Directory "report/thermal_report_$lang.pdf")).Path)
    if ($pdf.Length -lt 1024 -or [Text.Encoding]::ASCII.GetString($pdf,0,5) -ne '%PDF-' -or
        -not [Text.Encoding]::ASCII.GetString($pdf,$pdf.Length-1024,1024).Contains('%%EOF')) { throw 'Invalid PDF envelope.' }
}
'Study completion and artifact checks passed.'
