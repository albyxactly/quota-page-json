# Filters not updating KPIs / Advertisers grid

## Symptom
Manager = M01 but KPIs stay at All totals ($1.661B / $251.50M / 12 / -$7.69M) and grid still shows 100 accounts.

## Cause
1. KPI / grid queries missing `:v_manager` / `:v_territory` / `:v_seller` WHERE, **or**
2. Those controls do not list the filter variables (Extend will not pass them), **or**
3. Dropdown `change` only refreshes itself — KPI/grid never refresh.

## Fix (Extend)

### A. Queries must filter
Add to `rev_qw_kpis` and `q_yqw_adv_margin_grid` (same pattern):

```sql
WHERE (Coalesce(CAST(:v_manager AS VARCHAR), 'All') = 'All' OR manager = CAST(:v_manager AS VARCHAR))
  AND (Coalesce(CAST(:v_territory AS VARCHAR), 'All') = 'All' OR territory = CAST(:v_territory AS VARCHAR))
  AND (
        Coalesce(CAST(:v_seller AS VARCHAR), 'All') = 'All'
        OR seller = CAST(:v_seller AS VARCHAR)
        OR Coalesce(seller_2, '') = CAST(:v_seller AS VARCHAR)
      )
```

(Use your real column aliases: `b.manager`, `b.seller`, etc.)

### B. Control variables (required)
On **KPI Custom** (`control_2230`) and **Advertisers grid** (`control_2231`), add variables:
- `v_manager`
- `v_territory`
- `v_seller`
- `v_pg_threshold_pp`

KPI Custom: bind datasource `rev_qw_kpis`, use field tokens `{{gross_basis_fmtd}}` … (not unbound `{{v_*}}`).

### C. Events
On each filter dropdown `change`:
1. CREATE event `e_quota_filters_changed`
2. handlers include that event (after assign)

On KPI + Advertisers grid:
- BIND `e_quota_filters_changed` → `refresh`
- BIND `e_yqw_rule_changed` → `refresh`

### D. Event log warnings
`no method 'refresh' on listener 'd2036abf…' / '9878c2e0…'` = Quality scatter charts wrongly listening to a page `refresh` broadcast. Remove those BIND refresh handlers on the charts (or give them a real CREATE refresh). Unrelated to filters but cleans the log.

### Smoke
Set Manager = M01 → KPI gross/net drop below All, override count < 12, grid row count < 100.
