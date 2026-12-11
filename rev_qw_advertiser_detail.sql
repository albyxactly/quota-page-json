-- VIEW NAME: rev_qw_advertiser_detail  (alias ok: q_yqw_adv_detail)
-- Advertiser row-click slideout — ONE row
-- Vars:
--   :v_advertiser_id   preferred (grid advertiser_id / account)
--   :v_account         legacy alias (same value)
--   :v_pg_threshold_pp default 10
-- Custom HTML tokens: formatted_*, calc_trace, calc_trace_q4, override_status, q4_source, …
-- Style: Coalesce / NullIf / no LEAST

WITH x AS (
  SELECT
    a.advertiser_id,
    a.seller_current AS seller_id,
    a.seller_2_split AS seller_2,
    a.manager,
    a.territory,
    a.hub_region,
    a.sales_team,
    'Visibility' AS q4_source,
    Coalesce(CAST(:v_pg_threshold_pp AS DOUBLE), 10) AS threshold_pp,

    Coalesce(a.gross_rev_2026_q1, 0) AS gross_2026_q1,
    Coalesce(a.gross_rev_2026_q2, 0) AS gross_2026_q2,
    Coalesce(a.gross_rev_2026_q3, 0) AS gross_2026_q3,
    Coalesce(a.gross_rev_2026_q4_qtd, 0) AS gross_2026_q4_qtd,
    Coalesce(a.gross_rev_2026_q4_visibility, 0) AS gross_2026_q4_visibility,

    /* SQLY basis — Q4 = Visibility (default) */
    Coalesce(a.gross_rev_2026_q1, 0)
      + Coalesce(a.gross_rev_2026_q2, 0)
      + Coalesce(a.gross_rev_2026_q3, 0)
      + Coalesce(a.gross_rev_2026_q4_visibility, 0) AS gross_basis_2027,

    /* What-if basis — Q4 = QTD */
    Coalesce(a.gross_rev_2026_q1, 0)
      + Coalesce(a.gross_rev_2026_q2, 0)
      + Coalesce(a.gross_rev_2026_q3, 0)
      + Coalesce(a.gross_rev_2026_q4_qtd, 0) AS gross_basis_if_qtd,

    /* Avg margin = mean of valid Net÷Gross for 7 quarters ∈ [0,1] */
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

    /* 2025 floor = min valid 2025 quarter margin */
    CASE
      WHEN Coalesce(
        CASE WHEN a.gross_rev_2025_q1 IS NOT NULL AND a.gross_rev_2025_q1 <> 0 AND a.net_rev_2025_q1 IS NOT NULL
              AND (a.net_rev_2025_q1 / a.gross_rev_2025_q1) BETWEEN 0 AND 1
             THEN a.net_rev_2025_q1 / a.gross_rev_2025_q1 END, 1)
         <= Coalesce(
        CASE WHEN a.gross_rev_2025_q2 IS NOT NULL AND a.gross_rev_2025_q2 <> 0 AND a.net_rev_2025_q2 IS NOT NULL
              AND (a.net_rev_2025_q2 / a.gross_rev_2025_q2) BETWEEN 0 AND 1
             THEN a.net_rev_2025_q2 / a.gross_rev_2025_q2 END, 1)
       AND Coalesce(
        CASE WHEN a.gross_rev_2025_q1 IS NOT NULL AND a.gross_rev_2025_q1 <> 0 AND a.net_rev_2025_q1 IS NOT NULL
              AND (a.net_rev_2025_q1 / a.gross_rev_2025_q1) BETWEEN 0 AND 1
             THEN a.net_rev_2025_q1 / a.gross_rev_2025_q1 END, 1)
         <= Coalesce(
        CASE WHEN a.gross_rev_2025_q3 IS NOT NULL AND a.gross_rev_2025_q3 <> 0 AND a.net_rev_2025_q3 IS NOT NULL
              AND (a.net_rev_2025_q3 / a.gross_rev_2025_q3) BETWEEN 0 AND 1
             THEN a.net_rev_2025_q3 / a.gross_rev_2025_q3 END, 1)
       AND Coalesce(
        CASE WHEN a.gross_rev_2025_q1 IS NOT NULL AND a.gross_rev_2025_q1 <> 0 AND a.net_rev_2025_q1 IS NOT NULL
              AND (a.net_rev_2025_q1 / a.gross_rev_2025_q1) BETWEEN 0 AND 1
             THEN a.net_rev_2025_q1 / a.gross_rev_2025_q1 END, 1)
         <= Coalesce(
        CASE WHEN a.gross_rev_2025_q4 IS NOT NULL AND a.gross_rev_2025_q4 <> 0 AND a.net_rev_2025_q4 IS NOT NULL
              AND (a.net_rev_2025_q4 / a.gross_rev_2025_q4) BETWEEN 0 AND 1
             THEN a.net_rev_2025_q4 / a.gross_rev_2025_q4 END, 1)
      THEN Coalesce(
        CASE WHEN a.gross_rev_2025_q1 IS NOT NULL AND a.gross_rev_2025_q1 <> 0 AND a.net_rev_2025_q1 IS NOT NULL
              AND (a.net_rev_2025_q1 / a.gross_rev_2025_q1) BETWEEN 0 AND 1
             THEN a.net_rev_2025_q1 / a.gross_rev_2025_q1 END, 1)
      WHEN Coalesce(
        CASE WHEN a.gross_rev_2025_q2 IS NOT NULL AND a.gross_rev_2025_q2 <> 0 AND a.net_rev_2025_q2 IS NOT NULL
              AND (a.net_rev_2025_q2 / a.gross_rev_2025_q2) BETWEEN 0 AND 1
             THEN a.net_rev_2025_q2 / a.gross_rev_2025_q2 END, 1)
         <= Coalesce(
        CASE WHEN a.gross_rev_2025_q3 IS NOT NULL AND a.gross_rev_2025_q3 <> 0 AND a.net_rev_2025_q3 IS NOT NULL
              AND (a.net_rev_2025_q3 / a.gross_rev_2025_q3) BETWEEN 0 AND 1
             THEN a.net_rev_2025_q3 / a.gross_rev_2025_q3 END, 1)
       AND Coalesce(
        CASE WHEN a.gross_rev_2025_q2 IS NOT NULL AND a.gross_rev_2025_q2 <> 0 AND a.net_rev_2025_q2 IS NOT NULL
              AND (a.net_rev_2025_q2 / a.gross_rev_2025_q2) BETWEEN 0 AND 1
             THEN a.net_rev_2025_q2 / a.gross_rev_2025_q2 END, 1)
         <= Coalesce(
        CASE WHEN a.gross_rev_2025_q4 IS NOT NULL AND a.gross_rev_2025_q4 <> 0 AND a.net_rev_2025_q4 IS NOT NULL
              AND (a.net_rev_2025_q4 / a.gross_rev_2025_q4) BETWEEN 0 AND 1
             THEN a.net_rev_2025_q4 / a.gross_rev_2025_q4 END, 1)
      THEN Coalesce(
        CASE WHEN a.gross_rev_2025_q2 IS NOT NULL AND a.gross_rev_2025_q2 <> 0 AND a.net_rev_2025_q2 IS NOT NULL
              AND (a.net_rev_2025_q2 / a.gross_rev_2025_q2) BETWEEN 0 AND 1
             THEN a.net_rev_2025_q2 / a.gross_rev_2025_q2 END, 1)
      WHEN Coalesce(
        CASE WHEN a.gross_rev_2025_q3 IS NOT NULL AND a.gross_rev_2025_q3 <> 0 AND a.net_rev_2025_q3 IS NOT NULL
              AND (a.net_rev_2025_q3 / a.gross_rev_2025_q3) BETWEEN 0 AND 1
             THEN a.net_rev_2025_q3 / a.gross_rev_2025_q3 END, 1)
         <= Coalesce(
        CASE WHEN a.gross_rev_2025_q4 IS NOT NULL AND a.gross_rev_2025_q4 <> 0 AND a.net_rev_2025_q4 IS NOT NULL
              AND (a.net_rev_2025_q4 / a.gross_rev_2025_q4) BETWEEN 0 AND 1
             THEN a.net_rev_2025_q4 / a.gross_rev_2025_q4 END, 1)
      THEN Coalesce(
        CASE WHEN a.gross_rev_2025_q3 IS NOT NULL AND a.gross_rev_2025_q3 <> 0 AND a.net_rev_2025_q3 IS NOT NULL
              AND (a.net_rev_2025_q3 / a.gross_rev_2025_q3) BETWEEN 0 AND 1
             THEN a.net_rev_2025_q3 / a.gross_rev_2025_q3 END, 1)
      ELSE Coalesce(
        CASE WHEN a.gross_rev_2025_q4 IS NOT NULL AND a.gross_rev_2025_q4 <> 0 AND a.net_rev_2025_q4 IS NOT NULL
              AND (a.net_rev_2025_q4 / a.gross_rev_2025_q4) BETWEEN 0 AND 1
             THEN a.net_rev_2025_q4 / a.gross_rev_2025_q4 END, 1)
    END AS margin_floor,

    /* PG mix 2025 avg */
    (
      (
        CASE WHEN a.gross_rev_2025_q1 IS NULL OR a.gross_rev_2025_q1 = 0 THEN 0
             ELSE Coalesce(a.pg_gross_2025_q1, 0) / a.gross_rev_2025_q1 END
      + CASE WHEN a.gross_rev_2025_q2 IS NULL OR a.gross_rev_2025_q2 = 0 THEN 0
             ELSE Coalesce(a.pg_gross_2025_q2, 0) / a.gross_rev_2025_q2 END
      + CASE WHEN a.gross_rev_2025_q3 IS NULL OR a.gross_rev_2025_q3 = 0 THEN 0
             ELSE Coalesce(a.pg_gross_2025_q3, 0) / a.gross_rev_2025_q3 END
      + CASE WHEN a.gross_rev_2025_q4 IS NULL OR a.gross_rev_2025_q4 = 0 THEN 0
             ELSE Coalesce(a.pg_gross_2025_q4, 0) / a.gross_rev_2025_q4 END
      )
      / NullIf(
          CASE WHEN a.gross_rev_2025_q1 IS NULL THEN 0 ELSE 1 END
        + CASE WHEN a.gross_rev_2025_q2 IS NULL THEN 0 ELSE 1 END
        + CASE WHEN a.gross_rev_2025_q3 IS NULL THEN 0 ELSE 1 END
        + CASE WHEN a.gross_rev_2025_q4 IS NULL THEN 0 ELSE 1 END
      , 0)
    ) AS pg_mix_2025,

    /* PG mix 2026 Q1–Q3 avg */
    (
      (
        CASE WHEN a.gross_rev_2026_q1 IS NULL OR a.gross_rev_2026_q1 = 0 THEN 0
             ELSE Coalesce(a.pg_gross_2026_q1, 0) / a.gross_rev_2026_q1 END
      + CASE WHEN a.gross_rev_2026_q2 IS NULL OR a.gross_rev_2026_q2 = 0 THEN 0
             ELSE Coalesce(a.pg_gross_2026_q2, 0) / a.gross_rev_2026_q2 END
      + CASE WHEN a.gross_rev_2026_q3 IS NULL OR a.gross_rev_2026_q3 = 0 THEN 0
             ELSE Coalesce(a.pg_gross_2026_q3, 0) / a.gross_rev_2026_q3 END
      )
      / NullIf(
          CASE WHEN a.gross_rev_2026_q1 IS NULL THEN 0 ELSE 1 END
        + CASE WHEN a.gross_rev_2026_q2 IS NULL THEN 0 ELSE 1 END
        + CASE WHEN a.gross_rev_2026_q3 IS NULL THEN 0 ELSE 1 END
      , 0)
    ) AS pg_mix_2026

  FROM $framework.rev_quota_workspace_advertisers a
  WHERE a.advertiser_id = Coalesce(
    CAST(:v_advertiser_id AS VARCHAR),
    CAST(:v_account AS VARCHAR)
  )
),
y AS (
  SELECT
    x.*,
    (x.pg_mix_2025 - x.pg_mix_2026) * 100 AS pg_drop_pp,
    CASE
      WHEN (x.pg_mix_2025 - x.pg_mix_2026) * 100 > x.threshold_pp THEN 1
      ELSE 0
    END AS rule_fires,
    CASE
      WHEN (x.pg_mix_2025 - x.pg_mix_2026) * 100 > x.threshold_pp
        THEN CASE WHEN x.avg_margin < x.margin_floor THEN x.avg_margin ELSE x.margin_floor END
      ELSE x.avg_margin
    END AS applied_margin
  FROM x
)
SELECT
  y.advertiser_id,
  y.advertiser_id AS account,
  y.seller_id,
  y.seller_2,
  y.manager,
  y.territory,
  y.hub_region,
  y.sales_team,
  y.q4_source,
  y.threshold_pp,
  CASE WHEN y.rule_fires = 1 THEN 'FLOOR (override)' ELSE 'STD (avg margin)' END AS override_status,
  y.rule_fires,

  /* Q4 QTD vs Visibility */
  y.gross_2026_q4_qtd,
  y.gross_2026_q4_visibility,
  (y.gross_2026_q4_visibility - y.gross_2026_q4_qtd) AS q4_delta_vis_minus_qtd,
  CASE
    WHEN y.gross_2026_q4_visibility > y.gross_2026_q4_qtd THEN 'Y'
    ELSE 'N'
  END AS visibility_gt_qtd,

  /* SQLY components */
  y.gross_2026_q1,
  y.gross_2026_q2,
  y.gross_2026_q3,
  y.gross_basis_2027,
  y.gross_basis_if_qtd,
  (y.gross_basis_2027 - y.gross_basis_if_qtd) AS basis_delta_vis_vs_qtd,

  /* Margins / PG */
  y.avg_margin,
  y.margin_floor,
  y.applied_margin,
  y.pg_mix_2025,
  y.pg_mix_2026,
  y.pg_drop_pp,

  /* Nets = basis × margin */
  y.gross_basis_2027 * y.avg_margin AS std_net_quota,
  y.gross_basis_2027 * y.applied_margin AS applied_net_quota,
  (y.gross_basis_2027 * y.applied_margin) - (y.gross_basis_2027 * y.avg_margin) AS rule_delta,
  y.gross_basis_if_qtd * y.applied_margin AS net_if_qtd_basis,

  /* Formatted — bind Custom / multi-var */
  Concat('$', Cast(Cast(y.gross_2026_q4_qtd / 1000000.0 AS DECIMAL(18, 2)) AS VARCHAR), 'M') AS formatted_q4_qtd,
  Concat('$', Cast(Cast(y.gross_2026_q4_visibility / 1000000.0 AS DECIMAL(18, 2)) AS VARCHAR), 'M') AS formatted_q4_visibility,
  Concat(
    CASE WHEN (y.gross_2026_q4_visibility - y.gross_2026_q4_qtd) < 0 THEN '-' ELSE '+' END,
    '$',
    Cast(Cast(
      CASE WHEN (y.gross_2026_q4_visibility - y.gross_2026_q4_qtd) < 0
           THEN -(y.gross_2026_q4_visibility - y.gross_2026_q4_qtd)
           ELSE (y.gross_2026_q4_visibility - y.gross_2026_q4_qtd)
      END / 1000000.0 AS DECIMAL(18, 2)
    ) AS VARCHAR),
    'M'
  ) AS formatted_q4_delta,

  Concat('$', Cast(Cast(y.gross_basis_2027 / 1000000.0 AS DECIMAL(18, 2)) AS VARCHAR), 'M') AS formatted_gross_basis,
  Concat(Cast(Cast(y.avg_margin * 100 AS DECIMAL(18, 4)) AS VARCHAR), '%') AS formatted_avg_margin,
  Concat(Cast(Cast(y.margin_floor * 100 AS DECIMAL(18, 4)) AS VARCHAR), '%') AS formatted_margin_floor,
  Concat(Cast(Cast(y.applied_margin * 100 AS DECIMAL(18, 4)) AS VARCHAR), '%') AS formatted_applied_margin,
  Concat(Cast(Cast(y.pg_mix_2025 * 100 AS DECIMAL(18, 2)) AS VARCHAR), '%') AS formatted_pg_mix_2025,
  Concat(Cast(Cast(y.pg_mix_2026 * 100 AS DECIMAL(18, 2)) AS VARCHAR), '%') AS formatted_pg_mix_2026,
  Concat(Cast(Cast(y.pg_drop_pp AS DECIMAL(18, 2)) AS VARCHAR), 'pp') AS formatted_pg_drop,
  Concat('$', Cast(Cast(y.gross_basis_2027 * y.avg_margin AS DECIMAL(18, 0)) AS VARCHAR)) AS formatted_std_net_quota,
  Concat('$', Cast(Cast(y.gross_basis_2027 * y.applied_margin AS DECIMAL(18, 0)) AS VARCHAR)) AS formatted_applied_net_quota,
  Concat(
    CASE WHEN ((y.gross_basis_2027 * y.applied_margin) - (y.gross_basis_2027 * y.avg_margin)) < 0 THEN '-' ELSE '+' END,
    '$',
    Cast(Cast(
      CASE WHEN ((y.gross_basis_2027 * y.applied_margin) - (y.gross_basis_2027 * y.avg_margin)) < 0
           THEN -((y.gross_basis_2027 * y.applied_margin) - (y.gross_basis_2027 * y.avg_margin))
           ELSE ((y.gross_basis_2027 * y.applied_margin) - (y.gross_basis_2027 * y.avg_margin))
      END AS DECIMAL(18, 0)
    ) AS VARCHAR)
  ) AS formatted_rule_delta,
  Concat(Cast(Cast(y.threshold_pp AS DECIMAL(18, 0)) AS VARCHAR), 'pp') AS formatted_threshold,

  /* Calc traces for slideout copy */
  Concat(
    'SQLY Gross Basis $',
    Cast(Cast(y.gross_basis_2027 / 1000000.0 AS DECIMAL(18, 2)) AS VARCHAR),
    'M × Applied Margin ',
    Cast(Cast(y.applied_margin * 100 AS DECIMAL(18, 4)) AS VARCHAR),
    '% = 2027 Net $',
    Cast(Cast(y.gross_basis_2027 * y.applied_margin AS DECIMAL(18, 0)) AS VARCHAR),
    '  |  Std (no floor): $',
    Cast(Cast(y.gross_basis_2027 * y.avg_margin AS DECIMAL(18, 0)) AS VARCHAR),
    ' (basis × avg ',
    Cast(Cast(y.avg_margin * 100 AS DECIMAL(18, 4)) AS VARCHAR),
    '%)'
  ) AS calc_trace,

  Concat(
    'Q4 QTD $',
    Cast(Cast(y.gross_2026_q4_qtd / 1000000.0 AS DECIMAL(18, 2)) AS VARCHAR),
    'M vs Visibility $',
    Cast(Cast(y.gross_2026_q4_visibility / 1000000.0 AS DECIMAL(18, 2)) AS VARCHAR),
    'M (default). Basis uses Visibility. If Q4=QTD, basis=$',
    Cast(Cast(y.gross_basis_if_qtd / 1000000.0 AS DECIMAL(18, 2)) AS VARCHAR),
    'M → applied net $',
    Cast(Cast(y.gross_basis_if_qtd * y.applied_margin AS DECIMAL(18, 0)) AS VARCHAR)
  ) AS calc_trace_q4

FROM y;
