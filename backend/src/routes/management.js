const express = require('express');
const db = require('../db');

const router = express.Router();

// Helper for dynamic parameterized WHERE clauses
function buildWhere(conditions) {
  return conditions.length ? `WHERE ${conditions.join(' AND ')}` : '';
}

// =============================================================================
// LOOKUPS: Departments & Skills
// =============================================================================

router.get('/departments', async (req, res, next) => {
  try {
    const result = await db.query(
      'SELECT department_id, department_name, department_code FROM departments ORDER BY department_name'
    );
    res.json(result.rows);
  } catch (err) {
    next(err);
  }
});

router.get('/skills', async (req, res, next) => {
  try {
    const result = await db.query(
      'SELECT skill_id, skill_name, skill_category FROM skills ORDER BY skill_name'
    );
    res.json(result.rows);
  } catch (err) {
    next(err);
  }
});

// =============================================================================
// STUDENTS CRUD + Search/Filter
// =============================================================================

router.get('/students', async (req, res, next) => {
  try {
    const { search, department_id, graduation_year, placement_status } = req.query;
    const params = [];
    const conditions = [];

    if (search) {
      params.push(`%${search.trim()}%`);
      conditions.push(
        `(s.usn ILIKE $${params.length} OR s.first_name ILIKE $${params.length} OR s.last_name ILIKE $${params.length} OR s.email ILIKE $${params.length})`
      );
    }
    if (department_id) {
      params.push(Number(department_id));
      conditions.push(`s.department_id = $${params.length}`);
    }
    if (graduation_year) {
      params.push(Number(graduation_year));
      conditions.push(`s.graduation_year = $${params.length}`);
    }

    const havingClause =
      placement_status === 'Placed'
        ? "HAVING COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN o.offer_id END) > 0"
        : placement_status === 'Unplaced'
          ? "HAVING COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN o.offer_id END) = 0"
          : '';

    const sql = `
      SELECT
        s.student_id,
        s.usn,
        s.first_name,
        s.last_name,
        s.first_name || ' ' || s.last_name AS student_name,
        s.email,
        s.phone,
        s.department_id,
        d.department_code,
        d.department_name,
        s.graduation_year,
        s.cgpa::float,
        s.backlogs,
        s.enrollment_date,
        COUNT(DISTINCT a.application_id)::int AS total_applications,
        COUNT(DISTINCT o.offer_id)::int AS total_offers,
        CASE
          WHEN COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN o.offer_id END) > 0
          THEN 'Placed'
          ELSE 'Unplaced'
        END AS placement_status,
        COALESCE(STRING_AGG(DISTINCT sk.skill_name, ', ' ORDER BY sk.skill_name), '') AS skills
      FROM students s
      INNER JOIN departments d ON s.department_id = d.department_id
      LEFT JOIN applications a ON s.student_id = a.student_id
      LEFT JOIN offers o ON a.application_id = o.application_id
      LEFT JOIN student_skills ss ON s.student_id = ss.student_id
      LEFT JOIN skills sk ON ss.skill_id = sk.skill_id
      ${buildWhere(conditions)}
      GROUP BY
        s.student_id, s.usn, s.first_name, s.last_name, s.email, s.phone,
        s.department_id, d.department_code, d.department_name,
        s.graduation_year, s.cgpa, s.backlogs, s.enrollment_date
      ${havingClause}
      ORDER BY s.student_id DESC
    `;

    const result = await db.query(sql, params);
    res.json(result.rows);
  } catch (err) {
    next(err);
  }
});

router.post('/students', async (req, res, next) => {
  try {
    const {
      usn,
      first_name,
      last_name,
      email,
      phone,
      department_id,
      graduation_year,
      cgpa,
      backlogs = 0,
      enrollment_date,
    } = req.body;

    if (!usn || !first_name || !last_name || !email || !department_id || !graduation_year || cgpa === undefined) {
      return res.status(400).json({ error: 'Missing required student fields.' });
    }

    const enrollDate = enrollment_date || `${Number(graduation_year) - 4}-08-01`;
    const result = await db.query(
      `
      INSERT INTO students (
        usn, first_name, last_name, email, phone, department_id,
        graduation_year, cgpa, backlogs, enrollment_date
      )
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
      RETURNING *
      `,
      [
        usn.trim().toUpperCase(),
        first_name.trim(),
        last_name.trim(),
        email.trim().toLowerCase(),
        phone ? phone.trim() : null,
        Number(department_id),
        Number(graduation_year),
        Number(cgpa),
        Number(backlogs),
        enrollDate,
      ]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    next(err);
  }
});

router.delete('/students/:id', async (req, res, next) => {
  try {
    const result = await db.query('DELETE FROM students WHERE student_id = $1 RETURNING student_id', [
      Number(req.params.id),
    ]);
    if (!result.rowCount) return res.status(404).json({ error: 'Student not found.' });
    res.json({ deleted: true, student_id: Number(req.params.id) });
  } catch (err) {
    next(err);
  }
});

// =============================================================================
// COMPANIES CRUD + Search/Filter
// =============================================================================

router.get('/companies', async (req, res, next) => {
  try {
    const { search, industry } = req.query;
    const params = [];
    const conditions = [];

    if (search) {
      params.push(`%${search.trim()}%`);
      conditions.push(`(c.company_name ILIKE $${params.length} OR c.location ILIKE $${params.length})`);
    }
    if (industry) {
      params.push(industry);
      conditions.push(`c.industry = $${params.length}`);
    }

    const result = await db.query(
      `
      SELECT
        c.company_id,
        c.company_name,
        c.industry,
        c.company_website,
        c.location,
        c.company_size,
        COUNT(DISTINCT j.job_id)::int AS job_openings_count,
        COUNT(DISTINCT a.application_id)::int AS total_applications,
        COUNT(DISTINCT CASE WHEN o.offer_status = 'Accepted' THEN o.offer_id END)::int AS accepted_hires
      FROM companies c
      LEFT JOIN job_openings j ON c.company_id = j.company_id
      LEFT JOIN applications a ON j.job_id = a.job_id
      LEFT JOIN offers o ON a.application_id = o.application_id
      ${buildWhere(conditions)}
      GROUP BY c.company_id
      ORDER BY c.company_name ASC
      `,
      params
    );
    res.json(result.rows);
  } catch (err) {
    next(err);
  }
});

router.post('/companies', async (req, res, next) => {
  try {
    const { company_name, industry, company_website, location, company_size } = req.body;
    if (!company_name || !industry || !location) {
      return res.status(400).json({ error: 'Company name, industry, and location are required.' });
    }
    const result = await db.query(
      `
      INSERT INTO companies (company_name, industry, company_website, location, company_size)
      VALUES ($1, $2, $3, $4, $5)
      RETURNING *
      `,
      [
        company_name.trim(),
        industry.trim(),
        company_website ? company_website.trim() : null,
        location.trim(),
        company_size || null,
      ]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    next(err);
  }
});

router.delete('/companies/:id', async (req, res, next) => {
  try {
    const result = await db.query('DELETE FROM companies WHERE company_id = $1 RETURNING company_id', [
      Number(req.params.id),
    ]);
    if (!result.rowCount) return res.status(404).json({ error: 'Company not found.' });
    res.json({ deleted: true, company_id: Number(req.params.id) });
  } catch (err) {
    next(err);
  }
});

// =============================================================================
// JOB OPENINGS CRUD + Search/Filter
// =============================================================================

router.get('/jobs', async (req, res, next) => {
  try {
    const { search, job_status, employment_type, company_id } = req.query;
    const params = [];
    const conditions = [];

    if (search) {
      params.push(`%${search.trim()}%`);
      conditions.push(`(j.job_title ILIKE $${params.length} OR c.company_name ILIKE $${params.length})`);
    }
    if (job_status) {
      params.push(job_status);
      conditions.push(`j.job_status = $${params.length}`);
    }
    if (employment_type) {
      params.push(employment_type);
      conditions.push(`j.employment_type = $${params.length}`);
    }
    if (company_id) {
      params.push(Number(company_id));
      conditions.push(`j.company_id = $${params.length}`);
    }

    const result = await db.query(
      `
      SELECT
        j.job_id,
        j.company_id,
        c.company_name,
        j.job_title,
        j.job_description,
        j.job_location,
        j.employment_type,
        j.minimum_cgpa::float,
        j.maximum_backlogs,
        j.package_lpa::float,
        j.application_deadline,
        j.job_status,
        COALESCE(STRING_AGG(DISTINCT d.department_code, ', ' ORDER BY d.department_code), 'All') AS eligible_departments,
        COUNT(DISTINCT a.application_id)::int AS total_applications
      FROM job_openings j
      INNER JOIN companies c ON j.company_id = c.company_id
      LEFT JOIN job_eligible_departments jed ON j.job_id = jed.job_id
      LEFT JOIN departments d ON jed.department_id = d.department_id
      LEFT JOIN applications a ON j.job_id = a.job_id
      ${buildWhere(conditions)}
      GROUP BY j.job_id, c.company_name
      ORDER BY j.package_lpa DESC, j.job_id DESC
      `,
      params
    );
    res.json(result.rows);
  } catch (err) {
    next(err);
  }
});

router.post('/jobs', async (req, res, next) => {
  const client = await db.pool.connect();
  try {
    const {
      company_id,
      job_title,
      job_description,
      job_location,
      employment_type = 'Full-time',
      minimum_cgpa = 0,
      maximum_backlogs = 0,
      package_lpa,
      application_deadline,
      job_status = 'Open',
      eligible_department_ids = [],
    } = req.body;

    if (!company_id || !job_title || !package_lpa) {
      return res.status(400).json({ error: 'Company, job title, and package LPA are required.' });
    }

    await client.query('BEGIN');
    const jobRes = await client.query(
      `
      INSERT INTO job_openings (
        company_id, job_title, job_description, job_location, employment_type,
        minimum_cgpa, maximum_backlogs, package_lpa, application_deadline, job_status
      )
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
      RETURNING *
      `,
      [
        Number(company_id),
        job_title.trim(),
        job_description ? job_description.trim() : null,
        job_location ? job_location.trim() : null,
        employment_type,
        Number(minimum_cgpa),
        Number(maximum_backlogs),
        Number(package_lpa),
        application_deadline || null,
        job_status,
      ]
    );

    const newJob = jobRes.rows[0];
    if (Array.isArray(eligible_department_ids) && eligible_department_ids.length > 0) {
      for (const deptId of eligible_department_ids) {
        await client.query(
          'INSERT INTO job_eligible_departments (job_id, department_id) VALUES ($1, $2) ON CONFLICT DO NOTHING',
          [newJob.job_id, Number(deptId)]
        );
      }
    }

    await client.query('COMMIT');
    res.status(201).json(newJob);
  } catch (err) {
    await client.query('ROLLBACK');
    next(err);
  } finally {
    client.release();
  }
});

router.patch('/jobs/:id/status', async (req, res, next) => {
  try {
    const { job_status } = req.body;
    const result = await db.query(
      'UPDATE job_openings SET job_status = $1 WHERE job_id = $2 RETURNING *',
      [job_status, Number(req.params.id)]
    );
    if (!result.rowCount) return res.status(404).json({ error: 'Job opening not found.' });
    res.json(result.rows[0]);
  } catch (err) {
    next(err);
  }
});

// =============================================================================
// APPLICATIONS CRUD + Search/Filter
// =============================================================================

router.get('/applications', async (req, res, next) => {
  try {
    const { search, application_status, company_id } = req.query;
    const params = [];
    const conditions = [];

    if (search) {
      params.push(`%${search.trim()}%`);
      conditions.push(
        `(s.usn ILIKE $${params.length} OR s.first_name ILIKE $${params.length} OR s.last_name ILIKE $${params.length} OR c.company_name ILIKE $${params.length} OR j.job_title ILIKE $${params.length})`
      );
    }
    if (application_status) {
      params.push(application_status);
      conditions.push(`a.application_status = $${params.length}`);
    }
    if (company_id) {
      params.push(Number(company_id));
      conditions.push(`c.company_id = $${params.length}`);
    }

    const result = await db.query(
      `
      SELECT
        a.application_id,
        a.student_id,
        s.usn,
        s.first_name || ' ' || s.last_name AS student_name,
        d.department_code,
        s.cgpa::float,
        a.job_id,
        c.company_name,
        j.job_title,
        j.package_lpa::float,
        a.application_date,
        a.application_status,
        a.current_round
      FROM applications a
      INNER JOIN students s ON a.student_id = s.student_id
      INNER JOIN departments d ON s.department_id = d.department_id
      INNER JOIN job_openings j ON a.job_id = j.job_id
      INNER JOIN companies c ON j.company_id = c.company_id
      ${buildWhere(conditions)}
      ORDER BY a.application_date DESC, a.application_id DESC
      `,
      params
    );
    res.json(result.rows);
  } catch (err) {
    next(err);
  }
});

router.post('/applications', async (req, res, next) => {
  try {
    const { student_id, job_id, application_status = 'Applied' } = req.body;
    if (!student_id || !job_id) {
      return res.status(400).json({ error: 'Student and job opening are required.' });
    }

    const result = await db.query(
      `
      INSERT INTO applications (student_id, job_id, application_status)
      VALUES ($1, $2, $3)
      RETURNING *
      `,
      [Number(student_id), Number(job_id), application_status]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    next(err);
  }
});

router.patch('/applications/:id/status', async (req, res, next) => {
  try {
    const { application_status } = req.body;
    const result = await db.query(
      'UPDATE applications SET application_status = $1 WHERE application_id = $2 RETURNING *',
      [application_status, Number(req.params.id)]
    );
    if (!result.rowCount) return res.status(404).json({ error: 'Application not found.' });
    res.json(result.rows[0]);
  } catch (err) {
    next(err);
  }
});

// =============================================================================
// INTERVIEW ROUNDS CRUD + Search/Filter
// =============================================================================

router.get('/interviews', async (req, res, next) => {
  try {
    const { search, round_status, round_type } = req.query;
    const params = [];
    const conditions = [];

    if (search) {
      params.push(`%${search.trim()}%`);
      conditions.push(
        `(s.usn ILIKE $${params.length} OR s.first_name ILIKE $${params.length} OR c.company_name ILIKE $${params.length} OR ir.round_name ILIKE $${params.length})`
      );
    }
    if (round_status) {
      params.push(round_status);
      conditions.push(`ir.round_status = $${params.length}`);
    }
    if (round_type) {
      params.push(round_type);
      conditions.push(`ir.round_type = $${params.length}`);
    }

    const result = await db.query(
      `
      SELECT
        ir.round_id,
        ir.application_id,
        s.usn,
        s.first_name || ' ' || s.last_name AS student_name,
        c.company_name,
        j.job_title,
        ir.round_number,
        ir.round_name,
        ir.round_type,
        ir.interview_date,
        ir.round_status,
        ir.feedback
      FROM interview_rounds ir
      INNER JOIN applications a ON ir.application_id = a.application_id
      INNER JOIN students s ON a.student_id = s.student_id
      INNER JOIN job_openings j ON a.job_id = j.job_id
      INNER JOIN companies c ON j.company_id = c.company_id
      ${buildWhere(conditions)}
      ORDER BY ir.interview_date DESC NULLS LAST, ir.round_id DESC
      `,
      params
    );
    res.json(result.rows);
  } catch (err) {
    next(err);
  }
});

router.post('/interviews', async (req, res, next) => {
  const client = await db.pool.connect();
  try {
    const {
      application_id,
      round_number,
      round_name,
      round_type = 'Technical',
      interview_date,
      round_status = 'Pending',
      feedback,
    } = req.body;

    if (!application_id || !round_number || !round_name) {
      return res.status(400).json({ error: 'Application, round number, and round name are required.' });
    }

    await client.query('BEGIN');
    const roundRes = await client.query(
      `
      INSERT INTO interview_rounds (
        application_id, round_number, round_name, round_type, interview_date, round_status, feedback
      )
      VALUES ($1, $2, $3, $4, $5, $6, $7)
      RETURNING *
      `,
      [
        Number(application_id),
        Number(round_number),
        round_name.trim(),
        round_type,
        interview_date || null,
        round_status,
        feedback ? feedback.trim() : null,
      ]
    );

    await client.query(
      `
      UPDATE applications
      SET current_round = GREATEST(current_round, $1)
      WHERE application_id = $2
      `,
      [Number(round_number), Number(application_id)]
    );

    await client.query('COMMIT');
    res.status(201).json(roundRes.rows[0]);
  } catch (err) {
    await client.query('ROLLBACK');
    next(err);
  } finally {
    client.release();
  }
});

router.patch('/interviews/:id/status', async (req, res, next) => {
  try {
    const { round_status } = req.body;
    const result = await db.query(
      'UPDATE interview_rounds SET round_status = $1 WHERE round_id = $2 RETURNING *',
      [round_status, Number(req.params.id)]
    );
    if (!result.rowCount) return res.status(404).json({ error: 'Interview round not found.' });
    res.json(result.rows[0]);
  } catch (err) {
    next(err);
  }
});

// =============================================================================
// OFFERS CRUD + Search/Filter
// =============================================================================

router.get('/offers', async (req, res, next) => {
  try {
    const { search, offer_status } = req.query;
    const params = [];
    const conditions = [];

    if (search) {
      params.push(`%${search.trim()}%`);
      conditions.push(
        `(s.usn ILIKE $${params.length} OR s.first_name || ' ' || s.last_name ILIKE $${params.length} OR c.company_name ILIKE $${params.length} OR j.job_title ILIKE $${params.length})`
      );
    }
    if (offer_status) {
      params.push(offer_status);
      conditions.push(`o.offer_status = $${params.length}`);
    }

    const result = await db.query(
      `
      SELECT
        o.offer_id,
        o.application_id,
        s.student_id,
        s.usn,
        s.first_name || ' ' || s.last_name AS student_name,
        d.department_code,
        c.company_name,
        j.job_title,
        o.offered_package_lpa::float,
        o.offer_date,
        o.joining_date,
        o.offer_status
      FROM offers o
      INNER JOIN applications a ON o.application_id = a.application_id
      INNER JOIN students s ON a.student_id = s.student_id
      INNER JOIN departments d ON s.department_id = d.department_id
      INNER JOIN job_openings j ON a.job_id = j.job_id
      INNER JOIN companies c ON j.company_id = c.company_id
      ${buildWhere(conditions)}
      ORDER BY o.offer_date DESC, o.offer_id DESC
      `,
      params
    );
    res.json(result.rows);
  } catch (err) {
    next(err);
  }
});

router.post('/offers', async (req, res, next) => {
  const client = await db.pool.connect();
  try {
    const {
      application_id,
      offered_package_lpa,
      offer_date,
      joining_date,
      offer_status = 'Offered',
    } = req.body;

    if (!application_id || !offered_package_lpa) {
      return res.status(400).json({ error: 'Application and offered package LPA are required.' });
    }

    await client.query('BEGIN');
    const offerRes = await client.query(
      `
      INSERT INTO offers (application_id, offered_package_lpa, offer_date, joining_date, offer_status)
      VALUES ($1, $2, COALESCE($3::date, CURRENT_DATE), $4, $5)
      RETURNING *
      `,
      [
        Number(application_id),
        Number(offered_package_lpa),
        offer_date || null,
        joining_date || null,
        offer_status,
      ]
    );

    await client.query(
      "UPDATE applications SET application_status = 'Selected' WHERE application_id = $1",
      [Number(application_id)]
    );

    await client.query('COMMIT');
    res.status(201).json(offerRes.rows[0]);
  } catch (err) {
    await client.query('ROLLBACK');
    next(err);
  } finally {
    client.release();
  }
});

router.patch('/offers/:id/status', async (req, res, next) => {
  const client = await db.pool.connect();
  try {
    const { offer_status } = req.body;
    const offerId = Number(req.params.id);

    await client.query('BEGIN');
    const updatedRes = await client.query(
      'UPDATE offers SET offer_status = $1 WHERE offer_id = $2 RETURNING *',
      [offer_status, offerId]
    );

    if (!updatedRes.rowCount) {
      await client.query('ROLLBACK');
      return res.status(404).json({ error: 'Offer not found.' });
    }

    // If accepted, automatically mark any other pending 'Offered' offers for the same student as 'Rejected'
    if (offer_status === 'Accepted') {
      await client.query(
        `
        UPDATE offers o
        SET offer_status = 'Rejected'
        FROM applications a1
        JOIN applications a2 ON a1.student_id = a2.student_id
        WHERE o.application_id = a2.application_id
          AND a1.application_id = $1
          AND o.offer_id <> $2
          AND o.offer_status = 'Offered'
        `,
        [updatedRes.rows[0].application_id, offerId]
      );
    }

    await client.query('COMMIT');
    res.json(updatedRes.rows[0]);
  } catch (err) {
    await client.query('ROLLBACK');
    next(err);
  } finally {
    client.release();
  }
});

module.exports = router;
