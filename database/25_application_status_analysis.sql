-- 25. Application Status Analysis

SELECT
    COUNT(*) AS total_applications,

    COUNT(CASE WHEN LOWER(application_status) = 'applied' THEN 1 END) AS applied,
    COUNT(CASE WHEN LOWER(application_status) = 'shortlisted' THEN 1 END) AS shortlisted,
    COUNT(CASE WHEN LOWER(application_status) = 'selected' THEN 1 END) AS selected,
    COUNT(CASE WHEN LOWER(application_status) = 'rejected' THEN 1 END) AS rejected,
    COUNT(CASE WHEN LOWER(application_status) = 'withdrawn' THEN 1 END) AS withdrawn,

    ROUND(
        100.0 * COUNT(CASE WHEN LOWER(application_status) = 'selected' THEN 1 END)
        / NULLIF(COUNT(*), 0),
        2
    ) AS selection_percentage

FROM applications;
