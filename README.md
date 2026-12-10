# Quota page JSON (with KPI cards)

Paste `quota_page_with_kpi_cards.json` into Extend Designer for the Quota page.

- `control_1050` = Portfolio KPI Strip (after Header)
- Datasource: `$framework.rev_qw_kpis`
- Variable: `v_pg_threshold_pp`

Raw download:
https://raw.githubusercontent.com/albyxactly/quota-page-json/main/quota_page_with_kpi_cards.json


## Margin Rule slideout (v2 IA)

Paste into Extend as a **page-level** slideout (sibling of the tab container), not inside a tab.

| File | Use |
|------|-----|
| [`margin_rule_slideout.min.json`](./margin_rule_slideout.min.json) | Slideout control only |
| [`margin_rule_slideout_schema.json`](./margin_rule_slideout_schema.json) | Designer `{ "schema": ... }` wrapper |
| [`open_margin_rule_button.json`](./open_margin_rule_button.json) | Advertisers CTA → `e_yqw_margin_open` |
| [`quota_page_margin_in_slideout.min.json`](./quota_page_margin_in_slideout.min.json) | Full page with slideout wired |
| [`MARGIN_RULE_SLIDEOUT_HOWTO.md`](./MARGIN_RULE_SLIDEOUT_HOWTO.md) | Placement + events |

Raw: https://raw.githubusercontent.com/albyxactly/quota-page-json/cursor/margin-rule-slideout-7307/margin_rule_slideout.min.json
