[CmdletBinding()]
param(
    [string]$ExpectedContext = "docker-desktop",
    [string[]]$AllowedContexts = @("docker-desktop", "minikube", "kind-*", "k3d-*"),
    [string]$CodexConfig = "C:\Users\PERSONAL\.codex\config.toml",
    [string]$KubernetesMcpConfig = "C:\Users\PERSONAL\.codex\mcp\kubernetes-readonly.toml",
    [string]$DockerMcpProfile = "ops-platform",
    [string]$OutDir = ".codex\audit"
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

function Invoke-Capture {
    param([string]$Command)
    try {
        $output = Invoke-Expression $Command 2>&1
        $normalizedOutput = (($output | Out-String).Trim()) -replace "`0", ""
        $escape = [char]27
        $normalizedOutput = $normalizedOutput -replace "$escape\[[0-9;]*m", ""
        return @{
            ExitCode = $LASTEXITCODE
            Output   = $normalizedOutput
        }
    } catch {
        return @{
            ExitCode = 1
            Output   = $_.Exception.Message
        }
    }
}

function Test-AllowedContext {
    param([string]$Context)
    if ([string]::IsNullOrWhiteSpace($Context)) {
        return $false
    }
    foreach ($pattern in $AllowedContexts) {
        if ($Context -like $pattern) {
            return $true
        }
    }
    return $false
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$docker = Invoke-Capture "docker version --format '{{json .}}'"
if ($docker.ExitCode -eq 0 -and $docker.Output) {
    Add-Result "Docker Desktop engine" "PASS" "Docker responded through the active Docker context."
} else {
    Add-Result "Docker Desktop engine" "FAIL" $docker.Output
}

$wslStatus = Invoke-Capture "wsl.exe --status"
$wslList = Invoke-Capture "wsl.exe -l -v"
if ($wslStatus.ExitCode -eq 0 -and $wslList.ExitCode -eq 0 -and $wslList.Output -match "Running") {
    Add-Result "WSL2 status" "PASS" "WSL is available and at least one distro is running."
} else {
    Add-Result "WSL2 status" "WARN" (($wslStatus.Output + "`n" + $wslList.Output).Trim())
}

$winContext = Invoke-Capture "cmd /c kubectl config current-context"
$winContextValue = ($winContext.Output -split "`r?`n" | Select-Object -First 1).Trim()
if ($winContext.ExitCode -eq 0 -and $winContextValue -eq $ExpectedContext -and (Test-AllowedContext $winContextValue)) {
    Add-Result "Windows kubectl context" "PASS" "Current context is $winContextValue."
} elseif ($winContext.ExitCode -eq 0 -and (Test-AllowedContext $winContextValue)) {
    Add-Result "Windows kubectl context" "WARN" "Current context is $winContextValue; expected $ExpectedContext."
} else {
    Add-Result "Windows kubectl context" "FAIL" "Unsafe or unreadable context: $winContextValue"
}

$wslContext = Invoke-Capture "wsl.exe -d Ubuntu-24.04 -- sh -lc 'kubectl config current-context 2>/dev/null || true'"
$wslContextValue = ($wslContext.Output -replace "`0","" -split "`r?`n" | Select-Object -First 1).Trim()
if ($wslContext.ExitCode -eq 0 -and (Test-AllowedContext $wslContextValue)) {
    if ($wslContextValue -ne $winContextValue) {
        Add-Result "WSL kubectl context" "WARN" "WSL context is lab-safe but differs from Windows: $wslContextValue."
    } else {
        Add-Result "WSL kubectl context" "PASS" "WSL context matches Windows: $wslContextValue."
    }
} else {
    Add-Result "WSL kubectl context" "WARN" "Could not confirm a lab-safe WSL context: $wslContextValue"
}

$whereKubectl = Invoke-Capture "where.exe kubectl"
$badShim = $false
foreach ($path in ($whereKubectl.Output -split "`r?`n")) {
    $trimmed = $path.Trim()
    if ($trimmed -and (Test-Path -LiteralPath $trimmed)) {
        $item = Get-Item -LiteralPath $trimmed -ErrorAction SilentlyContinue
        if ($item -and $item.FullName -ieq "C:\Windows\System32\kubectl" -and $item.Length -eq 0) {
            $badShim = $true
        }
    }
}
if ($badShim) {
    Add-Result "kubectl PATH shim" "WARN" "Zero-byte C:\Windows\System32\kubectl is present; do not delete automatically."
} elseif ($whereKubectl.ExitCode -eq 0) {
    Add-Result "kubectl PATH shim" "PASS" "No zero-byte System32 kubectl shim detected."
} else {
    Add-Result "kubectl PATH shim" "FAIL" "where.exe kubectl failed."
}

$k9s = Invoke-Capture "k9s version"
if ($k9s.ExitCode -eq 0 -and $k9s.Output -match "Version:") {
    Add-Result "k9s availability" "PASS" (($k9s.Output -split "`r?`n" | Where-Object { $_ -match "Version:" } | Select-Object -First 1).Trim())
} else {
    Add-Result "k9s availability" "WARN" "k9s not found or did not return a version."
}

$profile = Invoke-Capture "docker mcp profile show $DockerMcpProfile"
$approvedTools = @("explain_resource", "kubectl_describe", "kubectl_get", "kubectl_logs", "list_api_resources", "ping")
if ($profile.ExitCode -eq 0 -and $profile.Output) {
    $preSnapshot = ($profile.Output -split "snapshot:" | Select-Object -First 1)
    $toolLines = $preSnapshot -split "`r?`n" | Where-Object { $_ -match "^\s{8}-\s+\S+" }
    $tools = $toolLines | ForEach-Object { ($_ -replace "^\s*-\s+","").Trim() } | Where-Object { $_ }
    $extra = @($tools | Where-Object { $_ -notin $approvedTools })
    $missing = @($approvedTools | Where-Object { $_ -notin $tools })
    if ($extra.Count -eq 0 -and $missing.Count -eq 0) {
        Add-Result "Docker MCP profile tools" "PASS" "Profile $DockerMcpProfile exposes only approved Kubernetes tools."
    } else {
        Add-Result "Docker MCP profile tools" "FAIL" "Extra=[$($extra -join ', ')] Missing=[$($missing -join ', ')]"
    }
} else {
    Add-Result "Docker MCP profile tools" "FAIL" "Profile $DockerMcpProfile not readable."
}

if (Test-Path -LiteralPath $CodexConfig) {
    $codex = Get-Content -LiteralPath $CodexConfig -Raw
    $pinOk = $codex -match "@playwright/mcp@0\.0\.75" -and $codex -match "kubernetes-mcp-server@0\.0\.62" -and $codex -notmatch "@playwright/mcp@latest|kubernetes-mcp-server@latest"
    $playwrightOk = $codex -match "--isolated" -and $codex -match "--allowed-hosts" -and $codex -match "localhost,127\.0\.0\.1" -and $codex -match "--block-service-workers"
    if ($pinOk) {
        Add-Result "Codex MCP version pins" "PASS" "Playwright and Kubernetes MCP versions are pinned."
    } else {
        Add-Result "Codex MCP version pins" "FAIL" "Expected pinned MCP versions were not found."
    }
    if ($playwrightOk) {
        Add-Result "Playwright hardening" "PASS" "Isolated, localhost-scoped, service-worker-blocked flags are present."
    } else {
        Add-Result "Playwright hardening" "FAIL" "Expected Playwright hardening flags are missing."
    }
    if ($codex -match "\[mcp_servers\.figma\]" -and $codex -match "https://mcp\.figma\.com/mcp") {
        Add-Result "Figma MCP config" "PASS" "Figma MCP remains configured."
    } else {
        Add-Result "Figma MCP config" "FAIL" "Figma MCP config missing or changed."
    }
} else {
    Add-Result "Codex config" "FAIL" "Codex config not found at $CodexConfig."
}

if (Test-Path -LiteralPath $KubernetesMcpConfig) {
    $kubeMcp = Get-Content -LiteralPath $KubernetesMcpConfig -Raw
    $readOnlyOk = $kubeMcp -match "read_only\s*=\s*true" -and $kubeMcp -match "disable_destructive\s*=\s*true"
    $secretDeniedOk = $kubeMcp -match 'kind\s*=\s*"Secret"' -and $kubeMcp -match 'version\s*=\s*"v1"'
    if ($readOnlyOk) {
        Add-Result "Kubernetes MCP read-only policy" "PASS" "read_only and disable_destructive are true."
    } else {
        Add-Result "Kubernetes MCP read-only policy" "FAIL" "Read-only/destructive policy is missing."
    }
    if ($secretDeniedOk) {
        Add-Result "Kubernetes MCP Secret denial policy" "PASS" "v1 Secret is denied in static MCP config."
    } else {
        Add-Result "Kubernetes MCP Secret denial policy" "FAIL" "Secret denial policy not found."
    }
} else {
    Add-Result "Kubernetes MCP config" "FAIL" "Kubernetes MCP config not found at $KubernetesMcpConfig."
}

$scanFiles = @()
if (Test-Path ".codex\audit") {
    $scanFiles += Get-ChildItem -Path ".codex\audit" -File -Recurse -ErrorAction SilentlyContinue
}
if (Test-Path "scripts") {
    $scanFiles += Get-ChildItem -Path "scripts" -File -Recurse -ErrorAction SilentlyContinue
}
$secretPattern = '(?i)(token|password|secret|api[_-]?key|client-key-data)\s*[:=]\s*["'']?[A-Za-z0-9_\-\.]{16,}'
$secretHits = @()
foreach ($file in $scanFiles) {
    $content = Get-Content -LiteralPath $file.FullName -Raw -ErrorAction SilentlyContinue
    if ($content -match $secretPattern) {
        $secretHits += $file.FullName
    }
}
if ($secretHits.Count -eq 0) {
    Add-Result "Repo audit/script secret scan" "PASS" "No obvious secret assignments detected in audit or script files."
} else {
    Add-Result "Repo audit/script secret scan" "FAIL" "Potential secret assignment in: $($secretHits -join ', ')"
}

$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss zzz"
$reportPath = Join-Path $OutDir "mcp-safety-check-latest.md"
$summary = $results | Group-Object Status | ForEach-Object { "$($_.Name): $($_.Count)" }
$lines = @(
    "# MCP Safety Check Latest",
    "",
    "Generated: $timestamp",
    "",
    "## Summary",
    "",
    ($summary -join "`n"),
    "",
    "## Results",
    "",
    "| Check | Status | Detail |",
    "|---|---|---|"
)
foreach ($result in $results) {
    $detail = ($result.Detail -replace "\|", "/" -replace "`r?`n", " ")
    $lines += "| $($result.Check) | $($result.Status) | $detail |"
}
$lines += @(
    "",
    "## Manual MCP Runtime Check",
    "",
    'From Codex, call the Kubernetes MCP resource list for `apiVersion=v1`, `kind=Secret`. Expected result: `resource not allowed: /v1, Kind=Secret`.',
    "",
    "This script does not call Codex in-process MCP tools."
)
Set-Content -LiteralPath $reportPath -Value $lines -Encoding UTF8

$hasFail = $results | Where-Object { $_.Status -eq "FAIL" }
$results | Format-Table -AutoSize
Write-Output "Report written to $reportPath"
if ($hasFail) {
    exit 1
}
exit 0
