-- 12. Seed Job Openings (18 job openings across 12 companies)
-- Includes Full-time & Internship roles, Open/Closed/On Hold statuses, and varied CGPA cutoffs.

INSERT INTO job_openings (
    company_id,
    job_title,
    job_description,
    job_location,
    employment_type,
    minimum_cgpa,
    maximum_backlogs,
    package_lpa,
    application_deadline,
    job_status
)
SELECT
    c.company_id,
    v.job_title,
    v.job_description,
    v.job_location,
    v.employment_type,
    v.minimum_cgpa,
    v.maximum_backlogs,
    v.package_lpa,
    v.application_deadline,
    v.job_status
FROM (
    VALUES
    -- Original 10 openings
    ('Google', 'Software Engineer', 'Backend and distributed systems development', 'Bengaluru', 'Full-time', 8.00, 0, 28.00, DATE '2026-12-15', 'Open'),
    ('Microsoft', 'Software Engineer', 'Cloud and application development', 'Hyderabad', 'Full-time', 7.50, 0, 24.00, DATE '2026-12-20', 'Open'),
    ('Amazon', 'SDE Intern', 'Software development and problem solving', 'Bengaluru', 'Internship', 7.00, 1, 12.00, DATE '2026-12-10', 'Open'),
    ('Infosys', 'Systems Engineer', 'Enterprise software development', 'Bengaluru', 'Full-time', 6.00, 2, 6.50, DATE '2026-12-25', 'Open'),
    ('TCS', 'Assistant Systems Engineer', 'Application development and maintenance', 'Mumbai', 'Full-time', 6.00, 2, 7.00, DATE '2026-12-22', 'Open'),
    ('Wipro', 'Project Engineer', 'Software engineering and testing', 'Bengaluru', 'Full-time', 6.50, 1, 7.50, DATE '2026-12-18', 'Open'),
    ('Flipkart', 'Frontend Developer', 'React-based web application development', 'Bengaluru', 'Full-time', 7.50, 0, 18.00, DATE '2026-12-12', 'Open'),
    ('Razorpay', 'Backend Developer', 'Payment systems and API development', 'Bengaluru', 'Full-time', 8.00, 0, 20.00, DATE '2026-12-19', 'Open'),
    ('Swiggy', 'Data Analyst', 'Data analysis and business intelligence', 'Bengaluru', 'Full-time', 7.00, 1, 14.00, DATE '2026-12-17', 'Open'),
    ('Accenture', 'Associate Software Engineer', 'Full-stack application development', 'Bengaluru', 'Full-time', 6.00, 2, 8.00, DATE '2026-12-28', 'Open'),

    -- 8 additional openings (total 18)
    ('Google', 'ML Engineer', 'Applied machine learning and search ranking models', 'Bengaluru', 'Full-time', 8.50, 0, 32.00, DATE '2026-12-24', 'Open'),
    ('Microsoft', 'Cloud Support Engineer', 'Azure infrastructure reliability and diagnostics', 'Hyderabad', 'Full-time', 7.00, 0, 19.50, DATE '2026-12-21', 'Open'),
    ('Amazon', 'SDE-1', 'Scalable e-commerce fulfillment microservices', 'Bengaluru', 'Full-time', 7.50, 0, 26.00, DATE '2026-12-16', 'Closed'),
    ('Zoho', 'Member Technical Staff', 'Full-stack SaaS product engineering', 'Chennai', 'Full-time', 7.00, 0, 11.50, DATE '2026-12-26', 'Open'),
    ('Zoho', 'QA Automation Engineer', 'Automated test frameworks and CI pipelines', 'Chennai', 'Full-time', 6.50, 1, 8.50, DATE '2026-12-29', 'Open'),
    ('Bosch', 'Embedded Systems Engineer', 'Automotive ECU firmware and C/C++ development', 'Bengaluru', 'Full-time', 7.00, 0, 9.50, DATE '2026-12-23', 'Open'),
    ('Bosch', 'CAD & Simulation Trainee', 'Mechanical design and finite element validation', 'Bengaluru', 'Full-time', 6.50, 1, 7.80, DATE '2026-12-30', 'Open'),
    ('Infosys', 'Site Reliability Specialist', 'Production observability and Kubernetes automation', 'Pune', 'Full-time', 7.00, 0, 9.00, DATE '2027-01-15', 'On Hold')
) AS v(
    company_name,
    job_title,
    job_description,
    job_location,
    employment_type,
    minimum_cgpa,
    maximum_backlogs,
    package_lpa,
    application_deadline,
    job_status
)
JOIN companies c
    ON c.company_name = v.company_name
ON CONFLICT (company_id, job_title) DO NOTHING;

SELECT j.job_id, c.company_name, j.job_title, j.package_lpa, j.minimum_cgpa, j.job_status
FROM job_openings j
JOIN companies c ON j.company_id = c.company_id
ORDER BY j.job_id;
