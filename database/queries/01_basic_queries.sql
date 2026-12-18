-- =============================================================================
-- BASIC SQL QUERIES (SELECT, WHERE, ORDER BY, DISTINCT, LIMIT, INSERT, UPDATE, DELETE)
-- Purpose: Demonstrate foundational SQL operations on the College Placement database.
-- =============================================================================

-- Q1 [SELECT + WHERE + ORDER BY]: Find all 2027-batch students with CGPA >= 8.5 and 0 backlogs
SELECT
    usn,
    first_name || ' ' || last_name AS full_name,
    email,
    cgpa,
    backlogs
FROM students
WHERE graduation_year = 2027
  AND cgpa >= 8.50
  AND backlogs = 0
ORDER BY cgpa DESC, first_name ASC;

-- Q2 [DISTINCT]: List distinct company industries and locations participating in placements
SELECT DISTINCT
    industry,
    location
FROM companies
ORDER BY industry, location;

-- Q3 [WHERE + ORDER BY + LIMIT]: Top 5 highest-paying open job opportunities
SELECT
    job_id,
    job_title,
    employment_type,
    package_lpa,
    minimum_cgpa,
    application_deadline
FROM job_openings
WHERE job_status = 'Open'
ORDER BY package_lpa DESC
LIMIT 5;

-- Q4 [WHERE + IN / BETWEEN]: Applications submitted in November 2026 that are Shortlisted or Selected
SELECT
    application_id,
    student_id,
    job_id,
    application_date,
    application_status
FROM applications
WHERE application_date BETWEEN DATE '2026-11-01' AND DATE '2026-11-30'
  AND application_status IN ('Shortlisted', 'Selected')
ORDER BY application_date DESC;

-- Q5 [DISTINCT + ORDER BY]: Distinct interview round types conducted across all drives
SELECT DISTINCT
    round_type,
    round_status
FROM interview_rounds
ORDER BY round_type, round_status;

-- Q6 [INSERT] (Wrapped in a demo transaction so seed counts remain deterministic)
-- Demonstrates registering a new skill and assigning it, then rolling back the demo.
BEGIN;
INSERT INTO skills (skill_name, skill_category)
VALUES ('GraphQL', 'Backend Development')
RETURNING skill_id, skill_name, skill_category;
ROLLBACK;

-- Q7 [UPDATE] (Wrapped in a demo transaction)
-- Demonstrates updating a job opening status and minimum CGPA before closing a drive.
BEGIN;
UPDATE job_openings
SET job_status = 'On Hold',
    minimum_cgpa = 7.25
WHERE job_title = 'Data Analyst'
RETURNING job_id, job_title, job_status, minimum_cgpa;
ROLLBACK;

-- Q8 [DELETE] (Wrapped in a demo transaction)
-- Demonstrates safely deleting withdrawn applications older than a cutoff date.
BEGIN;
DELETE FROM applications
WHERE application_status = 'Withdrawn'
  AND application_date < DATE '2025-01-01'
RETURNING application_id, student_id, job_id, application_status;
ROLLBACK;
