# 🚀 GitHub Release — v1.17.0‑RC (Draft)

**Tag:** `v1.17.0-RC`  
**Release type:** Release Candidate (pre‑GA)  
**Date:** [YYYY‑MM‑DD]

## Summary
Merge of **16.9 functional baseline** (multi‑bot + risk + attribution) with **9.1 operator polish** (env/runbook). This RC standardizes env variables, adds a Drift/Swift client config, and ships a safe RPC/WS **smoke test** to validate infra prior to enabling bots.

## What’s New
- **Operator Pack:** `.env.example`, `configs/core/drift_client.yaml`, `README-operator.md`
- **Connectivity:** `scripts/rpc_smoketest.py` (no‑orders; checks env, key files, TCP reachability, optional WS handshake)
- **Conventions:** Keeps 9.1 env names (`DRIFT_WS_URL`, `SWIFT_WS_URL`, `KEYPAIR_PATH`, `JITO_KEYPAIR_PATH`)

## Based on 16.9 Baseline
- **Bots:** JIT (Quote Skew Adapter), Hedge (Urgency‑based routing), Trend (Anti‑Chop + RBC)
- **Risk:** Crash Sentinel v2; portfolio rails — soft −7.5%, trend pause −12.5%, circuit breaker −20%
- **Analytics:** OBI A/B attribution; regime‑specific OBI weights
- **Ops:** Regression pack; metrics/logging patterns

## Known Gaps (Deferred)
- Real‑time BTC/ETH ingestion (INFRA‑001)
- Latency alignment & resampling (INFRA‑002)
- Lag stats persistence (SIG‑002)
- CEX–DEX Basis Tracker (ARB‑001)
- Hyblock & Glassnode (Phase 2; feature flags OFF)

## Upgrade Notes
1. Copy `.env.example` → `.env` and fill real values (use absolute key paths).
2. Run smoke test: `python scripts/rpc_smoketest.py --env-file .env` (optionally `pip install websockets` first).
3. Point bots at `configs/core/drift_client.yaml`.
4. Confirm `/metrics` scrape and dashboards.
5. Use Redis flags for runtime toggles if configured.

## Assets
- `v1.17.0-RC_operator_pack.zip` — operator pack (env/config/smoke test/README)

## Verification Checklist
- [ ] Smoke test passes on staging RPC/WS
- [ ] Regression pack parity vs v16.9 confirmed
- [ ] Prometheus scrape healthy; key dashboards populated
- [ ] Risk rails match production policy
- [ ] Runbook acknowledged by ops

---

**If stable, promote this RC to GA as `v1.17.0`.**
