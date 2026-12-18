-- =============================================================================
-- INTERMEDIATE SQL QUERIES
-- Covers: INNER JOIN, LEFT JOIN, RIGHT JOIN, GROUP BY, HAVING, Aggregates, Subqueries, CASE
-- =============================================================================

-- Q9 [INNER JOIN]: Detailed placement offers with student, department, company, and job role
SELECT
    s.usn,
    s.first_name || ' ' || s.last_name AS student_name,
    d.department_code,
    c.company_name,
    j.job_title,
    o.offered_package_lpa,
    o.offer_status,
    o.offer_date
FROM offers o
INNER JOIN applications a ON o.application_id = a.application_id
INNER JOIN students s ON a.student_id = s.student_id
INNER JOIN departments d ON s.department_id = d.department_id
INNER JOIN job_openings j ON a.job_id = j.job_id
INNER JOIN companies c ON j.company_id = c.company_id
ORDER BY o.offered_package_lpa DESC, s.usn;

-- Q10 [LEFT JOIN]: Identify students who have never submitted any job application
SELECT
    s.usn,
    s.first_name || ' ' || s.last_name AS student_name,
    d.department_code,
    s.graduation_year,
    s.cgpa,
    s.backlogs
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
LEFT JOIN applications a ON s.student_id = a.student_id
WHERE a.application_id IS NULL
ORDER BY s.cgpa DESC;

-- Q11 [RIGHT JOIN]: Ensure every department is listed alongside total applicants and applications
SELECT
    d.department_code,
    d.department_name,
    COUNT(DISTINCT s.student_id) AS total_students,
    COUNT(a.application_id) AS total_applications
FROM applications a
INNER JOIN students s ON a.student_id = s.student_id
RIGHT JOIN departments d ON s.department_id = d.department_id
GROUP BY d.department_id, d.department_code, d.department_name
ORDER BY total_applications DESC;

-- Q12 [GROUP BY + HAVING + Aggregates]: Companies offering an average package >= 15 LPA with at least 2 offers
SELECT
    c.company_name,
    COUNT(o.offer_id) AS offer_count,
    ROUND(AVG(o.offered_package_lpa), 2) AS avg_package_lpa,
    MIN(o.offered_package_lpa) AS min_package_lpa,
    MAX(o.offered_package_lpa) AS max_package_lpa
FROM companies c
INNER JOIN job_openings j ON c.company_id = j.company_id
INNER JOIN applications a ON j.job_id = a.job_id
INNER JOIN offers o ON a.application_id = o.application_id
GROUP BY c.company_id, c.company_name
HAVING COUNT(o.offer_id) >= 2
   AND AVG(o.offered_package_lpa) >= 15.00
ORDER BY avg_package_lpa DESC;

-- Q13 [Correlated / Scalar Subquery]: Students whose CGPA is strictly above their own department's average CGPA
SELECT
    s.usn,
    s.first_name || ' ' || s.last_name AS student_name,
    d.department_code,
    s.cgpa,
    (
        SELECT ROUND(AVG(s2.cgpa), 2)
        FROM students s2
        WHERE s2.department_id = s.department_id
    ) AS dept_avg_cgpa
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
WHERE s.cgpa > (
    SELECT AVG(s2.cgpa)
    FROM students s2
    WHERE s2.department_id = s.department_id
)
ORDER BY d.department_code, s.cgpa DESC;

-- Q14 [Subquery with NOT EXISTS]: Open job roles that currently have zero applications
SELECT
    j.job_id,
    c.company_name,
    j.job_title,
    j.package_lpa,
    j.job_status
FROM job_openings j
INNER JOIN companies c ON j.company_id = c.company_id
WHERE NOT EXISTS (
    SELECT 1
    FROM applications a
    WHERE a.job_id = j.job_id
)
ORDER BY j.job_id;

-- Q15 [CASE Statement]: Classify accepted offers into compensation tiers
SELECT
    CASE
        WHEN o.offered_package_lpa >= 25.00 THEN 'Dream Tier (>= 25 LPA)'
        WHEN o.offered_package_lpa >= 15.00 THEN 'Super Tier (15 - 24.99 LPA)'
        WHEN o.offered_package_lpa >= 9.00  THEN 'Core Tier (9 - 14.99 LPA)'
        ELSE 'Standard Tier (< 9 LPA)'
    END AS salary_tier,
    COUNT(*) AS accepted_offers,
    ROUND(AVG(o.offered_package_lpa), 2) AS avg_lpa
FROM offers o
WHERE o.offer_status = 'Accepted'
GROUP BY salary_tier
ORDER BY avg_lpa DESC;

-- Q16 [GROUP BY + HAVING]: Students who attended 2 or more interview rounds across any application
SELECT
    s.usn,
    s.first_name || ' ' || s.last_name AS student_name,
    COUNT(ir.round_id) AS total_rounds_attended,
    COUNT(CASE WHEN ir.round_status = 'Cleared' THEN 1 END) AS rounds_cleared
FROM students s
INNER JOIN applications a ON s.student_id = a.student_id
INNER JOIN interview_rounds ir ON a.application_id = ir.application_id
GROUP BY s.student_id, s.usn, s.first_name, s.last_name
HAVING COUNT(ir.round_id) >= 2
ORDER BY total_rounds_attended DESC, rounds_cleared DESC;
