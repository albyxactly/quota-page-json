# KPI tiles follow Manager / Territory / Seller

## 1. Update view `rev_qw_kpis`
Replace SQL with `rev_qw_kpis.sql` (adds WHERE on `:v_manager`, `:v_territory`, `:v_seller`; seller also matches `seller_2_split`).

## 2. KPI Custom (control_2230)
- Datasource: `rev_qw_kpis`
- Variables: `v_manager`, `v_territory`, `v_seller`, `v_pg_threshold_pp`
- HTML tokens: `{{gross_basis_fmtd}}` … (field names, not `v_*`)
- Events: `$onTabOpen`, `$onPageLoad`, `e_yqw_rule_changed`, `e_quota_filters_changed`, `change` → `refresh`

## 3. Filter dropdowns
On Manager / Territory / Seller **change**: CREATE `e_quota_filters_changed` and BIND change → `refresh` + `e_quota_filters_changed`.

Paste control: `control_2230_kpi_filtered.json`  
Full page sample: `quota_page_kpis_filtered.min.json`
