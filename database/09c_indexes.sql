-- 09c. Database Indexes for Query Performance
-- Indexes on foreign keys and frequently filtered/sorted analytical columns.

-- Students indexes
CREATE INDEX IF NOT EXISTS idx_students_department_id ON students(department_id);
CREATE INDEX IF NOT EXISTS idx_students_graduation_year ON students(graduation_year);
CREATE INDEX IF NOT EXISTS idx_students_cgpa ON students(cgpa DESC);
CREATE INDEX IF NOT EXISTS idx_students_dept_grad_year ON students(department_id, graduation_year);

-- Companies indexes
CREATE INDEX IF NOT EXISTS idx_companies_industry ON companies(industry);
CREATE INDEX IF NOT EXISTS idx_companies_location ON companies(location);

-- Job Openings indexes
CREATE INDEX IF NOT EXISTS idx_job_openings_company_id ON job_openings(company_id);
CREATE INDEX IF NOT EXISTS idx_job_openings_status ON job_openings(job_status);
CREATE INDEX IF NOT EXISTS idx_job_openings_min_cgpa ON job_openings(minimum_cgpa);
CREATE INDEX IF NOT EXISTS idx_job_openings_package ON job_openings(package_lpa DESC);

-- Applications indexes
CREATE INDEX IF NOT EXISTS idx_applications_student_id ON applications(student_id);
CREATE INDEX IF NOT EXISTS idx_applications_job_id ON applications(job_id);
CREATE INDEX IF NOT EXISTS idx_applications_status ON applications(application_status);
CREATE INDEX IF NOT EXISTS idx_applications_date ON applications(application_date);

-- Interview Rounds indexes
CREATE INDEX IF NOT EXISTS idx_interview_rounds_application_id ON interview_rounds(application_id);
CREATE INDEX IF NOT EXISTS idx_interview_rounds_status ON interview_rounds(round_status);
CREATE INDEX IF NOT EXISTS idx_interview_rounds_type ON interview_rounds(round_type);

-- Offers indexes
CREATE INDEX IF NOT EXISTS idx_offers_status ON offers(offer_status);
CREATE INDEX IF NOT EXISTS idx_offers_package ON offers(offered_package_lpa DESC);
CREATE INDEX IF NOT EXISTS idx_offers_date ON offers(offer_date);

-- Junction table reverse-lookup indexes (composite PK already covers leading column)
CREATE INDEX IF NOT EXISTS idx_student_skills_skill_id ON student_skills(skill_id);
CREATE INDEX IF NOT EXISTS idx_job_eligible_depts_dept_id ON job_eligible_departments(department_id);
CREATE INDEX IF NOT EXISTS idx_job_required_skills_skill_id ON job_required_skills(skill_id);
