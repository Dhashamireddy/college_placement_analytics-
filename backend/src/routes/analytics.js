const express = require('express');
const db = require('../db');

const router = express.Router();

// GET /api/dashboard - Live KPI summary & core dashboard charts
router.get('/dashboard', async (req, res, next) => {
  try {
    const [
      kpisRes,
      deptPlacementRes,
      companyHiringRes,
      salaryDistRes,
      appStatusRes,
    ] = await Promise.all([
      db.query(`
        SELECT
          (SELECT COUNT(*)::int FROM students) AS total_students,
          (SELECT COUNT(*)::int FROM companies) AS total_companies,
          (SELECT COUNT(*)::int FROM job_openings) AS total_job_openings,
          (SELECT COUNT(*)::int FROM applications) AS total_applications,
          (
            SELECT COUNT(DISTINCT a.student_id)::int
            FROM applications a
            JOIN offers o ON o.application_id = a.application_id
            WHERE o.offer_status = 'Accepted'
          ) AS total_placed_students,
          (
            SELECT COUNT(*)::int
            FROM offers
            WHERE offer_status = 'Accepted'
          ) AS accepted_offers,
          (
            SELECT COALESCE(ROUND(
              100.0 * COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN s.student_id END)
              / NULLIF(COUNT(DISTINCT s.student_id), 0),
              2
            ), 0)::float
            FROM students s
            LEFT JOIN applications a ON s.student_id = a.student_id
            LEFT JOIN offers o ON a.application_id = o.application_id
          ) AS overall_placement_percentage,
          (
            SELECT COALESCE(ROUND(AVG(offered_package_lpa), 2), 0)::float
            FROM offers
            WHERE offer_status = 'Accepted'
          ) AS average_salary_lpa,
          (
            SELECT COALESCE(MIN(offered_package_lpa), 0)::float
            FROM offers
            WHERE offer_status = 'Accepted'
          ) AS min_salary_lpa,
          (
            SELECT COALESCE(MAX(offered_package_lpa), 0)::float
            FROM offers
            WHERE offer_status = 'Accepted'
          ) AS max_salary_lpa
      `),
      db.query(`
        SELECT
          d.department_code,
          d.department_name,
          COUNT(DISTINCT s.student_id)::int AS total_students,
          COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN s.student_id END)::int AS placed_students,
          COALESCE(ROUND(
            100.0 * COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN s.student_id END)
            / NULLIF(COUNT(DISTINCT s.student_id), 0),
            2
          ), 0)::float AS placement_percentage
        FROM departments d
        LEFT JOIN students s ON d.department_id = s.department_id
        LEFT JOIN applications a ON s.student_id = a.student_id
        LEFT JOIN offers o ON a.application_id = o.application_id
        GROUP BY d.department_id, d.department_code, d.department_name
        ORDER BY placement_percentage DESC, placed_students DESC
      `),
      db.query(`
        SELECT
          c.company_name,
          COUNT(DISTINCT a.application_id)::int AS total_applications,
          COUNT(DISTINCT o.offer_id)::int AS total_offers,
          COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN o.offer_id END)::int AS accepted_offers
        FROM companies c
        LEFT JOIN job_openings j ON c.company_id = j.company_id
        LEFT JOIN applications a ON j.job_id = a.job_id
        LEFT JOIN offers o ON a.application_id = o.application_id
        GROUP BY c.company_id, c.company_name
        ORDER BY accepted_offers DESC, total_offers DESC, total_applications DESC
      `),
      db.query(`
        SELECT
          tier_label,
          COUNT(*)::int AS offer_count
        FROM (
          SELECT
            CASE
              WHEN offered_package_lpa >= 25 THEN '25+ LPA'
              WHEN offered_package_lpa >= 15 THEN '15 - 24.9 LPA'
              WHEN offered_package_lpa >= 9  THEN '9 - 14.9 LPA'
              ELSE 'Under 9 LPA'
            END AS tier_label,
            CASE
              WHEN offered_package_lpa >= 25 THEN 4
              WHEN offered_package_lpa >= 15 THEN 3
              WHEN offered_package_lpa >= 9  THEN 2
              ELSE 1
            END AS sort_order
          FROM offers
          WHERE offer_status = 'Accepted'
        ) t
        GROUP BY tier_label, sort_order
        ORDER BY sort_order ASC
      `),
      db.query(`
        SELECT
          application_status,
          COUNT(*)::int AS total_applications
        FROM applications
        GROUP BY application_status
        ORDER BY total_applications DESC
      `),
    ]);

    res.json({
      kpis: kpisRes.rows[0],
      departmentPlacement: deptPlacementRes.rows,
      companyHiring: companyHiringRes.rows,
      salaryDistribution: salaryDistRes.rows,
      applicationStatusDistribution: appStatusRes.rows,
    });
  } catch (err) {
    next(err);
  }
});

// GET /api/analytics - All 12 Placement Analytics Reports
router.get('/analytics', async (req, res, next) => {
  try {
    const [
      departmentPlacement,
      companyHiring,
      salarySummary,
      highestPayingCompanies,
      unplacedStudents,
      multiOfferStudents,
      conversionRate,
      interviewSuccess,
      demandedSkills,
      departmentAvgSalary,
      graduationYearPlacements,
      topHiringCompanies,
    ] = await Promise.all([
      // 1. Department-wise placement percentage
      db.query(`
        SELECT
          d.department_code,
          d.department_name,
          COUNT(DISTINCT s.student_id)::int AS total_students,
          COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN s.student_id END)::int AS placed_students,
          COUNT(DISTINCT a.application_id)::int AS total_applications,
          COUNT(DISTINCT o.offer_id)::int AS total_offers,
          COALESCE(ROUND(
            100.0 * COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN s.student_id END)
            / NULLIF(COUNT(DISTINCT s.student_id), 0),
            2
          ), 0)::float AS placement_percentage
        FROM departments d
        LEFT JOIN students s ON d.department_id = s.department_id
        LEFT JOIN applications a ON s.student_id = a.student_id
        LEFT JOIN offers o ON a.application_id = o.application_id
        GROUP BY d.department_id, d.department_code, d.department_name
        ORDER BY placement_percentage DESC, placed_students DESC
      `),
      // 2. Company-wise hiring statistics
      db.query(`
        SELECT
          c.company_name,
          c.industry,
          COUNT(DISTINCT j.job_id)::int AS job_openings_count,
          COUNT(DISTINCT a.application_id)::int AS total_applications,
          COUNT(DISTINCT a.student_id)::int AS unique_applicants,
          COUNT(DISTINCT o.offer_id)::int AS offers_extended,
          COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN o.offer_id END)::int AS accepted_hires,
          COUNT(DISTINCT CASE WHEN o.offer_status = 'Offered' THEN o.offer_id END)::int AS pending_offers,
          COUNT(DISTINCT CASE WHEN o.offer_status = 'Rejected' THEN o.offer_id END)::int AS rejected_offers,
          COALESCE(ROUND(
            100.0 * COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN o.offer_id END)
            / NULLIF(COUNT(DISTINCT o.offer_id), 0),
            2
          ), 0)::float AS offer_acceptance_rate_pct
        FROM companies c
        LEFT JOIN job_openings j ON c.company_id = j.company_id
        LEFT JOIN applications a ON j.job_id = a.job_id
        LEFT JOIN offers o ON a.application_id = o.application_id
        GROUP BY c.company_id, c.company_name, c.industry
        ORDER BY accepted_hires DESC, offers_extended DESC, total_applications DESC
      `),
      // 3. Average, minimum and maximum salary packages
      db.query(`
        SELECT
          'Accepted Offers (Actual Placements)' AS scope,
          COUNT(*)::int AS offer_count,
          COALESCE(ROUND(AVG(offered_package_lpa), 2), 0)::float AS avg_package_lpa,
          COALESCE(MIN(offered_package_lpa), 0)::float AS min_package_lpa,
          COALESCE(MAX(offered_package_lpa), 0)::float AS max_package_lpa
        FROM offers
        WHERE offer_status = 'Accepted'
        UNION ALL
        SELECT
          'All Offers Extended' AS scope,
          COUNT(*)::int AS offer_count,
          COALESCE(ROUND(AVG(offered_package_lpa), 2), 0)::float AS avg_package_lpa,
          COALESCE(MIN(offered_package_lpa), 0)::float AS min_package_lpa,
          COALESCE(MAX(offered_package_lpa), 0)::float AS max_package_lpa
        FROM offers
      `),
      // 4. Highest-paying companies
      db.query(`
        SELECT
          DENSE_RANK() OVER (ORDER BY MAX(o.offered_package_lpa) DESC, AVG(o.offered_package_lpa) DESC)::int AS pay_rank,
          c.company_name,
          c.industry,
          COUNT(o.offer_id)::int AS accepted_hires,
          MAX(o.offered_package_lpa)::float AS highest_package_lpa,
          ROUND(AVG(o.offered_package_lpa), 2)::float AS average_package_lpa,
          MIN(o.offered_package_lpa)::float AS lowest_package_lpa
        FROM companies c
        INNER JOIN job_openings j ON c.company_id = j.company_id
        INNER JOIN applications a ON j.job_id = a.job_id
        INNER JOIN offers o ON a.application_id = o.application_id
        WHERE o.offer_status = 'Accepted'
        GROUP BY c.company_id, c.company_name, c.industry
        ORDER BY highest_package_lpa DESC, average_package_lpa DESC
      `),
      // 5. Students who have not received any offers
      db.query(`
        SELECT
          s.student_id,
          s.usn,
          s.first_name || ' ' || s.last_name AS student_name,
          d.department_code,
          s.graduation_year,
          s.cgpa::float,
          s.backlogs,
          COUNT(a.application_id)::int AS applications_submitted
        FROM students s
        INNER JOIN departments d ON s.department_id = d.department_id
        LEFT JOIN applications a ON s.student_id = a.student_id
        LEFT JOIN offers o ON a.application_id = o.application_id
        GROUP BY s.student_id, s.usn, s.first_name, s.last_name, d.department_code, s.graduation_year, s.cgpa, s.backlogs
        HAVING COUNT(o.offer_id) = 0
        ORDER BY applications_submitted DESC, s.cgpa DESC
      `),
      // 6. Students who received multiple offers
      db.query(`
        SELECT
          s.student_id,
          s.usn,
          s.first_name || ' ' || s.last_name AS student_name,
          d.department_code,
          s.graduation_year,
          s.cgpa::float,
          COUNT(o.offer_id)::int AS total_offers_received,
          COUNT(CASE WHEN o.offer_status = 'Accepted' THEN 1 END)::int AS accepted_offers,
          MAX(o.offered_package_lpa)::float AS highest_offered_lpa,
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
        ORDER BY total_offers_received DESC, highest_offered_lpa DESC
      `),
      // 7. Application-to-selection conversion rate
      db.query(`
        SELECT
          COUNT(DISTINCT a.application_id)::int AS total_applications,
          COUNT(DISTINCT CASE WHEN a.application_status = 'Shortlisted' THEN a.application_id END)::int AS currently_shortlisted,
          COUNT(DISTINCT CASE WHEN a.application_status = 'Selected' THEN a.application_id END)::int AS selected_applications,
          COUNT(DISTINCT o.offer_id)::int AS offers_generated,
          COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN o.offer_id END)::int AS accepted_offers,
          COALESCE(ROUND(
            100.0 * COUNT(DISTINCT CASE WHEN a.application_status = 'Selected' THEN a.application_id END)
            / NULLIF(COUNT(DISTINCT a.application_id), 0),
            2
          ), 0)::float AS application_to_selection_rate_pct,
          COALESCE(ROUND(
            100.0 * COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN o.offer_id END)
            / NULLIF(COUNT(DISTINCT a.application_id), 0),
            2
          ), 0)::float AS application_to_placement_rate_pct
        FROM applications a
        LEFT JOIN offers o ON a.application_id = o.application_id
      `),
      // 8. Interview-round success rate
      db.query(`
        SELECT
          ir.round_type,
          COUNT(ir.round_id)::int AS total_interviews,
          COUNT(CASE WHEN ir.round_status = 'Cleared' THEN 1 END)::int AS cleared_count,
          COUNT(CASE WHEN ir.round_status = 'Rejected' THEN 1 END)::int AS rejected_count,
          COUNT(CASE WHEN ir.round_status = 'Pending' THEN 1 END)::int AS pending_count,
          COALESCE(ROUND(
            100.0 * COUNT(CASE WHEN ir.round_status = 'Cleared' THEN 1 END)
            / NULLIF(COUNT(CASE WHEN ir.round_status IN ('Cleared', 'Rejected') THEN 1 END), 0),
            2
          ), 0)::float AS completed_round_success_rate_pct
        FROM interview_rounds ir
        GROUP BY ir.round_type
        ORDER BY completed_round_success_rate_pct DESC, total_interviews DESC
      `),
      // 9. Most demanded student skills
      db.query(`
        SELECT
          sk.skill_name,
          sk.skill_category,
          COUNT(DISTINCT jrs.job_id)::int AS job_openings_requiring_skill,
          COUNT(DISTINCT ss.student_id)::int AS students_possessing_skill,
          COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN s.student_id END)::int AS placed_students_with_skill
        FROM skills sk
        LEFT JOIN job_required_skills jrs ON sk.skill_id = jrs.skill_id
        LEFT JOIN student_skills ss ON sk.skill_id = ss.skill_id
        LEFT JOIN students s ON ss.student_id = s.student_id
        LEFT JOIN applications a ON s.student_id = a.student_id
        LEFT JOIN offers o ON a.application_id = o.application_id
        GROUP BY sk.skill_id, sk.skill_name, sk.skill_category
        ORDER BY job_openings_requiring_skill DESC, students_possessing_skill DESC, sk.skill_name
      `),
      // 10. Department-wise average salary
      db.query(`
        SELECT
          d.department_code,
          d.department_name,
          COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN s.student_id END)::int AS placed_students,
          COALESCE(ROUND(AVG(CASE WHEN o.offer_status = 'Accepted' THEN o.offered_package_lpa END), 2), 0)::float AS avg_package_lpa,
          COALESCE(MIN(CASE WHEN o.offer_status = 'Accepted' THEN o.offered_package_lpa END), 0)::float AS min_package_lpa,
          COALESCE(MAX(CASE WHEN o.offer_status = 'Accepted' THEN o.offered_package_lpa END), 0)::float AS max_package_lpa
        FROM departments d
        LEFT JOIN students s ON d.department_id = s.department_id
        LEFT JOIN applications a ON s.student_id = a.student_id
        LEFT JOIN offers o ON a.application_id = o.application_id
        GROUP BY d.department_id, d.department_code, d.department_name
        ORDER BY avg_package_lpa DESC, placed_students DESC
      `),
      // 11. Number of students placed by graduation year
      db.query(`
        SELECT
          s.graduation_year,
          COUNT(DISTINCT s.student_id)::int AS total_students,
          COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN s.student_id END)::int AS placed_students,
          COALESCE(ROUND(
            100.0 * COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN s.student_id END)
            / NULLIF(COUNT(DISTINCT s.student_id), 0),
            2
          ), 0)::float AS placement_percentage,
          COALESCE(ROUND(AVG(CASE WHEN o.offer_status = 'Accepted' THEN o.offered_package_lpa END), 2), 0)::float AS avg_package_lpa
        FROM students s
        LEFT JOIN applications a ON s.student_id = a.student_id
        LEFT JOIN offers o ON a.application_id = o.application_id
        GROUP BY s.graduation_year
        ORDER BY s.graduation_year
      `),
      // 12. Companies with the highest number of successful hires
      db.query(`
        SELECT
          DENSE_RANK() OVER (ORDER BY COUNT(DISTINCT o.offer_id) DESC, AVG(o.offered_package_lpa) DESC)::int AS hire_rank,
          c.company_name,
          c.industry,
          c.location,
          COUNT(DISTINCT o.offer_id)::int AS successful_hires,
          ROUND(AVG(o.offered_package_lpa), 2)::float AS avg_hired_package_lpa
        FROM companies c
        INNER JOIN job_openings j ON c.company_id = j.company_id
        INNER JOIN applications a ON j.job_id = a.job_id
        INNER JOIN offers o ON a.application_id = o.application_id
        WHERE o.offer_status = 'Accepted'
        GROUP BY c.company_id, c.company_name, c.industry, c.location
        ORDER BY successful_hires DESC, avg_hired_package_lpa DESC
      `),
    ]);

    res.json({
      departmentPlacement: departmentPlacement.rows,
      companyHiring: companyHiring.rows,
      salarySummary: salarySummary.rows,
      highestPayingCompanies: highestPayingCompanies.rows,
      unplacedStudents: unplacedStudents.rows,
      multiOfferStudents: multiOfferStudents.rows,
      conversionRate: conversionRate.rows[0],
      interviewSuccess: interviewSuccess.rows,
      demandedSkills: demandedSkills.rows,
      departmentAvgSalary: departmentAvgSalary.rows,
      graduationYearPlacements: graduationYearPlacements.rows,
      topHiringCompanies: topHiringCompanies.rows,
    });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
