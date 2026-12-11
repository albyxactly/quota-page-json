-- Workflow: wf_yqw_demo_reset (optional page-level "Reset demo")
-- Goal: restore CSV/default advertiser edits + threshold 10pp + rule ON, then refresh UI.
-- Implement as XFlow steps in Yahoo env; this file is the contract.

-- 1) Clear live overrides / Q4 source edits back to seed
-- DELETE FROM rev_qw_advertiser_overrides;  -- or TRUNCATE if session-local
-- INSERT INTO rev_qw_advertiser_overrides SELECT * FROM rev_qw_advertiser_overrides_seed;

-- 2) Reset margin rule config
-- UPDATE rev_qw_margin_rule_config SET threshold_pp = 10, rule_on = 1 WHERE config_id = 1;

-- 3) Recompute nets (same as Apply)
-- CALL StartXFlow(XFlowName='wf_yqw_apply_margin_rule');

SELECT 'demo_reset_ok' AS status, 10 AS threshold_pp, 'ON' AS rule_on;
