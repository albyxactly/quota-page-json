# Call-aligned Quota page (paste-ready)

Source: your live page (`pageDefinitionId` `6f268989-…`) patched for the 10 Dec Eran call.

## Files

| File | Use |
|------|-----|
| `quota_page_call_aligned.min.json` | **Paste this** into Extend page JSON |
| `quota_page_call_aligned.json` | Same, pretty-printed for review |
| `control_2230_kpi_filtered.json` | KPI strip fragment (already merged) |
| `rev_qw_kpis.sql` | Ensure view accepts `:v_manager` / `:v_territory` / `:v_seller` / `:v_pg_threshold_pp` |

## What changed vs your paste

1. **Advertisers** — `Margin Rule Override` CTA opens `e_yqw_margin_open` → page slideout `7af59395-…` (applies to all advertisers).
2. **KPIs** — `control_2230` binds `rev_qw_kpis` with **field** tokens (`{{gross_basis_fmtd}}` …) + filter vars; multi-var `control_2234` hidden.
3. **Filters** — Manager / Territory / Seller create/broadcast `e_quota_filters_changed` so KPIs + grids refresh.
4. **Margin slideout** — Rule ON · Rule OFF · threshold input · **Apply** · **Reset to 10pp** · impact KPIs · impacted-accounts table · nested advertiser walkthrough. Quick 10pp/15pp buttons hidden.
5. **Margin Rule tab** — stub that redirects to the slideout (safe if tab still visible).
6. **Quality** — scatter charts get X=`YoY Growth %`, Y=`Attainment Net Q1–Q3` and corrected quadrant titles.
7. Page-level Open CTA kept but **hidden** (event still available).

## Workflows the slideout expects

| Button | Workflow |
|--------|----------|
| Rule ON | `wf_yqw_margin_10pp` (or your ON = set threshold active) |
| Rule OFF | `wf_yqw_margin_off` |
| Apply | `wf_yqw_apply_margin_rule` |
| Reset to 10pp | `wf_yqw_margin_reset` (set threshold=10 + recompute; create if missing) |

After Apply / ON / OFF / Reset, fire `e_yqw_rule_changed` so KPIs, Advertisers grid, and slideout impact refresh.

## Paste steps

1. Extend → Quota page → export/backup current JSON.
2. Replace with `quota_page_call_aligned.min.json` contents.
3. Confirm slideout controlId is still `7af59395-c12f-46f0-800b-18cf3c2d49fe`.
4. Smoke: Advertisers CTA opens slideout → Rule OFF → Apply → KPIs/override count change → Rule ON / Reset to 10pp → close → grid matches.
5. Change Manager filter → KPI strip + grid update (not `undefined`).
