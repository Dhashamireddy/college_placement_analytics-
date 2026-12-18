-- 23. Offer and Salary Analysis

SELECT
    c.company_name,

    COUNT(o.offer_id) AS total_offers,
    COUNT(CASE WHEN o.offer_status = 'Accepted' THEN 1 END) AS accepted_offers,

    ROUND(AVG(o.offered_package_lpa), 2) AS average_salary_lpa,
    MAX(o.offered_package_lpa) AS highest_salary_lpa,
    MIN(o.offered_package_lpa) AS lowest_salary_lpa

FROM offers o
JOIN applications a ON o.application_id = a.application_id
JOIN job_openings j ON a.job_id = j.job_id
JOIN companies c ON j.company_id = c.company_id

GROUP BY c.company_id, c.company_name
ORDER BY average_salary_lpa DESC;
