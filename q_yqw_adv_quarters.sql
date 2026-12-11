-- VIEW NAME: q_yqw_adv_quarters
-- Advertiser detail slideout — quarterly grid (ONE advertiser)
-- Var: :v_advertiser_id  (from Advertisers grid row click)
-- Live Yahoo/Extend form (FormatNumber). Keep Q4 QTD + VISIBILITY as separate rows.

Select
  advertiser_id,
  fiscal_year,
  quarter,
  source_type,
  gross_rev,
  net_rev,
  pg_gross,
  margin_pct,
  pg_mix_pct,
  FormatNumber(gross_rev, '$#,###,###.##') As formatted_gross,
  FormatNumber(Coalesce(net_rev, 0), '$#,###,###.##') As formatted_net,
  FormatNumber(Coalesce(pg_gross, 0), '$#,###,###.##') As formatted_pg_gross,
  Case When margin_pct Is Null Then '' Else FormatNumber(margin_pct * 100, '##0.000') || '%' End As formatted_margin,
  Case When pg_mix_pct Is Null Then '' Else FormatNumber(pg_mix_pct * 100, '##0.00') || '%' End As formatted_pg_mix,
  margin_role
From (
  Select a.advertiser_id, 2025 As fiscal_year, 1 As quarter, 'ACTUAL' As source_type,
    a.gross_rev_2025_q1 As gross_rev, a.net_rev_2025_q1 As net_rev, a.pg_gross_2025_q1 As pg_gross,
    Case When a.gross_rev_2025_q1 Is Null Or a.gross_rev_2025_q1 = 0 Or a.net_rev_2025_q1 Is Null Then Null
         Else a.net_rev_2025_q1 / a.gross_rev_2025_q1 End As margin_pct,
    Case When a.gross_rev_2025_q1 Is Null Or a.gross_rev_2025_q1 = 0 Then Null
         Else Coalesce(a.pg_gross_2025_q1, 0) / a.gross_rev_2025_q1 End As pg_mix_pct,
    Case When a.gross_rev_2025_q1 Is Not Null And a.gross_rev_2025_q1 <> 0 And a.net_rev_2025_q1 Is Not Null
              And (a.net_rev_2025_q1 / a.gross_rev_2025_q1) Between 0 And 1 Then 'In avg' Else '' End As margin_role
  From $framework.rev_quota_workspace_advertisers a Where a.advertiser_id = :v_advertiser_id
  Union All
  Select a.advertiser_id, 2025, 2, 'ACTUAL', a.gross_rev_2025_q2, a.net_rev_2025_q2, a.pg_gross_2025_q2,
    Case When a.gross_rev_2025_q2 Is Null Or a.gross_rev_2025_q2 = 0 Or a.net_rev_2025_q2 Is Null Then Null Else a.net_rev_2025_q2 / a.gross_rev_2025_q2 End,
    Case When a.gross_rev_2025_q2 Is Null Or a.gross_rev_2025_q2 = 0 Then Null Else Coalesce(a.pg_gross_2025_q2, 0) / a.gross_rev_2025_q2 End,
    Case When a.gross_rev_2025_q2 Is Not Null And a.gross_rev_2025_q2 <> 0 And a.net_rev_2025_q2 Is Not Null And (a.net_rev_2025_q2 / a.gross_rev_2025_q2) Between 0 And 1 Then 'In avg' Else '' End
  From $framework.rev_quota_workspace_advertisers a Where a.advertiser_id = :v_advertiser_id
  Union All
  Select a.advertiser_id, 2025, 3, 'ACTUAL', a.gross_rev_2025_q3, a.net_rev_2025_q3, a.pg_gross_2025_q3,
    Case When a.gross_rev_2025_q3 Is Null Or a.gross_rev_2025_q3 = 0 Or a.net_rev_2025_q3 Is Null Then Null Else a.net_rev_2025_q3 / a.gross_rev_2025_q3 End,
    Case When a.gross_rev_2025_q3 Is Null Or a.gross_rev_2025_q3 = 0 Then Null Else Coalesce(a.pg_gross_2025_q3, 0) / a.gross_rev_2025_q3 End,
    Case When a.gross_rev_2025_q3 Is Not Null And a.gross_rev_2025_q3 <> 0 And a.net_rev_2025_q3 Is Not Null And (a.net_rev_2025_q3 / a.gross_rev_2025_q3) Between 0 And 1 Then 'In avg' Else '' End
  From $framework.rev_quota_workspace_advertisers a Where a.advertiser_id = :v_advertiser_id
  Union All
  Select a.advertiser_id, 2025, 4, 'ACTUAL', a.gross_rev_2025_q4, a.net_rev_2025_q4, a.pg_gross_2025_q4,
    Case When a.gross_rev_2025_q4 Is Null Or a.gross_rev_2025_q4 = 0 Or a.net_rev_2025_q4 Is Null Then Null Else a.net_rev_2025_q4 / a.gross_rev_2025_q4 End,
    Case When a.gross_rev_2025_q4 Is Null Or a.gross_rev_2025_q4 = 0 Then Null Else Coalesce(a.pg_gross_2025_q4, 0) / a.gross_rev_2025_q4 End,
    Case When a.gross_rev_2025_q4 Is Not Null And a.gross_rev_2025_q4 <> 0 And a.net_rev_2025_q4 Is Not Null And (a.net_rev_2025_q4 / a.gross_rev_2025_q4) Between 0 And 1 Then 'In avg' Else '' End
  From $framework.rev_quota_workspace_advertisers a Where a.advertiser_id = :v_advertiser_id
  Union All
  Select a.advertiser_id, 2026, 1, 'ACTUAL', a.gross_rev_2026_q1, a.net_rev_2026_q1, a.pg_gross_2026_q1,
    Case When a.gross_rev_2026_q1 Is Null Or a.gross_rev_2026_q1 = 0 Or a.net_rev_2026_q1 Is Null Then Null Else a.net_rev_2026_q1 / a.gross_rev_2026_q1 End,
    Case When a.gross_rev_2026_q1 Is Null Or a.gross_rev_2026_q1 = 0 Then Null Else Coalesce(a.pg_gross_2026_q1, 0) / a.gross_rev_2026_q1 End,
    Case When a.gross_rev_2026_q1 Is Not Null And a.gross_rev_2026_q1 <> 0 And a.net_rev_2026_q1 Is Not Null And (a.net_rev_2026_q1 / a.gross_rev_2026_q1) Between 0 And 1 Then 'In avg' Else '' End
  From $framework.rev_quota_workspace_advertisers a Where a.advertiser_id = :v_advertiser_id
  Union All
  Select a.advertiser_id, 2026, 2, 'ACTUAL', a.gross_rev_2026_q2, a.net_rev_2026_q2, a.pg_gross_2026_q2,
    Case When a.gross_rev_2026_q2 Is Null Or a.gross_rev_2026_q2 = 0 Or a.net_rev_2026_q2 Is Null Then Null Else a.net_rev_2026_q2 / a.gross_rev_2026_q2 End,
    Case When a.gross_rev_2026_q2 Is Null Or a.gross_rev_2026_q2 = 0 Then Null Else Coalesce(a.pg_gross_2026_q2, 0) / a.gross_rev_2026_q2 End,
    Case When a.gross_rev_2026_q2 Is Not Null And a.gross_rev_2026_q2 <> 0 And a.net_rev_2026_q2 Is Not Null And (a.net_rev_2026_q2 / a.gross_rev_2026_q2) Between 0 And 1 Then 'In avg' Else '' End
  From $framework.rev_quota_workspace_advertisers a Where a.advertiser_id = :v_advertiser_id
  Union All
  Select a.advertiser_id, 2026, 3, 'ACTUAL', a.gross_rev_2026_q3, a.net_rev_2026_q3, a.pg_gross_2026_q3,
    Case When a.gross_rev_2026_q3 Is Null Or a.gross_rev_2026_q3 = 0 Or a.net_rev_2026_q3 Is Null Then Null Else a.net_rev_2026_q3 / a.gross_rev_2026_q3 End,
    Case When a.gross_rev_2026_q3 Is Null Or a.gross_rev_2026_q3 = 0 Then Null Else Coalesce(a.pg_gross_2026_q3, 0) / a.gross_rev_2026_q3 End,
    Case When a.gross_rev_2026_q3 Is Not Null And a.gross_rev_2026_q3 <> 0 And a.net_rev_2026_q3 Is Not Null And (a.net_rev_2026_q3 / a.gross_rev_2026_q3) Between 0 And 1 Then 'In avg' Else '' End
  From $framework.rev_quota_workspace_advertisers a Where a.advertiser_id = :v_advertiser_id
  Union All
  Select a.advertiser_id, 2026, 4, 'QTD', a.gross_rev_2026_q4_qtd, a.net_rev_2026_q4_qtd, a.pg_gross_2026_q4_qtd,
    Case When a.gross_rev_2026_q4_qtd Is Null Or a.gross_rev_2026_q4_qtd = 0 Or a.net_rev_2026_q4_qtd Is Null Then Null Else a.net_rev_2026_q4_qtd / a.gross_rev_2026_q4_qtd End,
    Case When a.gross_rev_2026_q4_qtd Is Null Or a.gross_rev_2026_q4_qtd = 0 Then Null Else Coalesce(a.pg_gross_2026_q4_qtd, 0) / a.gross_rev_2026_q4_qtd End,
    'Q4 QTD (not default basis)' As margin_role
  From $framework.rev_quota_workspace_advertisers a Where a.advertiser_id = :v_advertiser_id
  Union All
  Select a.advertiser_id, 2026, 4, 'VISIBILITY', a.gross_rev_2026_q4_visibility, Null, Null,
    Null, Null, 'Q4 Visibility basis' As margin_role
  From $framework.rev_quota_workspace_advertisers a Where a.advertiser_id = :v_advertiser_id
) q
Order By fiscal_year, quarter, source_type;
