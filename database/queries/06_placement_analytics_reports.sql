-- =============================================================================
-- 12 CORE PLACEMENT ANALYTICS REPORTS
--
-- Methodology & Integrity Rules:
-- 1. Placed Student Definition: A student with at least one offer having offer_status = 'Accepted'.
-- 2. Distinct Student Counting: Always uses COUNT(DISTINCT s.student_id) so students with
--    multiple offers are never counted more than once in placement percentages.
-- 3. Division-by-Zero & NULL Handling: Uses NULLIF(..., 0) and COALESCE(..., 0).
-- 4. Funnel Separation: Clearly distinguishes applications, total offers, accepted offers,
--    and distinct placed students.
-- =============================================================================

-- 1. Department-wise placement percentage
SELECT
    d.department_code,
    d.department_name,
    COUNT(DISTINCT s.student_id) AS total_students,
    COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN s.student_id END) AS placed_students,
    COUNT(DISTINCT a.application_id) AS total_applications,
    COUNT(DISTINCT o.offer_id) AS total_offers,
    ROUND(
        100.0 * COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN s.student_id END)
        / NULLIF(COUNT(DISTINCT s.student_id), 0),
        2
    ) AS placement_percentage
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
LEFT JOIN applications a ON s.student_id = a.student_id
LEFT JOIN offers o ON a.application_id = o.application_id
GROUP BY d.department_id, d.department_code, d.department_name
ORDER BY placement_percentage DESC NULLS LAST, placed_students DESC;

-- 2. Company-wise hiring statistics
SELECT
    c.company_name,
    c.industry,
    COUNT(DISTINCT j.job_id) AS job_openings_count,
    COUNT(DISTINCT a.application_id) AS total_applications,
    COUNT(DISTINCT a.student_id) AS unique_applicants,
    COUNT(DISTINCT o.offer_id) AS offers_extended,
    COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN o.offer_id END) AS accepted_hires,
    COUNT(DISTINCT CASE WHEN o.offer_status = 'Offered' THEN o.offer_id END) AS pending_offers,
    COUNT(DISTINCT CASE WHEN o.offer_status = 'Rejected' THEN o.offer_id END) AS rejected_offers,
    ROUND(
        100.0 * COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN o.offer_id END)
        / NULLIF(COUNT(DISTINCT o.offer_id), 0),
        2
    ) AS offer_acceptance_rate_pct
FROM companies c
LEFT JOIN job_openings j ON c.company_id = j.company_id
LEFT JOIN applications a ON j.job_id = a.job_id
LEFT JOIN offers o ON a.application_id = o.application_id
GROUP BY c.company_id, c.company_name, c.industry
ORDER BY accepted_hires DESC, offers_extended DESC, total_applications DESC;

-- 3. Average, minimum and maximum salary packages (Accepted offers vs All offers)
SELECT
    'Accepted Offers (Actual Placements)' AS scope,
    COUNT(*) AS offer_count,
    ROUND(AVG(offered_package_lpa), 2) AS avg_package_lpa,
    MIN(offered_package_lpa) AS min_package_lpa,
    MAX(offered_package_lpa) AS max_package_lpa
FROM offers
WHERE offer_status = 'Accepted'
UNION ALL
SELECT
    'All Offers Extended' AS scope,
    COUNT(*) AS offer_count,
    ROUND(AVG(offered_package_lpa), 2) AS avg_package_lpa,
    MIN(offered_package_lpa) AS min_package_lpa,
    MAX(offered_package_lpa) AS max_package_lpa
FROM offers;

-- 4. Highest-paying companies (ranked by max and average accepted package)
SELECT
    DENSE_RANK() OVER (ORDER BY MAX(o.offered_package_lpa) DESC, AVG(o.offered_package_lpa) DESC) AS pay_rank,
    c.company_name,
    c.industry,
    COUNT(o.offer_id) AS accepted_hires,
    MAX(o.offered_package_lpa) AS highest_package_lpa,
    ROUND(AVG(o.offered_package_lpa), 2) AS average_package_lpa,
    MIN(o.offered_package_lpa) AS lowest_package_lpa
FROM companies c
INNER JOIN job_openings j ON c.company_id = j.company_id
INNER JOIN applications a ON j.job_id = a.job_id
INNER JOIN offers o ON a.application_id = o.application_id
WHERE o.offer_status = 'Accepted'
GROUP BY c.company_id, c.company_name, c.industry
ORDER BY highest_package_lpa DESC, average_package_lpa DESC;

-- 5. Students who have not received any offers (includes both unapplied and rejected/in-progress students)
SELECT
    s.usn,
    s.first_name || ' ' || s.last_name AS student_name,
    d.department_code,
    s.graduation_year,
    s.cgpa,
    s.backlogs,
    COUNT(a.application_id) AS applications_submitted
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
LEFT JOIN applications a ON s.student_id = a.student_id
LEFT JOIN offers o ON a.application_id = o.application_id
GROUP BY s.student_id, s.usn, s.first_name, s.last_name, d.department_code, s.graduation_year, s.cgpa, s.backlogs
HAVING COUNT(o.offer_id) = 0
ORDER BY applications_submitted DESC, s.cgpa DESC;

-- 6. Students who received multiple offers
SELECT
    s.usn,
    s.first_name || ' ' || s.last_name AS student_name,
    d.department_code,
    s.graduation_year,
    s.cgpa,
    COUNT(o.offer_id) AS total_offers_received,
    COUNT(CASE WHEN o.offer_status = 'Accepted' THEN 1 END) AS accepted_offers,
    MAX(o.offered_package_lpa) AS highest_offered_lpa,
    STRING_AGG(
        c.company_name || ' (' || o.offered_package_lpa || ' LPA - ' || o.offer_status || ')',
        ', ' ORDER BY o.offered_package_lpa DESC
    ) AS offer_breakdown
FROM students s
INNER JOIN departments d ON s.department_id = d.department_id
INNER JOIN applications a ON s.student_id = a.student_id
INNER JOIN offers o ON a.application_id = o.application_id
INNER JOIN job_openings j ON a.job_id = j.job_id
INNER JOIN companies c ON j.company_id = c.company_id
GROUP BY s.student_id, s.usn, s.first_name, s.last_name, d.department_code, s.graduation_year, s.cgpa
HAVING COUNT(o.offer_id) > 1
ORDER BY total_offers_received DESC, highest_offered_lpa DESC;

-- 7. Application-to-selection conversion rate (overall and per job opening)
SELECT
    COUNT(DISTINCT a.application_id) AS total_applications,
    COUNT(DISTINCT CASE WHEN a.application_status = 'Shortlisted' THEN a.application_id END) AS currently_shortlisted,
    COUNT(DISTINCT CASE WHEN a.application_status = 'Selected' THEN a.application_id END) AS selected_applications,
    COUNT(DISTINCT o.offer_id) AS offers_generated,
    COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN o.offer_id END) AS accepted_offers,
    ROUND(
        100.0 * COUNT(DISTINCT CASE WHEN a.application_status = 'Selected' THEN a.application_id END)
        / NULLIF(COUNT(DISTINCT a.application_id), 0),
        2
    ) AS application_to_selection_rate_pct,
    ROUND(
        100.0 * COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN o.offer_id END)
        / NULLIF(COUNT(DISTINCT a.application_id), 0),
        2
    ) AS application_to_placement_rate_pct
FROM applications a
LEFT JOIN offers o ON a.application_id = o.application_id;

-- 8. Interview-round success rate (by round type and round number)
SELECT
    ir.round_type,
    COUNT(ir.round_id) AS total_interviews,
    COUNT(CASE WHEN ir.round_status = 'Cleared' THEN 1 END) AS cleared_count,
    COUNT(CASE WHEN ir.round_status = 'Rejected' THEN 1 END) AS rejected_count,
    COUNT(CASE WHEN ir.round_status = 'Pending' THEN 1 END) AS pending_count,
    ROUND(
        100.0 * COUNT(CASE WHEN ir.round_status = 'Cleared' THEN 1 END)
        / NULLIF(COUNT(CASE WHEN ir.round_status IN ('Cleared', 'Rejected') THEN 1 END), 0),
        2
    ) AS completed_round_success_rate_pct
FROM interview_rounds ir
GROUP BY ir.round_type
ORDER BY completed_round_success_rate_pct DESC NULLS LAST, total_interviews DESC;

-- 9. Most demanded student skills (job requirement demand vs student supply vs placed student possession)
SELECT
    sk.skill_name,
    sk.skill_category,
    COUNT(DISTINCT jrs.job_id) AS job_openings_requiring_skill,
    COUNT(DISTINCT ss.student_id) AS students_possessing_skill,
    COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN s.student_id END) AS placed_students_with_skill
FROM skills sk
LEFT JOIN job_required_skills jrs ON sk.skill_id = jrs.skill_id
LEFT JOIN student_skills ss ON sk.skill_id = ss.skill_id
LEFT JOIN students s ON ss.student_id = s.student_id
LEFT JOIN applications a ON s.student_id = a.student_id
LEFT JOIN offers o ON a.application_id = o.application_id
GROUP BY sk.skill_id, sk.skill_name, sk.skill_category
ORDER BY job_openings_requiring_skill DESC, students_possessing_skill DESC, sk.skill_name;

-- 10. Department-wise average salary (Accepted offers only, avoiding skew from rejected/pending offers)
SELECT
    d.department_code,
    d.department_name,
    COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN s.student_id END) AS placed_students,
    COALESCE(ROUND(AVG(CASE WHEN o.offer_status = 'Accepted' THEN o.offered_package_lpa END), 2), 0) AS avg_package_lpa,
    COALESCE(MIN(CASE WHEN o.offer_status = 'Accepted' THEN o.offered_package_lpa END), 0) AS min_package_lpa,
    COALESCE(MAX(CASE WHEN o.offer_status = 'Accepted' THEN o.offered_package_lpa END), 0) AS max_package_lpa
FROM departments d
LEFT JOIN students s ON d.department_id = s.department_id
LEFT JOIN applications a ON s.student_id = a.student_id
LEFT JOIN offers o ON a.application_id = o.application_id
GROUP BY d.department_id, d.department_code, d.department_name
ORDER BY avg_package_lpa DESC, placed_students DESC;

-- 11. Number of students placed by graduation year
SELECT
    s.graduation_year,
    COUNT(DISTINCT s.student_id) AS total_students,
    COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN s.student_id END) AS placed_students,
    ROUND(
        100.0 * COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN s.student_id END)
        / NULLIF(COUNT(DISTINCT s.student_id), 0),
        2
    ) AS placement_percentage,
    COALESCE(ROUND(AVG(CASE WHEN o.offer_status = 'Accepted' THEN o.offered_package_lpa END), 2), 0) AS avg_package_lpa
FROM students s
LEFT JOIN applications a ON s.student_id = a.student_id
LEFT JOIN offers o ON a.application_id = o.application_id
GROUP BY s.graduation_year
ORDER BY s.graduation_year;

-- 12. Companies with the highest number of successful hires (accepted offers)
SELECT
    DENSE_RANK() OVER (ORDER BY COUNT(DISTINCT o.offer_id) DESC, AVG(o.offered_package_lpa) DESC) AS hire_rank,
    c.company_name,
    c.industry,
    c.location,
    COUNT(DISTINCT o.offer_id) AS successful_hires,
    ROUND(AVG(o.offered_package_lpa), 2) AS avg_hired_package_lpa
FROM companies c
INNER JOIN job_openings j ON c.company_id = j.company_id
INNER JOIN applications a ON j.job_id = a.job_id
INNER JOIN offers o ON a.application_id = o.application_id
WHERE o.offer_status = 'Accepted'
GROUP BY c.company_id, c.company_name, c.industry, c.location
ORDER BY successful_hires DESC, avg_hired_package_lpa DESC;
