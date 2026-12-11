-- VIEW NAME: rev_qw_margin_slideout_kpis  (or reuse rev_qw_kpis with these extra cols)
-- Margin Rule slideout KPI strip — ONE row
-- Vars: :v_pg_threshold_pp :v_manager :v_territory :v_seller  (filters default All)
-- Shows LIVE threshold vs FIXED 10pp default (+ deltas)

SELECT
  k.threshold_pp,
  10 AS default_threshold_pp,

  k.gross_basis_2027,
  k.net_quota_std,
  k.net_quota_floor,              -- live @ :v_pg_threshold_pp
  k.net_quota_floor_default_10,   -- same portfolio @ 10pp
  k.override_count,
  k.override_count_default_10,
  k.floor_rule_impact,            -- live − std
  k.floor_rule_impact_default_10, -- 10pp − std
  k.delta_net_vs_10,              -- live floor net − 10pp floor net
  k.delta_overrides_vs_10,        -- live overrides − 10pp overrides

  Concat('$', Cast(Cast(k.gross_basis_2027 / 1000000000.0 AS DECIMAL(18,3)) AS VARCHAR), 'B') AS gross_basis_fmtd,
  Concat('$', Cast(Cast(k.net_quota_std / 1000000.0 AS DECIMAL(18,2)) AS VARCHAR), 'M') AS net_quota_std_fmtd,
  Concat('$', Cast(Cast(k.net_quota_floor / 1000000.0 AS DECIMAL(18,2)) AS VARCHAR), 'M') AS net_quota_floor_fmtd,
  Concat('$', Cast(Cast(k.net_quota_floor_default_10 / 1000000.0 AS DECIMAL(18,2)) AS VARCHAR), 'M') AS net_quota_floor_10_fmtd,
  Concat(
    CASE WHEN k.floor_rule_impact < 0 THEN '-' ELSE '' END, '$',
    Cast(Cast(CASE WHEN k.floor_rule_impact < 0 THEN -k.floor_rule_impact ELSE k.floor_rule_impact END / 1000000.0 AS DECIMAL(18,2)) AS VARCHAR),
    'M'
  ) AS floor_rule_impact_fmtd,
  Concat(
    CASE WHEN k.delta_net_vs_10 < 0 THEN '-' ELSE '+' END, '$',
    Cast(Cast(CASE WHEN k.delta_net_vs_10 < 0 THEN -k.delta_net_vs_10 ELSE k.delta_net_vs_10 END / 1000000.0 AS DECIMAL(18,2)) AS VARCHAR),
    'M vs 10pp'
  ) AS delta_net_vs_10_fmtd,
  Concat(
    CASE WHEN k.delta_overrides_vs_10 < 0 THEN '' ELSE '+' END,
    Cast(Cast(k.delta_overrides_vs_10 AS DECIMAL(18,0)) AS VARCHAR),
    ' vs 10pp'
  ) AS delta_overrides_vs_10_fmtd,
  Concat(Cast(Cast(k.threshold_pp AS DECIMAL(18,0)) AS VARCHAR), 'pp') AS formatted_threshold
FROM (
  SELECT
    Coalesce(CAST(:v_pg_threshold_pp AS DOUBLE), 10) AS threshold_pp,
    SUM(b.gross_basis_2027) AS gross_basis_2027,
    SUM(b.net_std) AS net_quota_std,
    SUM(b.net_live) AS net_quota_floor,
    SUM(b.net_at_10) AS net_quota_floor_default_10,
    SUM(CASE WHEN b.rule_fires = 1 THEN 1 ELSE 0 END) AS override_count,
    SUM(CASE WHEN b.rule_fires_10 = 1 THEN 1 ELSE 0 END) AS override_count_default_10,
    SUM(b.net_live) - SUM(b.net_std) AS floor_rule_impact,
    SUM(b.net_at_10) - SUM(b.net_std) AS floor_rule_impact_default_10,
    SUM(b.net_live) - SUM(b.net_at_10) AS delta_net_vs_10,
    SUM(CASE WHEN b.rule_fires = 1 THEN 1 ELSE 0 END)
      - SUM(CASE WHEN b.rule_fires_10 = 1 THEN 1 ELSE 0 END) AS delta_overrides_vs_10
  FROM (
    SELECT
      x.manager,
      x.territory,
      x.seller,
      x.seller_2,
      x.gross_basis_2027,
      x.gross_basis_2027 * x.avg_margin AS net_std,

      CASE WHEN x.pg_drop_pp > Coalesce(CAST(:v_pg_threshold_pp AS DOUBLE), 10) THEN 1 ELSE 0 END AS rule_fires,
      CASE WHEN x.pg_drop_pp > 10 THEN 1 ELSE 0 END AS rule_fires_10,

      x.gross_basis_2027 * CASE
        WHEN x.pg_drop_pp > Coalesce(CAST(:v_pg_threshold_pp AS DOUBLE), 10)
          THEN CASE WHEN x.avg_margin < x.floor_margin THEN x.avg_margin ELSE x.floor_margin END
        ELSE x.avg_margin
      END AS net_live,

      x.gross_basis_2027 * CASE
        WHEN x.pg_drop_pp > 10
          THEN CASE WHEN x.avg_margin < x.floor_margin THEN x.avg_margin ELSE x.floor_margin END
        ELSE x.avg_margin
      END AS net_at_10
    FROM (
      SELECT
        a.manager,
        a.territory,
        a.seller_current AS seller,
        a.seller_2_split AS seller_2,
        Coalesce(a.gross_rev_2026_q1, 0)
          + Coalesce(a.gross_rev_2026_q2, 0)
          + Coalesce(a.gross_rev_2026_q3, 0)
          + Coalesce(a.gross_rev_2026_q4_visibility, 0) AS gross_basis_2027,
        (
            CASE WHEN a.gross_rev_2025_q1 IS NOT NULL AND a.gross_rev_2025_q1 <> 0 AND a.net_rev_2025_q1 IS NOT NULL
                  AND (a.net_rev_2025_q1 / a.gross_rev_2025_q1) BETWEEN 0 AND 1
                 THEN a.net_rev_2025_q1 / a.gross_rev_2025_q1 ELSE 0 END
          + CASE WHEN a.gross_rev_2025_q2 IS NOT NULL AND a.gross_rev_2025_q2 <> 0 AND a.net_rev_2025_q2 IS NOT NULL
                  AND (a.net_rev_2025_q2 / a.gross_rev_2025_q2) BETWEEN 0 AND 1
                 THEN a.net_rev_2025_q2 / a.gross_rev_2025_q2 ELSE 0 END
          + CASE WHEN a.gross_rev_2025_q3 IS NOT NULL AND a.gross_rev_2025_q3 <> 0 AND a.net_rev_2025_q3 IS NOT NULL
                  AND (a.net_rev_2025_q3 / a.gross_rev_2025_q3) BETWEEN 0 AND 1
                 THEN a.net_rev_2025_q3 / a.gross_rev_2025_q3 ELSE 0 END
          + CASE WHEN a.gross_rev_2025_q4 IS NOT NULL AND a.gross_rev_2025_q4 <> 0 AND a.net_rev_2025_q4 IS NOT NULL
                  AND (a.net_rev_2025_q4 / a.gross_rev_2025_q4) BETWEEN 0 AND 1
                 THEN a.net_rev_2025_q4 / a.gross_rev_2025_q4 ELSE 0 END
          + CASE WHEN a.gross_rev_2026_q1 IS NOT NULL AND a.gross_rev_2026_q1 <> 0 AND a.net_rev_2026_q1 IS NOT NULL
                  AND (a.net_rev_2026_q1 / a.gross_rev_2026_q1) BETWEEN 0 AND 1
                 THEN a.net_rev_2026_q1 / a.gross_rev_2026_q1 ELSE 0 END
          + CASE WHEN a.gross_rev_2026_q2 IS NOT NULL AND a.gross_rev_2026_q2 <> 0 AND a.net_rev_2026_q2 IS NOT NULL
                  AND (a.net_rev_2026_q2 / a.gross_rev_2026_q2) BETWEEN 0 AND 1
                 THEN a.net_rev_2026_q2 / a.gross_rev_2026_q2 ELSE 0 END
          + CASE WHEN a.gross_rev_2026_q3 IS NOT NULL AND a.gross_rev_2026_q3 <> 0 AND a.net_rev_2026_q3 IS NOT NULL
                  AND (a.net_rev_2026_q3 / a.gross_rev_2026_q3) BETWEEN 0 AND 1
                 THEN a.net_rev_2026_q3 / a.gross_rev_2026_q3 ELSE 0 END
        )
        / NullIf(
              CASE WHEN a.gross_rev_2025_q1 IS NOT NULL AND a.gross_rev_2025_q1 <> 0 AND a.net_rev_2025_q1 IS NOT NULL
                    AND (a.net_rev_2025_q1 / a.gross_rev_2025_q1) BETWEEN 0 AND 1 THEN 1 ELSE 0 END
            + CASE WHEN a.gross_rev_2025_q2 IS NOT NULL AND a.gross_rev_2025_q2 <> 0 AND a.net_rev_2025_q2 IS NOT NULL
                    AND (a.net_rev_2025_q2 / a.gross_rev_2025_q2) BETWEEN 0 AND 1 THEN 1 ELSE 0 END
            + CASE WHEN a.gross_rev_2025_q3 IS NOT NULL AND a.gross_rev_2025_q3 <> 0 AND a.net_rev_2025_q3 IS NOT NULL
                    AND (a.net_rev_2025_q3 / a.gross_rev_2025_q3) BETWEEN 0 AND 1 THEN 1 ELSE 0 END
            + CASE WHEN a.gross_rev_2025_q4 IS NOT NULL AND a.gross_rev_2025_q4 <> 0 AND a.net_rev_2025_q4 IS NOT NULL
                    AND (a.net_rev_2025_q4 / a.gross_rev_2025_q4) BETWEEN 0 AND 1 THEN 1 ELSE 0 END
            + CASE WHEN a.gross_rev_2026_q1 IS NOT NULL AND a.gross_rev_2026_q1 <> 0 AND a.net_rev_2026_q1 IS NOT NULL
                    AND (a.net_rev_2026_q1 / a.gross_rev_2026_q1) BETWEEN 0 AND 1 THEN 1 ELSE 0 END
            + CASE WHEN a.gross_rev_2026_q2 IS NOT NULL AND a.gross_rev_2026_q2 <> 0 AND a.net_rev_2026_q2 IS NOT NULL
                    AND (a.net_rev_2026_q2 / a.gross_rev_2026_q2) BETWEEN 0 AND 1 THEN 1 ELSE 0 END
            + CASE WHEN a.gross_rev_2026_q3 IS NOT NULL AND a.gross_rev_2026_q3 <> 0 AND a.net_rev_2026_q3 IS NOT NULL
                    AND (a.net_rev_2026_q3 / a.gross_rev_2026_q3) BETWEEN 0 AND 1 THEN 1 ELSE 0 END
        , 0) AS avg_margin,
        CASE
          WHEN Coalesce(CASE WHEN a.gross_rev_2025_q1 IS NOT NULL AND a.gross_rev_2025_q1 <> 0 AND a.net_rev_2025_q1 IS NOT NULL AND (a.net_rev_2025_q1 / a.gross_rev_2025_q1) BETWEEN 0 AND 1 THEN a.net_rev_2025_q1 / a.gross_rev_2025_q1 END, 1)
             <= Coalesce(CASE WHEN a.gross_rev_2025_q2 IS NOT NULL AND a.gross_rev_2025_q2 <> 0 AND a.net_rev_2025_q2 IS NOT NULL AND (a.net_rev_2025_q2 / a.gross_rev_2025_q2) BETWEEN 0 AND 1 THEN a.net_rev_2025_q2 / a.gross_rev_2025_q2 END, 1)
           AND Coalesce(CASE WHEN a.gross_rev_2025_q1 IS NOT NULL AND a.gross_rev_2025_q1 <> 0 AND a.net_rev_2025_q1 IS NOT NULL AND (a.net_rev_2025_q1 / a.gross_rev_2025_q1) BETWEEN 0 AND 1 THEN a.net_rev_2025_q1 / a.gross_rev_2025_q1 END, 1)
             <= Coalesce(CASE WHEN a.gross_rev_2025_q3 IS NOT NULL AND a.gross_rev_2025_q3 <> 0 AND a.net_rev_2025_q3 IS NOT NULL AND (a.net_rev_2025_q3 / a.gross_rev_2025_q3) BETWEEN 0 AND 1 THEN a.net_rev_2025_q3 / a.gross_rev_2025_q3 END, 1)
           AND Coalesce(CASE WHEN a.gross_rev_2025_q1 IS NOT NULL AND a.gross_rev_2025_q1 <> 0 AND a.net_rev_2025_q1 IS NOT NULL AND (a.net_rev_2025_q1 / a.gross_rev_2025_q1) BETWEEN 0 AND 1 THEN a.net_rev_2025_q1 / a.gross_rev_2025_q1 END, 1)
             <= Coalesce(CASE WHEN a.gross_rev_2025_q4 IS NOT NULL AND a.gross_rev_2025_q4 <> 0 AND a.net_rev_2025_q4 IS NOT NULL AND (a.net_rev_2025_q4 / a.gross_rev_2025_q4) BETWEEN 0 AND 1 THEN a.net_rev_2025_q4 / a.gross_rev_2025_q4 END, 1)
          THEN Coalesce(CASE WHEN a.gross_rev_2025_q1 IS NOT NULL AND a.gross_rev_2025_q1 <> 0 AND a.net_rev_2025_q1 IS NOT NULL AND (a.net_rev_2025_q1 / a.gross_rev_2025_q1) BETWEEN 0 AND 1 THEN a.net_rev_2025_q1 / a.gross_rev_2025_q1 END, 1)
          WHEN Coalesce(CASE WHEN a.gross_rev_2025_q2 IS NOT NULL AND a.gross_rev_2025_q2 <> 0 AND a.net_rev_2025_q2 IS NOT NULL AND (a.net_rev_2025_q2 / a.gross_rev_2025_q2) BETWEEN 0 AND 1 THEN a.net_rev_2025_q2 / a.gross_rev_2025_q2 END, 1)
             <= Coalesce(CASE WHEN a.gross_rev_2025_q3 IS NOT NULL AND a.gross_rev_2025_q3 <> 0 AND a.net_rev_2025_q3 IS NOT NULL AND (a.net_rev_2025_q3 / a.gross_rev_2025_q3) BETWEEN 0 AND 1 THEN a.net_rev_2025_q3 / a.gross_rev_2025_q3 END, 1)
           AND Coalesce(CASE WHEN a.gross_rev_2025_q2 IS NOT NULL AND a.gross_rev_2025_q2 <> 0 AND a.net_rev_2025_q2 IS NOT NULL AND (a.net_rev_2025_q2 / a.gross_rev_2025_q2) BETWEEN 0 AND 1 THEN a.net_rev_2025_q2 / a.gross_rev_2025_q2 END, 1)
             <= Coalesce(CASE WHEN a.gross_rev_2025_q4 IS NOT NULL AND a.gross_rev_2025_q4 <> 0 AND a.net_rev_2025_q4 IS NOT NULL AND (a.net_rev_2025_q4 / a.gross_rev_2025_q4) BETWEEN 0 AND 1 THEN a.net_rev_2025_q4 / a.gross_rev_2025_q4 END, 1)
          THEN Coalesce(CASE WHEN a.gross_rev_2025_q2 IS NOT NULL AND a.gross_rev_2025_q2 <> 0 AND a.net_rev_2025_q2 IS NOT NULL AND (a.net_rev_2025_q2 / a.gross_rev_2025_q2) BETWEEN 0 AND 1 THEN a.net_rev_2025_q2 / a.gross_rev_2025_q2 END, 1)
          WHEN Coalesce(CASE WHEN a.gross_rev_2025_q3 IS NOT NULL AND a.gross_rev_2025_q3 <> 0 AND a.net_rev_2025_q3 IS NOT NULL AND (a.net_rev_2025_q3 / a.gross_rev_2025_q3) BETWEEN 0 AND 1 THEN a.net_rev_2025_q3 / a.gross_rev_2025_q3 END, 1)
             <= Coalesce(CASE WHEN a.gross_rev_2025_q4 IS NOT NULL AND a.gross_rev_2025_q4 <> 0 AND a.net_rev_2025_q4 IS NOT NULL AND (a.net_rev_2025_q4 / a.gross_rev_2025_q4) BETWEEN 0 AND 1 THEN a.net_rev_2025_q4 / a.gross_rev_2025_q4 END, 1)
          THEN Coalesce(CASE WHEN a.gross_rev_2025_q3 IS NOT NULL AND a.gross_rev_2025_q3 <> 0 AND a.net_rev_2025_q3 IS NOT NULL AND (a.net_rev_2025_q3 / a.gross_rev_2025_q3) BETWEEN 0 AND 1 THEN a.net_rev_2025_q3 / a.gross_rev_2025_q3 END, 1)
          ELSE Coalesce(CASE WHEN a.gross_rev_2025_q4 IS NOT NULL AND a.gross_rev_2025_q4 <> 0 AND a.net_rev_2025_q4 IS NOT NULL AND (a.net_rev_2025_q4 / a.gross_rev_2025_q4) BETWEEN 0 AND 1 THEN a.net_rev_2025_q4 / a.gross_rev_2025_q4 END, 1)
        END AS floor_margin,
        (
          (
            CASE WHEN a.gross_rev_2025_q1 IS NULL OR a.gross_rev_2025_q1 = 0 THEN 0 ELSE Coalesce(a.pg_gross_2025_q1, 0) / a.gross_rev_2025_q1 END
          + CASE WHEN a.gross_rev_2025_q2 IS NULL OR a.gross_rev_2025_q2 = 0 THEN 0 ELSE Coalesce(a.pg_gross_2025_q2, 0) / a.gross_rev_2025_q2 END
          + CASE WHEN a.gross_rev_2025_q3 IS NULL OR a.gross_rev_2025_q3 = 0 THEN 0 ELSE Coalesce(a.pg_gross_2025_q3, 0) / a.gross_rev_2025_q3 END
          + CASE WHEN a.gross_rev_2025_q4 IS NULL OR a.gross_rev_2025_q4 = 0 THEN 0 ELSE Coalesce(a.pg_gross_2025_q4, 0) / a.gross_rev_2025_q4 END
          ) / NullIf(
              CASE WHEN a.gross_rev_2025_q1 IS NULL THEN 0 ELSE 1 END
            + CASE WHEN a.gross_rev_2025_q2 IS NULL THEN 0 ELSE 1 END
            + CASE WHEN a.gross_rev_2025_q3 IS NULL THEN 0 ELSE 1 END
            + CASE WHEN a.gross_rev_2025_q4 IS NULL THEN 0 ELSE 1 END
          , 0)
          -
          (
            CASE WHEN a.gross_rev_2026_q1 IS NULL OR a.gross_rev_2026_q1 = 0 THEN 0 ELSE Coalesce(a.pg_gross_2026_q1, 0) / a.gross_rev_2026_q1 END
          + CASE WHEN a.gross_rev_2026_q2 IS NULL OR a.gross_rev_2026_q2 = 0 THEN 0 ELSE Coalesce(a.pg_gross_2026_q2, 0) / a.gross_rev_2026_q2 END
          + CASE WHEN a.gross_rev_2026_q3 IS NULL OR a.gross_rev_2026_q3 = 0 THEN 0 ELSE Coalesce(a.pg_gross_2026_q3, 0) / a.gross_rev_2026_q3 END
          ) / NullIf(
              CASE WHEN a.gross_rev_2026_q1 IS NULL THEN 0 ELSE 1 END
            + CASE WHEN a.gross_rev_2026_q2 IS NULL THEN 0 ELSE 1 END
            + CASE WHEN a.gross_rev_2026_q3 IS NULL THEN 0 ELSE 1 END
          , 0)
        ) * 100 AS pg_drop_pp
      FROM $framework.rev_quota_workspace_advertisers a
    ) x
  ) b
  WHERE (Coalesce(CAST(:v_manager AS VARCHAR), 'All') = 'All' OR b.manager = CAST(:v_manager AS VARCHAR))
    AND (Coalesce(CAST(:v_territory AS VARCHAR), 'All') = 'All' OR b.territory = CAST(:v_territory AS VARCHAR))
    AND (
          Coalesce(CAST(:v_seller AS VARCHAR), 'All') = 'All'
          OR b.seller = CAST(:v_seller AS VARCHAR)
          OR Coalesce(b.seller_2, '') = CAST(:v_seller AS VARCHAR)
        )
) k;
