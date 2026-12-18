-- 04. Job Openings Table
-- Stores campus recruitment roles posted by companies with eligibility criteria and compensation.

CREATE TABLE IF NOT EXISTS job_openings (
    job_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id INTEGER NOT NULL,
    job_title VARCHAR(150) NOT NULL,
    job_description TEXT,
    job_location VARCHAR(150),
    employment_type VARCHAR(50) NOT NULL DEFAULT 'Full-time'
        CHECK (employment_type IN ('Full-time', 'Internship', 'Part-time', 'Contract')),
    minimum_cgpa NUMERIC(3,2) NOT NULL DEFAULT 0
        CHECK (minimum_cgpa BETWEEN 0 AND 10),
    maximum_backlogs INTEGER NOT NULL DEFAULT 0
        CHECK (maximum_backlogs >= 0),
    package_lpa NUMERIC(6,2) NOT NULL
        CHECK (package_lpa > 0),
    application_deadline DATE,
    job_status VARCHAR(30) NOT NULL DEFAULT 'Open'
        CHECK (job_status IN ('Open', 'Closed', 'On Hold')),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT unique_company_job_title
        UNIQUE (company_id, job_title),

    CONSTRAINT fk_job_company
        FOREIGN KEY (company_id)
        REFERENCES companies(company_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
