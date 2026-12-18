-- =============================================================================
-- ADVANCED SQL QUERIES
-- Covers: CTEs, Window Functions (OVER, PARTITION BY), RANK, DENSE_RANK, ROW_NUMBER, Percentiles
-- =============================================================================

-- Q17 [CTE + RANK & DENSE_RANK]: Rank students by CGPA within each department
WITH student_dept_ranks AS (
    SELECT
        s.student_id,
        s.usn,
        s.first_name || ' ' || s.last_name AS student_name,
        d.department_code,
        s.graduation_year,
        s.cgpa,
        RANK() OVER (PARTITION BY d.department_id ORDER BY s.cgpa DESC) AS cgpa_rank,
        DENSE_RANK() OVER (PARTITION BY d.department_id ORDER BY s.cgpa DESC) AS cgpa_dense_rank
    FROM students s
    INNER JOIN departments d ON s.department_id = d.department_id
)
SELECT *
FROM student_dept_ranks
WHERE cgpa_rank <= 3
ORDER BY department_code, cgpa_rank, usn;

-- Q18 [CTE + Window Function AVG() OVER]: Compare each accepted offer against its company average and overall average
WITH accepted_offer_details AS (
    SELECT
        o.offer_id,
        s.usn,
        s.first_name || ' ' || s.last_name AS student_name,
        c.company_name,
        j.job_title,
        o.offered_package_lpa
    FROM offers o
    INNER JOIN applications a ON o.application_id = a.application_id
    INNER JOIN students s ON a.student_id = s.student_id
    INNER JOIN job_openings j ON a.job_id = j.job_id
    INNER JOIN companies c ON j.company_id = c.company_id
    WHERE o.offer_status = 'Accepted'
)
SELECT
    usn,
    student_name,
    company_name,
    job_title,
    offered_package_lpa,
    ROUND(AVG(offered_package_lpa) OVER (PARTITION BY company_name), 2) AS company_avg_lpa,
    ROUND(AVG(offered_package_lpa) OVER (), 2) AS campus_avg_lpa,
    ROUND(offered_package_lpa - AVG(offered_package_lpa) OVER (), 2) AS diff_from_campus_avg
FROM accepted_offer_details
ORDER BY offered_package_lpa DESC;

-- Q19 [DENSE_RANK]: Rank recruiting companies by highest accepted package and total hires
WITH company_stats AS (
    SELECT
        c.company_id,
        c.company_name,
        COUNT(o.offer_id) AS total_hires,
        ROUND(AVG(o.offered_package_lpa), 2) AS avg_package_lpa,
        MAX(o.offered_package_lpa) AS max_package_lpa
    FROM companies c
    INNER JOIN job_openings j ON c.company_id = j.company_id
    INNER JOIN applications a ON j.job_id = a.job_id
    INNER JOIN offers o ON a.application_id = o.application_id
    WHERE o.offer_status = 'Accepted'
    GROUP BY c.company_id, c.company_name
)
SELECT
    DENSE_RANK() OVER (ORDER BY max_package_lpa DESC, avg_package_lpa DESC) AS pay_rank,
    DENSE_RANK() OVER (ORDER BY total_hires DESC, avg_package_lpa DESC) AS hiring_volume_rank,
    company_name,
    total_hires,
    avg_package_lpa,
    max_package_lpa
FROM company_stats
ORDER BY pay_rank, company_name;

-- Q20 [ROW_NUMBER]: Latest interview round status per application
WITH ranked_rounds AS (
    SELECT
        ir.application_id,
        ir.round_number,
        ir.round_name,
        ir.round_type,
        ir.round_status,
        ir.interview_date,
        ROW_NUMBER() OVER (PARTITION BY ir.application_id ORDER BY ir.round_number DESC) AS rn
    FROM interview_rounds ir
)
SELECT
    a.application_id,
    s.usn,
    c.company_name,
    j.job_title,
    rr.round_number AS latest_round,
    rr.round_name,
    rr.round_type,
    rr.round_status,
    a.application_status
FROM ranked_rounds rr
INNER JOIN applications a ON rr.application_id = a.application_id
INNER JOIN students s ON a.student_id = s.student_id
INNER JOIN job_openings j ON a.job_id = j.job_id
INNER JOIN companies c ON j.company_id = c.company_id
WHERE rr.rn = 1
ORDER BY rr.interview_date DESC NULLS LAST;

-- Q21 [CTE + Running Total Window Function]: Cumulative accepted offers by graduation year and offer date
WITH monthly_acceptances AS (
    SELECT
        s.graduation_year,
        DATE_TRUNC('month', o.offer_date)::DATE AS offer_month,
        COUNT(DISTINCT s.student_id) AS students_placed_in_month
    FROM offers o
    INNER JOIN applications a ON o.application_id = a.application_id
    INNER JOIN students s ON a.student_id = s.student_id
    WHERE o.offer_status = 'Accepted'
    GROUP BY s.graduation_year, DATE_TRUNC('month', o.offer_date)
)
SELECT
    graduation_year,
    offer_month,
    students_placed_in_month,
    SUM(students_placed_in_month) OVER (
        PARTITION BY graduation_year
        ORDER BY offer_month
    ) AS cumulative_placed_students
FROM monthly_acceptances
ORDER BY graduation_year, offer_month;

-- Q22 [Multi-CTE Skill Match Score]: Match unplaced students to open jobs based on eligibility & required skills
WITH unplaced_students AS (
    SELECT s.*
    FROM students s
    WHERE NOT EXISTS (
        SELECT 1
        FROM applications a
        INNER JOIN offers o ON a.application_id = o.application_id
        WHERE a.student_id = s.student_id
          AND o.offer_status = 'Accepted'
    )
),
eligible_matches AS (
    SELECT
        us.usn,
        us.first_name || ' ' || us.last_name AS student_name,
        d.department_code,
        us.cgpa,
        j.job_id,
        c.company_name,
        j.job_title,
        j.package_lpa,
        COUNT(jrs.skill_id) AS required_skill_count,
        COUNT(ss.skill_id) AS matched_skill_count
    FROM unplaced_students us
    INNER JOIN departments d ON us.department_id = d.department_id
    INNER JOIN job_eligible_departments jed ON jed.department_id = d.department_id
    INNER JOIN job_openings j ON j.job_id = jed.job_id
    INNER JOIN companies c ON j.company_id = c.company_id
    LEFT JOIN job_required_skills jrs ON jrs.job_id = j.job_id
    LEFT JOIN student_skills ss ON ss.student_id = us.student_id AND ss.skill_id = jrs.skill_id
    WHERE j.job_status = 'Open'
      AND us.cgpa >= j.minimum_cgpa
      AND us.backlogs <= j.maximum_backlogs
      AND NOT EXISTS (
          SELECT 1 FROM applications a
          WHERE a.student_id = us.student_id AND a.job_id = j.job_id
      )
    GROUP BY us.usn, us.first_name, us.last_name, d.department_code, us.cgpa,
             j.job_id, c.company_name, j.job_title, j.package_lpa
)
SELECT
    usn,
    student_name,
    department_code,
    company_name,
    job_title,
    package_lpa,
    matched_skill_count,
    required_skill_count,
    ROUND(
        100.0 * matched_skill_count / NULLIF(required_skill_count, 0),
        1
    ) AS skill_match_pct
FROM eligible_matches
WHERE matched_skill_count > 0
ORDER BY skill_match_pct DESC, package_lpa DESC
LIMIT 15;

-- Q23 [Ordered-Set Aggregate / Median & Percentiles]: Salary distribution summary across accepted offers
SELECT
    COUNT(*) AS accepted_offer_count,
    MIN(offered_package_lpa) AS min_lpa,
    PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY offered_package_lpa) AS p25_lpa,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY offered_package_lpa) AS median_lpa,
    ROUND(AVG(offered_package_lpa), 2) AS mean_lpa,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY offered_package_lpa) AS p75_lpa,
    MAX(offered_package_lpa) AS max_lpa
FROM offers
WHERE offer_status = 'Accepted';
