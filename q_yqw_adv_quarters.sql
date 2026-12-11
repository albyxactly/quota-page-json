-- VIEW NAME: q_yqw_adv_quarters
-- Quarterly history table inside advertiser detail slideout
-- Var: :v_advertiser_id
-- Columns: fiscal_year, quarter, source_type, formatted_gross, formatted_net,
--          formatted_pg_gross, formatted_margin, formatted_pg_mix, margin_role

SELECT
  r.fiscal_year,
  r.quarter,
  r.source_type,
  Concat('$', Cast(Cast(Coalesce(r.gross, 0) / 1000000.0 AS DECIMAL(18, 2)) AS VARCHAR), 'M') AS formatted_gross,
  CASE
    WHEN r.net IS NULL THEN '—'
    ELSE Concat('$', Cast(Cast(r.net / 1000000.0 AS DECIMAL(18, 2)) AS VARCHAR), 'M')
  END AS formatted_net,
  CASE
    WHEN r.pg_gross IS NULL THEN '—'
    ELSE Concat('$', Cast(Cast(r.pg_gross / 1000000.0 AS DECIMAL(18, 2)) AS VARCHAR), 'M')
  END AS formatted_pg_gross,
  CASE
    WHEN r.gross IS NULL OR r.gross = 0 OR r.net IS NULL THEN '—'
    WHEN (r.net / r.gross) BETWEEN 0 AND 1
      THEN Concat(Cast(Cast((r.net / r.gross) * 100 AS DECIMAL(18, 2)) AS VARCHAR), '%')
    ELSE 'invalid'
  END AS formatted_margin,
  CASE
    WHEN r.gross IS NULL OR r.gross = 0 OR r.pg_gross IS NULL THEN '—'
    ELSE Concat(Cast(Cast((r.pg_gross / r.gross) * 100 AS DECIMAL(18, 2)) AS VARCHAR), '%')
  END AS formatted_pg_mix,
  r.margin_role,
  r.advertiser_id
FROM (
  SELECT a.advertiser_id, '2025' AS fiscal_year, 'Q1' AS quarter, 'Actual' AS source_type, 1 AS sort_key,
    a.gross_rev_2025_q1 AS gross, a.net_rev_2025_q1 AS net, a.pg_gross_2025_q1 AS pg_gross, 'Avg pool' AS margin_role
  FROM $framework.rev_quota_workspace_advertisers a
  WHERE a.advertiser_id = CAST(:v_advertiser_id AS VARCHAR)
  UNION ALL
  SELECT a.advertiser_id, '2025', 'Q2', 'Actual', 2,
    a.gross_rev_2025_q2, a.net_rev_2025_q2, a.pg_gross_2025_q2, 'Avg pool'
  FROM $framework.rev_quota_workspace_advertisers a
  WHERE a.advertiser_id = CAST(:v_advertiser_id AS VARCHAR)
  UNION ALL
  SELECT a.advertiser_id, '2025', 'Q3', 'Actual', 3,
    a.gross_rev_2025_q3, a.net_rev_2025_q3, a.pg_gross_2025_q3, 'Avg pool'
  FROM $framework.rev_quota_workspace_advertisers a
  WHERE a.advertiser_id = CAST(:v_advertiser_id AS VARCHAR)
  UNION ALL
  SELECT a.advertiser_id, '2025', 'Q4', 'Actual', 4,
    a.gross_rev_2025_q4, a.net_rev_2025_q4, a.pg_gross_2025_q4, 'Avg + Floor pool'
  FROM $framework.rev_quota_workspace_advertisers a
  WHERE a.advertiser_id = CAST(:v_advertiser_id AS VARCHAR)
  UNION ALL
  SELECT a.advertiser_id, '2026', 'Q1', 'Actual', 5,
    a.gross_rev_2026_q1, a.net_rev_2026_q1, a.pg_gross_2026_q1, 'Avg pool + SQLY'
  FROM $framework.rev_quota_workspace_advertisers a
  WHERE a.advertiser_id = CAST(:v_advertiser_id AS VARCHAR)
  UNION ALL
  SELECT a.advertiser_id, '2026', 'Q2', 'Actual', 6,
    a.gross_rev_2026_q2, a.net_rev_2026_q2, a.pg_gross_2026_q2, 'Avg pool + SQLY'
  FROM $framework.rev_quota_workspace_advertisers a
  WHERE a.advertiser_id = CAST(:v_advertiser_id AS VARCHAR)
  UNION ALL
  SELECT a.advertiser_id, '2026', 'Q3', 'Actual', 7,
    a.gross_rev_2026_q3, a.net_rev_2026_q3, a.pg_gross_2026_q3, 'Avg pool + SQLY'
  FROM $framework.rev_quota_workspace_advertisers a
  WHERE a.advertiser_id = CAST(:v_advertiser_id AS VARCHAR)
  UNION ALL
  SELECT a.advertiser_id, '2026', 'Q4', 'QTD', 8,
    a.gross_rev_2026_q4_qtd, a.net_rev_2026_q4_qtd, a.pg_gross_2026_q4_qtd, 'History only (not in SQLY)'
  FROM $framework.rev_quota_workspace_advertisers a
  WHERE a.advertiser_id = CAST(:v_advertiser_id AS VARCHAR)
  UNION ALL
  SELECT a.advertiser_id, '2026', 'Q4', 'Visibility', 9,
    a.gross_rev_2026_q4_visibility, CAST(NULL AS DOUBLE), CAST(NULL AS DOUBLE), 'SQLY Q4 (default basis)'
  FROM $framework.rev_quota_workspace_advertisers a
  WHERE a.advertiser_id = CAST(:v_advertiser_id AS VARCHAR)
) r
ORDER BY r.sort_key;
