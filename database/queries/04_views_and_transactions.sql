-- =============================================================================
-- REUSABLE VIEWS AND ATOMIC TRANSACTIONS
-- =============================================================================

-- View 1: Student Placement Summary (distinguishes applications, all offers, accepted offers)
CREATE OR REPLACE VIEW vw_student_placement_summary AS
SELECT
    s.student_id,
    s.usn,
    s.first_name || ' ' || s.last_name AS student_name,
    s.email,
    d.department_id,
    d.department_code,
    d.department_name,
    s.graduation_year,
    s.cgpa,
    s.backlogs,
    COUNT(DISTINCT a.application_id) AS total_applications,
    COUNT(DISTINCT o.offer_id) AS total_offers,
    COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN o.offer_id END) AS accepted_offers,
    MAX(CASE WHEN o.offer_status = 'Accepted' THEN o.offered_package_lpa END) AS accepted_package_lpa,
    CASE
        WHEN COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN o.offer_id END) > 0
        THEN 'Placed'
        ELSE 'Unplaced'
    END AS placement_status
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
LEFT JOIN applications a ON s.student_id = a.student_id
LEFT JOIN offers o ON a.application_id = o.application_id
GROUP BY
    s.student_id, s.usn, s.first_name, s.last_name, s.email,
    d.department_id, d.department_code, d.department_name,
    s.graduation_year, s.cgpa, s.backlogs;

-- View 2: Department Placement Metrics
CREATE OR REPLACE VIEW vw_department_placement_metrics AS
SELECT
    d.department_id,
    d.department_code,
    d.department_name,
    COUNT(DISTINCT s.student_id) AS total_students,
    COUNT(DISTINCT CASE WHEN a.application_id IS NOT NULL THEN s.student_id END) AS active_applicants,
    COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN s.student_id END) AS placed_students,
    COUNT(DISTINCT o.offer_id) AS total_offers_received,
    ROUND(
        100.0 * COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN s.student_id END)
        / NULLIF(COUNT(DISTINCT s.student_id), 0),
        2
    ) AS placement_percentage,
    ROUND(
        AVG(CASE WHEN o.offer_status = 'Accepted' THEN o.offered_package_lpa END),
        2
    ) AS avg_accepted_package_lpa
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
LEFT JOIN applications a ON s.student_id = a.student_id
LEFT JOIN offers o ON a.application_id = o.application_id
GROUP BY d.department_id, d.department_code, d.department_name;

-- View 3: Company Hiring Summary
CREATE OR REPLACE VIEW vw_company_hiring_summary AS
SELECT
    c.company_id,
    c.company_name,
    c.industry,
    c.location,
    COUNT(DISTINCT j.job_id) AS total_job_openings,
    COUNT(DISTINCT a.application_id) AS total_applications,
    COUNT(DISTINCT o.offer_id) AS total_offers,
    COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN o.offer_id END) AS accepted_offers,
    ROUND(AVG(CASE WHEN o.offer_status = 'Accepted' THEN o.offered_package_lpa END), 2) AS avg_accepted_lpa,
    MAX(o.offered_package_lpa) AS max_offered_lpa
FROM companies c
LEFT JOIN job_openings j ON c.company_id = j.company_id
LEFT JOIN applications a ON j.job_id = a.job_id
LEFT JOIN offers o ON a.application_id = o.application_id
GROUP BY c.company_id, c.company_name, c.industry, c.location;

-- View 4: Job Eligibility Overview
CREATE OR REPLACE VIEW vw_job_eligibility_overview AS
SELECT
    j.job_id,
    c.company_name,
    j.job_title,
    j.employment_type,
    j.minimum_cgpa,
    j.maximum_backlogs,
    j.package_lpa,
    j.job_status,
    STRING_AGG(DISTINCT d.department_code, ', ' ORDER BY d.department_code) AS eligible_departments,
    STRING_AGG(DISTINCT sk.skill_name, ', ' ORDER BY sk.skill_name) AS required_skills
FROM job_openings j
INNER JOIN companies c ON j.company_id = c.company_id
LEFT JOIN job_eligible_departments jed ON j.job_id = jed.job_id
LEFT JOIN departments d ON jed.department_id = d.department_id
LEFT JOIN job_required_skills jrs ON j.job_id = jrs.job_id
LEFT JOIN skills sk ON jrs.skill_id = sk.skill_id
GROUP BY
    j.job_id, c.company_name, j.job_title, j.employment_type,
    j.minimum_cgpa, j.maximum_backlogs, j.package_lpa, j.job_status;

-- Verify the views return clean data
SELECT * FROM vw_department_placement_metrics ORDER BY placement_percentage DESC;
SELECT * FROM vw_company_hiring_summary ORDER BY accepted_offers DESC;
SELECT * FROM vw_job_eligibility_overview ORDER BY job_id LIMIT 10;

-- =============================================================================
-- TRANSACTIONS DEMONSTRATION
-- =============================================================================

-- Transaction 1: Atomic offer acceptance workflow (with ROLLBACK to preserve seed data)
-- When a student accepts one pending offer, all other pending offers for that student
-- are marked 'Rejected' atomically so a student never holds two active Accepted offers.
BEGIN;
    UPDATE offers o
    SET offer_status = 'Accepted'
    FROM applications a
    JOIN students s ON s.student_id = a.student_id
    WHERE o.application_id = a.application_id
      AND s.usn = 'NST003'
      AND o.offer_status = 'Offered';

    UPDATE offers o
    SET offer_status = 'Rejected'
    FROM applications a
    JOIN students s ON s.student_id = a.student_id
    WHERE o.application_id = a.application_id
      AND s.usn = 'NST003'
      AND o.offer_status = 'Offered';
ROLLBACK;

-- Transaction 2: SAVEPOINT demonstration when scheduling an interview round
BEGIN;
    INSERT INTO interview_rounds (
        application_id, round_number, round_name, round_type, interview_date, round_status, feedback
    )
    SELECT a.application_id, 3, 'Final HR Discussion', 'HR', DATE '2026-11-22', 'Pending', 'Scheduled'
    FROM applications a
    JOIN students s ON a.student_id = s.student_id
    JOIN job_openings j ON a.job_id = j.job_id
    JOIN companies c ON j.company_id = c.company_id
    WHERE s.usn = 'NST002' AND c.company_name = 'Amazon' AND j.job_title = 'SDE Intern';

    SAVEPOINT after_round_insert;

    -- Simulated erroneous update rolled back to savepoint
    UPDATE applications SET current_round = 99 WHERE current_round = 2;
    ROLLBACK TO SAVEPOINT after_round_insert;
ROLLBACK;
