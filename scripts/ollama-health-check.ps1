[CmdletBinding()]
param(
    [string]$BaseUrl = "http://localhost:11434",
    [int]$TimeoutSeconds = 5
)

$ErrorActionPreference = "Continue"
$results = New-Object System.Collections.Generic.List[object]

function Add-Result {
    param(
        [string]$Check,
        [string]$Status,
        [string]$Detail
    )

    $script:results.Add([pscustomobject]@{
        Check  = $Check
        Status = $Status
        Detail = $Detail
    }) | Out-Null
}

function Invoke-ReadOnlyCommand {
    param(
        [string]$Executable,
        [string[]]$Arguments
    )

    try {
        $output = & $Executable @Arguments 2>&1
        $exitCode = if ($null -eq $LASTEXITCODE) { 0 } else { $LASTEXITCODE }
        return @{
            ExitCode = $exitCode
            Output   = (($output | Out-String).Trim()) -replace "`0", ""
        }
    } catch {
        return @{
            ExitCode = 1
            Output   = $_.Exception.Message
        }
    }
}

function Get-FirstNonEmptyLine {
    param([string]$Text)

    return ($Text -split "`r?`n" | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Select-Object -First 1).Trim()
}

$ollama = Get-Command "ollama" -ErrorAction SilentlyContinue
if ($ollama) {
    Add-Result "ollama executable" "PASS" "Found at $($ollama.Source)."

    $version = Invoke-ReadOnlyCommand -Executable $ollama.Source -Arguments @("--version")
    if ($version.ExitCode -eq 0 -and $version.Output) {
        Add-Result "ollama --version" "PASS" (Get-FirstNonEmptyLine $version.Output)
    } else {
        Add-Result "ollama --version" "FAIL" $(if ($version.Output) { $version.Output } else { "No output returned." })
    }

    $list = Invoke-ReadOnlyCommand -Executable $ollama.Source -Arguments @("list")
    if ($list.ExitCode -eq 0) {
        $modelLines = @($list.Output -split "`r?`n" | Where-Object { $_.Trim() -and $_ -notmatch "^\s*NAME\s+" })
        $detail = if ($modelLines.Count -gt 0) {
            "$($modelLines.Count) local model entry/entries returned."
        } else {
            "Ollama responded, but no local models are listed."
        }
        Add-Result "ollama list" "PASS" $detail
    } else {
        Add-Result "ollama list" "FAIL" $(if ($list.Output) { $list.Output } else { "Command failed with no output." })
    }
} else {
    Add-Result "ollama executable" "FAIL" "ollama was not found on PATH."
    Add-Result "ollama --version" "SKIP" "Skipped because ollama was not found."
    Add-Result "ollama list" "SKIP" "Skipped because ollama was not found."
}

$tagsUri = "$($BaseUrl.TrimEnd('/'))/api/tags"
try {
    $tags = Invoke-RestMethod -Uri $tagsUri -Method Get -TimeoutSec $TimeoutSeconds
    $models = @()
    if ($tags -and $tags.PSObject.Properties.Name -contains "models") {
        $models = @($tags.models)
    }

    $detail = if ($models.Count -gt 0) {
        "$($models.Count) model(s) returned by $tagsUri."
    } else {
        "Endpoint responded, but no models were returned by $tagsUri."
    }
    Add-Result "GET /api/tags" "PASS" $detail
} catch {
    Add-Result "GET /api/tags" "FAIL" "$tagsUri failed: $($_.Exception.Message)"
}

$results | Format-Table -AutoSize

$failed = @($results | Where-Object { $_.Status -eq "FAIL" })
if ($failed.Count -gt 0) {
    exit 1
}

exit 0
