# Yahoo Quota Workspace — Playbook + 10 Dec call → Extend align

Sources: Eran V5 HTML (Slack) + call 10 Dec 2026 (`CALL_NOTES_2026-12-10.md`)

## Information architecture (locked)

**One Extend Quota page.**

| Surface | Role |
|---------|------|
| **Advertisers** tab | Portfolio KPIs + filters + simpler grid + **Open Margin Rule** + row → detail slideout |
| **Sellers** tab | Seller rollup (ADV-003/010 @ 50/50); row → advertiser list |
| **Quality** tab | Scatter + histogram (stay on tab for now) |
| **Margin Rule** | **Page-level slideout** from Advertisers (not a tab; applies to **all** accounts) |
| **History** | Defer as own tab; surface later on advertiser/page |

## Margin Rule slideout UX (from call)

1. Default: **Rule ON**, threshold **10**  
2. **Rule OFF** → threshold read-only; no floor in calc; hide reset  
3. **Rule ON** → editable threshold (any pp), **Apply**, **Reset to 10**  
4. Impact: # accounts capped, $ impact, mini table before→after  
5. Close slideout → Advertisers grid + KPIs already reflect live model  
6. Demo: **Reset demo data** to CSV + reset threshold  

## Advertiser detail slideout

- Full Excel fields for selected advertiser  
- Q4 **QTD** vs **Visibility** called out  
- Calc trace: Gross basis × Applied margin = 2027 Net (ADV-001 walk)  
- Optional live edits (margin / Q4 source) with instant recalc  

## Portfolio KPIs

Must respect `:v_manager` / `:v_territory` / `:v_seller` + `:v_pg_threshold_pp`  
(`rev_qw_kpis.sql` filter-aware).

| KPI @ 10pp (All) | Value |
|------------------|--------|
| 2027 Gross Basis (SQLY) | $1.661B |
| 2027 Net Quota (Std) | $251.50M |
| 2027 Net Quota (Floor) | $243.81M |
| Override accounts | 12 → 9 (10→15pp) |
| Floor rule impact | -$7.69M |

## Formulas

- Gross basis Q1–Q3 = 2026 Qn Gross; **Q4 = Visibility**  
- Avg margin = mean of valid Net÷Gross for 7 quarters ∈ **[0, 1]**  
- PG drop > threshold → Applied = min(Avg, 2025 floor); rising mix never fires  
- Seller rollup: 50% ADV-003 (S07/S03), ADV-010 (S04/S17)  

## Build tests A–E

- A: ADV-001 margin edit → nets + S01; restore  
- B: Q4 Vis → QTD → basis/net; restore  
- C: 10 → 15pp → 12→9; portfolio net; restore  
- D: Rule OFF / ADV-043 no floor  
- E: Quality All → East; both charts; axis labels  

## Status vs call

| Spec | Status | Next |
|------|--------|------|
| Margin as Advertisers slideout | In progress (`7af59395…`) | ON/OFF + Apply/Reset UX; impact table |
| KPI filter-aware | SQL updated | Paste `rev_qw_kpis.sql` + bind filter vars |
| Advertiser detail + calc trace | Partial | Full sheet fields + formula strip |
| Sellers tie-out + row drill | Shell | S01 filter demo; advertisers under seller |
| Quality axis labels | Missing | Add X/Y titles; keep as tab |
| Reset demo | Missing | Workflow back to CSV |
| Territory Primary/Secondary | Devan | FY27 header; split % column |
