-- 09b. Normalized Job Eligibility & Required Skills Junction Tables
--
-- Design Rationale (1NF / 3NF Normalization):
-- 1. job_eligible_departments avoids storing comma-separated department codes
--    in job_openings.eligible_department (which would violate First Normal Form).
-- 2. job_required_skills models the M:N relationship between job_openings and skills,
--    enabling accurate skill-demand analytics and candidate skill-match queries.

CREATE TABLE IF NOT EXISTS job_eligible_departments (
    job_id INTEGER NOT NULL,
    department_id INTEGER NOT NULL,

    PRIMARY KEY (job_id, department_id),

    CONSTRAINT fk_job_dept_job
        FOREIGN KEY (job_id)
        REFERENCES job_openings(job_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_job_dept_department
        FOREIGN KEY (department_id)
        REFERENCES departments(department_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS job_required_skills (
    job_id INTEGER NOT NULL,
    skill_id INTEGER NOT NULL,
    is_mandatory BOOLEAN NOT NULL DEFAULT TRUE,

    PRIMARY KEY (job_id, skill_id),

    CONSTRAINT fk_job_skill_job
        FOREIGN KEY (job_id)
        REFERENCES job_openings(job_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_job_skill_skill
        FOREIGN KEY (skill_id)
        REFERENCES skills(skill_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
