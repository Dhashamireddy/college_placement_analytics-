-- 22. Interview Round Analysis

SELECT
    ir.round_name,
    ir.round_type,

    COUNT(ir.round_id) AS total_interviews,
    COUNT(DISTINCT ir.application_id) AS total_applications,

    COUNT(CASE WHEN LOWER(ir.round_status) = 'cleared' THEN 1 END) AS rounds_cleared,
    COUNT(CASE WHEN LOWER(ir.round_status) = 'rejected' THEN 1 END) AS rounds_rejected,
    COUNT(CASE WHEN LOWER(ir.round_status) = 'pending' THEN 1 END) AS rounds_pending,

    ROUND(
        100.0 * COUNT(CASE WHEN LOWER(ir.round_status) = 'cleared' THEN 1 END)
        / NULLIF(COUNT(CASE WHEN ir.round_status IN ('Cleared', 'Rejected') THEN 1 END), 0),
        2
    ) AS pass_rate_excluding_pending_pct

FROM interview_rounds ir
GROUP BY ir.round_name, ir.round_type
ORDER BY pass_rate_excluding_pending_pct DESC NULLS LAST, total_interviews DESC;
