# kubectl PATH Remediation

Date: 2026-05-16

## Executive Summary

`where.exe kubectl` shows a zero-byte file at `C:\Windows\System32\kubectl` before valid `kubectl.exe` binaries. This can break PowerShell command resolution because PowerShell may prefer the extensionless zero-byte file. No system file was renamed or deleted.

## Detected kubectl Locations

Observed order:

```text
C:\Windows\System32\kubectl
C:\ProgramData\chocolatey\bin\kubectl.exe
C:\Program Files\Docker\Docker\resources\bin\kubectl.exe
C:\Users\PERSONAL\AppData\Local\Microsoft\WinGet\Links\kubectl.exe
```

Known bad file:

```text
C:\Windows\System32\kubectl
Length: 0 bytes
```

## Current Validation

Using `cmd /c kubectl ...` still resolves a working `kubectl.exe`:

```powershell
cmd /c kubectl version --client
cmd /c kubectl config current-context
cmd /c kubectl get ns --request-timeout=10s
```

Observed:

- Client version: `v1.36.1`
- Current context: `docker-desktop`
- Namespaces returned successfully from the local Docker Desktop cluster.

## Safe Remediation Options

### Option A: Rename the bad shim after explicit approval

Recommended when you are ready to fix the root cause.

Manual command, only after approval and an elevated shell:

```powershell
Rename-Item -LiteralPath C:\Windows\System32\kubectl -NewName kubectl.zero-byte.disabled
```

Then validate:

```powershell
where.exe kubectl
kubectl version --client
kubectl config current-context
kubectl get ns --request-timeout=10s
```

Rollback:

```powershell
Rename-Item -LiteralPath C:\Windows\System32\kubectl.zero-byte.disabled -NewName kubectl
```

### Option B: Adjust PATH so a valid kubectl.exe is first

Recommended when you prefer not to touch `System32`.

Place one of these before `C:\Windows\System32` in the user PATH:

```text
C:\ProgramData\chocolatey\bin
C:\Program Files\Docker\Docker\resources\bin
C:\Users\PERSONAL\AppData\Local\Microsoft\WinGet\Links
```

Then open a new terminal and validate:

```powershell
where.exe kubectl
kubectl version --client
kubectl config current-context
kubectl get ns --request-timeout=10s
```

## Recommendation

Use Option A when you explicitly approve it because the bad file is zero bytes and should not be used by any legitimate Kubernetes workflow. Until then, continue using `cmd /c kubectl ...` or a fully qualified valid `kubectl.exe` path for validation.

## Security Constraints

- Do not delete or rename the bad file automatically.
- Do not change machine PATH automatically.
- Do not switch Kubernetes contexts automatically.
- Do not run destructive `kubectl` commands as part of remediation.
