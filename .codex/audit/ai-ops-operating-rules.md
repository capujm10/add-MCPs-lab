# AI Ops Operating Rules

## Executive Summary

Codex should act as a governed read-only operations assistant by default. Mutations require explicit human approval and should stay outside Kubernetes MCP.

## Current State

The current MCP architecture is suitable for local AI-assisted troubleshooting, Kubernetes learning, and observability RCA workflows.

## MCP Health Check

- Keep MCP count low.
- Prefer pinned versions.
- Prefer read-only or read-mostly MCP servers.
- Prefer explicit tool allowlists over broad server exposure.

## WSL2 Health Check

Codex may inspect WSL state, but should not run destructive WSL operations without explicit approval.

## Kubernetes Safety Check

- No destructive Kubernetes operations through MCP.
- No Secret reads.
- No production contexts.
- No automatic context switching.
- Raw `kubectl` mutation is manual-only.

## Tool Overlap Analysis

Use the narrowest tool:

- MCP for governed read-only inspection.
- Shell for local validation and diagnostics.
- Browser/Playwright for localhost app checks.
- Figma only for design workflows.

## WSL MCP Evaluation

Do not add WSL MCP unless it improves safety, not just convenience.

## GitHub MCP Recommendation

Delay GitHub MCP until least-privilege credentials and toolsets are ready. Use local git and `gh` manually for now.

## Prometheus/Grafana MCP Recommendation

Prometheus read-only MCP is the next most valuable observability addition. Grafana MCP should be read-only via write-disabled mode.

## Config Changes

This pass pins existing MCP package versions only.

## Before/After Diff

No new operational authority is granted.

## Security Review

Never commit tokens, kubeconfigs, environment files, local private config, or customer data. Avoid broad filesystem MCP access.

## Validation Commands

Run `scripts/mcp-safety-check.ps1` before AI-assisted infrastructure work.

## Rollback Plan

Restore `C:\Users\PERSONAL\.codex\config.toml` from the backup and restart Codex.

## Next 30/60/90 Day Roadmap

- 30 days: write RCA notes for local Kubernetes failure labs.
- 60 days: add metric-backed RCA using Prometheus.
- 90 days: add GitHub/GitOps workflows only after read-only governance is in place.
