# Margin Rule → page-level slideout

## Paste-ready files
- `margin_rule_slideout.json` — slideout control (controlId `8a3c071f-f8ad-4ae9-8274-9528f5f023a5`)
- `margin_rule_slideout_schema.json` — same wrapped as `{ "schema": ... }` for designer stub paste
- `open_margin_rule_button.json` — Advertisers CTA that fires `e_yqw_margin_open`
- `quota_page_margin_in_slideout.min.json` — full page with slideout at page root + button + tab stub

## Placement
1. Put the slideout as a **page-level** sibling of the tab container (not inside any tab).
2. Put **Open Margin Rule** on Advertisers (after filters / near KPIs).
3. Slideout binds `open` + `e_yqw_margin_open` → `show`. Button creates those events on click.
4. Nested `control_yqw_slideout` (advertiser walkthrough) stays inside the Margin Rule slideout.

## Contained controls
header · threshold input · Apply · 10pp · 15pp · Rule OFF · KPIs · advertiser grid · seller impact · nested adv slideout

Hidden/legacy left out of the slideout: old section blurb, reset, override list duplicate, audit (History tab still has audit).

## Events
- Workflows still broadcast `e_yqw_rule_changed` (grids/KPIs/header refresh).
- Page load hides the Margin Rule slideout.
