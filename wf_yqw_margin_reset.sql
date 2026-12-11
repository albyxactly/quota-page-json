-- Workflow: wf_yqw_margin_reset
-- Purpose: Reset PG-mix threshold to 10pp (Rule ON baseline) and recompute.
-- Wire Extend workflowButton control_reset_10 → StartXFlow(XFlowName='wf_yqw_margin_reset')
-- After success the page should broadcast e_yqw_rule_changed (CREATE_EVENT on the button).

-- Adjust table/column names to match Yahoo env config store if different.
-- Minimal pattern: upsert active threshold = 10, rule_on = 1

-- Example (pseudo / adapt to your config table):
-- UPDATE rev_qw_margin_rule_config
-- SET threshold_pp = 10,
--     rule_on = 1,
--     updated_at = CURRENT_TIMESTAMP
-- WHERE config_id = 1;

-- If config is a single-row view driven by session var only:
-- SET :v_pg_threshold_pp = 10;
-- SET :v_rule_on = 'ON';

-- Prefer calling the same recompute path as Apply:
-- CALL StartXFlow(XFlowName='wf_yqw_apply_margin_rule');

SELECT 10 AS threshold_pp, 'ON' AS rule_on;
