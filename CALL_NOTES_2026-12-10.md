# Yahoo Quota call notes — 10 Dec 2026 (IST evening / ~10:05 AM caller TZ)

Working artifact: Eran’s latest HTML (V5 in Slack). Claude/older playbooks de-emphasized.

## Decisions (locked)

| Topic | Decision |
|-------|----------|
| Margin Rule | **Not its own tab** — large **slideout from Advertisers tab** (applies to **all** advertisers, not one row) |
| Advertiser row click | **Detail slideout** with full Excel fields + **calc trace** (basis × margin = net); Q4 QTD vs Visibility |
| Main Advertisers grid | Simpler key columns + 2027 net; filters refresh KPIs + grid |
| Margin UX | **Rule ON/OFF** (default ON). ON → editable threshold (default **10**), Apply, Reset to 10. OFF → threshold read-only / no reset; calc ignores floor |
| Threshold | Any number (not only 10/15 buttons); show who/impact vs default |
| Sellers | Rollup of advertisers; filter ties out to Advertisers; row → advertisers list only (no full rebuild) |
| Quality | Keep as tab for now; may become slideout later — **do not move yet** |
| History/Audit | Prefer advertiser/page surface later; **defer own tab** |
| Demo hygiene | **Reset demo** back to CSV defaults + reset threshold |
| Source of truth | Eran V5 HTML in Slack |

## Run-of-show Eran wants

1. **Advertisers** — prove 100 accounts loaded; Gross history; click ADV-001 → walk SQLY × 7.12% → net; Q4 Vis vs QTD  
2. **Sellers** — filter S01; advertiser count / nets tie out  
3. **Margin slideout** — start Rule ON @ 10pp → change threshold / Rule OFF → impact KPIs + impacted list → close → main grid updates  
4. **Quality** — filters update scatter + histogram; axis labels  

## Action items

### Quota page (Akshay / Cursor / Kunal)

- [x] Fold Margin Rule into **Advertisers** open-slideout CTA (page-level); deprecate Margin Rule tab  
- [x] Margin slideout: Rule ON/OFF radio, threshold input, Apply, Reset-to-10, Rule OFF behavior  
- [x] Impact strip: accounts impacted, $ impact vs std/default; impacted-accounts mini table  
- [ ] Advertiser **detail** slideout: full sheet fields + calc trace; Q4 QTD + Visibility  
- [x] KPI tiles + grids refresh on Manager / Territory / Seller (`rev_qw_kpis` filters)  
- [ ] Inline edit margin / Q4 source → live recalc (Tests A–B)  
- [ ] Sellers row drill → advertiser list for that seller  
- [ ] Reset demo / reset threshold workflows  
- [x] Keep Quality on tab; add **X/Y axis labels** on scatter plots  
- [ ] (Later) Quality as slideout; scatter point drill if platform supports  

### Territory definition (Devan) — Yahoo env

- [ ] Rename ownership → **Primary** / **Secondary** (secondary blank except ADV-003 / ADV-010)  
- [ ] Add **ownership split** column (`100%` or `50% / 50%`)  
- [ ] Header: Active/Planning period **FY27**; drop Model + top filter dropdowns  
- [ ] Territory tree / hierarchy drill (already starting)  

## Anchors to keep proving

- ADV-001 @ 10pp: ~$8.62M std → ~$4.52M floored; PG drop ~40.4pp  
- 10pp → 15pp: overrides **12 → 9**  
- Rule OFF: no floors; ADV-043 rising mix never fires  
- S01 uncapped ~$18.10M / floored ~$14.00M  
