# KPI cards showing `undefined`

## Cause
Custom strip used `{{v_gross_basis_fmtd}}` etc. Those only fill if a **Multi Variable Configurator** runs and fires `assign`. With no/empty bind or a Custom that declared `v_*` vars with `boundToField: null`, Extend renders **undefined**.

## Fix (Designer, 30 seconds)
1. Select the KPI **Custom** (`control_2230`).
2. Set **Datasource** → `$framework` / `rev_qw_kpis`.
3. Variables: only `v_pg_threshold_pp` (for the view param). Remove the six `v_gross_basis_fmtd`… entries.
4. Replace HTML tokens:
   - `{{v_gross_basis_fmtd}}` → `{{gross_basis_fmtd}}`
   - `{{v_net_quota_std_fmtd}}` → `{{net_quota_std_fmtd}}`
   - `{{v_net_quota_floor_fmtd}}` → `{{net_quota_floor_fmtd}}`
   - `{{v_threshold_pp}}` → `{{threshold_pp}}`
   - `{{v_override_count}}` → `{{override_count}}`
   - `{{v_floor_rule_impact_fmtd}}` → `{{floor_rule_impact_fmtd}}`
5. Events: `$onPageLoad` / `$onTabOpen` / `e_yqw_rule_changed` → `refresh` (CREATE `refresh`).
6. Optional: delete/hide the Multi Variable Configurator that was only feeding KPIs.

Or paste full page: `quota_page_fixed_slideout.min.json`  
Or paste just the control: `control_2230_kpi_fix.json`
