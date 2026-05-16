# MCP Ops Platform Implementation Report

Date: 2026-05-16

## Summary

Implemented a smaller enterprise-oriented MCP architecture for Codex:

- Kept `MCP_DOCKER`, `figma`, and `playwright`.
- Created Docker MCP profile `ops-platform`.
- Added Docker MCP `kubernetes` server to `ops-platform`.
- Restricted Docker MCP Kubernetes exposure to read-oriented tools only.
- Hardened Playwright MCP startup flags.
- Added direct `kubernetes` MCP fallback using `kubernetes-mcp-server@latest` with read-only and destructive-operation blocking flags.
- Added a separate Kubernetes MCP hardening config at `C:\Users\PERSONAL\.codex\mcp\kubernetes-readonly.toml`.

## Changed Files

- `C:\Users\PERSONAL\.codex\config.toml`
- `C:\Users\PERSONAL\.codex\mcp\kubernetes-readonly.toml`
- `C:\Users\PERSONAL\Documents\GitHub\add-MCPs\docs\mcp-ops-platform-implementation-report.md`

## Backup

Config backup created before edits:

```text
C:\Users\PERSONAL\.codex\backups\config-before-mcp-ops-platform-20260516-000149.toml
```

## Docker MCP Profile State

Created profile:

```powershell
docker mcp profile create --name ops-platform --id ops-platform --server catalog://mcp/docker-mcp-catalog/kubernetes
```

Configured kubeconfig path:

```powershell
docker mcp profile config ops-platform --set kubernetes.config_path=C:\Users\PERSONAL\.kube\config
```

Restricted enabled tools:

```powershell
docker mcp profile tools ops-platform --disable-all kubernetes `
  --enable kubernetes.explain_resource `
  --enable kubernetes.kubectl_describe `
  --enable kubernetes.kubectl_get `
  --enable kubernetes.kubectl_logs `
  --enable kubernetes.list_api_resources `
  --enable kubernetes.ping
```

## Validation Evidence

Successful checks:

```powershell
docker version --format '{{json .}}'
docker mcp profile list
docker mcp profile server ls --filter profile=ops-platform
docker mcp profile config ops-platform --get-all
docker mcp gateway run --profile ops-platform
npx kubernetes-mcp-server@latest --config C:\Users\PERSONAL\.codex\mcp\kubernetes-readonly.toml --read-only --disable-destructive --kubeconfig C:\Users\PERSONAL\.kube\config --toolsets config,core,helm --version
npx @playwright/mcp@latest --isolated --allowed-hosts localhost,127.0.0.1 --block-service-workers --help
cmd /c kubectl config get-contexts
cmd /c kubectl get ns --request-timeout=10s -o name
```

Observed results:

- Docker Desktop started successfully.
- Docker MCP `ops-platform` exists.
- Docker MCP `ops-platform` contains only `kubernetes`.
- Docker MCP `kubernetes.config_path` points to `C:\Users\PERSONAL\.kube\config`.
- Docker MCP gateway starts with `ops-platform`.
- Direct Kubernetes MCP fallback reports version `v0.0.62`.
- Playwright MCP accepts the hardened options.
- Kubernetes context is `docker-desktop`.
- Kubernetes namespaces were reachable: `default`, `kube-node-lease`, `kube-public`, `kube-system`, `local-path-storage`, `monitoring`.

## Known Residual Risk

The Docker MCP catalog Kubernetes server contains destructive tools in its full catalog snapshot, but the `ops-platform` profile-level tool allowlist exposes only six read-oriented tools. Keep the profile allowlist in place and avoid enabling all Kubernetes tools unless a future task explicitly requires mutation.

PowerShell resolves `kubectl` to a zero-byte file at `C:\Windows\system32\kubectl`, which shadows working `kubectl.exe` binaries. Kubernetes validation succeeded through `cmd /c kubectl ...`, which resolves `kubectl.exe`. This path issue was not modified because it is outside the MCP architecture change.

## Rollback

Restore the Codex config backup:

```powershell
Copy-Item -Force C:\Users\PERSONAL\.codex\backups\config-before-mcp-ops-platform-20260516-000149.toml C:\Users\PERSONAL\.codex\config.toml
```

Remove the Docker MCP profile:

```powershell
docker mcp profile remove ops-platform
```

Remove direct fallback config if desired:

```powershell
Remove-Item C:\Users\PERSONAL\.codex\mcp\kubernetes-readonly.toml
```

## Next Recommended Action

Restart Codex so the active MCP server list reloads from `C:\Users\PERSONAL\.codex\config.toml`, then verify the `kubernetes` and `MCP_DOCKER` tools appear in the next session.
