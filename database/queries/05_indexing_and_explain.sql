-- =============================================================================
-- INDEXING VERIFICATION AND EXPLAIN ANALYZE
-- Purpose: Inspect query execution plans and verify indexes on foreign keys & filters.
-- =============================================================================

-- List all custom indexes created in the public schema
SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;

-- EXPLAIN ANALYZE 1: Filtered student lookup by department and CGPA
EXPLAIN ANALYZE
SELECT student_id, usn, first_name, last_name, cgpa
FROM students
WHERE department_id = 1
  AND cgpa >= 8.50
ORDER BY cgpa DESC;

-- EXPLAIN ANALYZE 2: Join across applications, job_openings, and offers filtered by status
EXPLAIN ANALYZE
SELECT
    c.company_name,
    j.job_title,
    COUNT(a.application_id) AS selected_count
FROM applications a
INNER JOIN job_openings j ON a.job_id = j.job_id
INNER JOIN companies c ON j.company_id = c.company_id
WHERE a.application_status = 'Selected'
GROUP BY c.company_name, j.job_title;

-- EXPLAIN ANALYZE 3: Offer aggregation filtered by accepted offer status
EXPLAIN ANALYZE
SELECT
    COUNT(*) AS accepted_count,
    ROUND(AVG(offered_package_lpa), 2) AS avg_lpa
FROM offers
WHERE offer_status = 'Accepted';
