# Quota page + Margin Rule slideout fixes

Applied to pageDefinitionId `6f268989-…` paste:

1. **Slideout event `id`s** — were still `8a3c071f-…`; now match live slideout `2b2f2225-b532-44e8-98f6-77cc1fb7a2c2`.
2. **Open CTA** — Advertisers `control_open_margin_rule` creates/fires `e_yqw_margin_open` (slideout binds → `show`).
3. **Duplicate controls** — removed threshold/Apply/override grid from Margin Rule **tab** (same controlIds as slideout). Tab is a stub that also opens the slideout.
4. **Header copy** — Margin Rule called out as page-level slideout.
5. **KPI refresh** — multi-var + strip listen to `e_yqw_rule_changed` / tab open; strip declares `v_*` vars.
6. **Advertisers grid** — binds `v_advertiser_id` / `v_seller_id`, creates `e_yqw_adv_open`, refreshes on rule change.

Paste: `quota_page_fixed_slideout.min.json`
