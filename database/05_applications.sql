-- 05. Applications Table
-- Tracks student applications to specific job openings (1 student can apply once per job).

CREATE TABLE IF NOT EXISTS applications (
    application_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_id INTEGER NOT NULL,
    job_id INTEGER NOT NULL,
    application_date DATE NOT NULL DEFAULT CURRENT_DATE,
    application_status VARCHAR(30) NOT NULL DEFAULT 'Applied'
        CHECK (
            application_status IN (
                'Applied',
                'Shortlisted',
                'Rejected',
                'Selected',
                'Withdrawn'
            )
        ),
    current_round INTEGER NOT NULL DEFAULT 0
        CHECK (current_round >= 0),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_application_student
        FOREIGN KEY (student_id)
        REFERENCES students(student_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_application_job
        FOREIGN KEY (job_id)
        REFERENCES job_openings(job_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT unique_student_job
        UNIQUE (student_id, job_id)
);
