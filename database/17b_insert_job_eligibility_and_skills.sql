-- 17b. Seed Normalized Job Eligible Departments and Job Required Skills

INSERT INTO job_eligible_departments (job_id, department_id)
SELECT j.job_id, d.department_id
FROM (
    VALUES
    ('Google', 'Software Engineer', 'CSE'),
    ('Google', 'Software Engineer', 'ISE'),
    ('Google', 'Software Engineer', 'AIML'),
    ('Google', 'ML Engineer', 'CSE'),
    ('Google', 'ML Engineer', 'AIML'),
    ('Microsoft', 'Software Engineer', 'CSE'),
    ('Microsoft', 'Software Engineer', 'ISE'),
    ('Microsoft', 'Software Engineer', 'AIML'),
    ('Microsoft', 'Software Engineer', 'ECE'),
    ('Microsoft', 'Cloud Support Engineer', 'CSE'),
    ('Microsoft', 'Cloud Support Engineer', 'ISE'),
    ('Microsoft', 'Cloud Support Engineer', 'ECE'),
    ('Amazon', 'SDE Intern', 'CSE'),
    ('Amazon', 'SDE Intern', 'ISE'),
    ('Amazon', 'SDE Intern', 'ECE'),
    ('Amazon', 'SDE Intern', 'AIML'),
    ('Amazon', 'SDE-1', 'CSE'),
    ('Amazon', 'SDE-1', 'ISE'),
    ('Amazon', 'SDE-1', 'AIML'),
    ('Infosys', 'Systems Engineer', 'CSE'),
    ('Infosys', 'Systems Engineer', 'ISE'),
    ('Infosys', 'Systems Engineer', 'ECE'),
    ('Infosys', 'Systems Engineer', 'AIML'),
    ('Infosys', 'Systems Engineer', 'ME'),
    ('Infosys', 'Systems Engineer', 'CE'),
    ('Infosys', 'Site Reliability Specialist', 'CSE'),
    ('Infosys', 'Site Reliability Specialist', 'ISE'),
    ('TCS', 'Assistant Systems Engineer', 'CSE'),
    ('TCS', 'Assistant Systems Engineer', 'ISE'),
    ('TCS', 'Assistant Systems Engineer', 'ECE'),
    ('TCS', 'Assistant Systems Engineer', 'ME'),
    ('TCS', 'Assistant Systems Engineer', 'CE'),
    ('Wipro', 'Project Engineer', 'CSE'),
    ('Wipro', 'Project Engineer', 'ISE'),
    ('Wipro', 'Project Engineer', 'ECE'),
    ('Wipro', 'Project Engineer', 'CE'),
    ('Flipkart', 'Frontend Developer', 'CSE'),
    ('Flipkart', 'Frontend Developer', 'ISE'),
    ('Flipkart', 'Frontend Developer', 'AIML'),
    ('Razorpay', 'Backend Developer', 'CSE'),
    ('Razorpay', 'Backend Developer', 'ISE'),
    ('Razorpay', 'Backend Developer', 'AIML'),
    ('Swiggy', 'Data Analyst', 'CSE'),
    ('Swiggy', 'Data Analyst', 'ISE'),
    ('Swiggy', 'Data Analyst', 'AIML'),
    ('Swiggy', 'Data Analyst', 'ME'),
    ('Accenture', 'Associate Software Engineer', 'CSE'),
    ('Accenture', 'Associate Software Engineer', 'ISE'),
    ('Accenture', 'Associate Software Engineer', 'ECE'),
    ('Accenture', 'Associate Software Engineer', 'ME'),
    ('Accenture', 'Associate Software Engineer', 'CE'),
    ('Zoho', 'Member Technical Staff', 'CSE'),
    ('Zoho', 'Member Technical Staff', 'ISE'),
    ('Zoho', 'QA Automation Engineer', 'CSE'),
    ('Zoho', 'QA Automation Engineer', 'ISE'),
    ('Zoho', 'QA Automation Engineer', 'ECE'),
    ('Bosch', 'Embedded Systems Engineer', 'ECE'),
    ('Bosch', 'Embedded Systems Engineer', 'CSE'),
    ('Bosch', 'CAD & Simulation Trainee', 'ME'),
    ('Bosch', 'CAD & Simulation Trainee', 'CE')
) AS v(company_name, job_title, department_code)
JOIN companies c ON c.company_name = v.company_name
JOIN job_openings j ON j.company_id = c.company_id AND j.job_title = v.job_title
JOIN departments d ON d.department_code = v.department_code
ON CONFLICT (job_id, department_id) DO NOTHING;

INSERT INTO job_required_skills (job_id, skill_id, is_mandatory)
SELECT j.job_id, sk.skill_id, v.is_mandatory
FROM (
    VALUES
    ('Google', 'Software Engineer', 'Data Structures', TRUE),
    ('Google', 'Software Engineer', 'Algorithms', TRUE),
    ('Google', 'Software Engineer', 'Python', FALSE),
    ('Google', 'ML Engineer', 'Python', TRUE),
    ('Google', 'ML Engineer', 'Machine Learning', TRUE),
    ('Google', 'ML Engineer', 'Algorithms', TRUE),
    ('Microsoft', 'Software Engineer', 'Data Structures', TRUE),
    ('Microsoft', 'Software Engineer', 'Algorithms', TRUE),
    ('Microsoft', 'Software Engineer', 'PostgreSQL', FALSE),
    ('Microsoft', 'Cloud Support Engineer', 'Docker', TRUE),
    ('Microsoft', 'Cloud Support Engineer', 'Python', FALSE),
    ('Amazon', 'SDE Intern', 'Data Structures', TRUE),
    ('Amazon', 'SDE Intern', 'Java', FALSE),
    ('Amazon', 'SDE-1', 'Data Structures', TRUE),
    ('Amazon', 'SDE-1', 'Algorithms', TRUE),
    ('Amazon', 'SDE-1', 'Java', FALSE),
    ('Infosys', 'Systems Engineer', 'Python', TRUE),
    ('Infosys', 'Systems Engineer', 'PostgreSQL', FALSE),
    ('Infosys', 'Site Reliability Specialist', 'Docker', TRUE),
    ('TCS', 'Assistant Systems Engineer', 'Java', FALSE),
    ('TCS', 'Assistant Systems Engineer', 'Communication', TRUE),
    ('Wipro', 'Project Engineer', 'Python', FALSE),
    ('Wipro', 'Project Engineer', 'Communication', TRUE),
    ('Flipkart', 'Frontend Developer', 'JavaScript', TRUE),
    ('Flipkart', 'Frontend Developer', 'React', TRUE),
    ('Flipkart', 'Frontend Developer', 'CSS', TRUE),
    ('Razorpay', 'Backend Developer', 'Node.js', TRUE),
    ('Razorpay', 'Backend Developer', 'PostgreSQL', TRUE),
    ('Razorpay', 'Backend Developer', 'Express.js', FALSE),
    ('Swiggy', 'Data Analyst', 'Python', TRUE),
    ('Swiggy', 'Data Analyst', 'PostgreSQL', TRUE),
    ('Accenture', 'Associate Software Engineer', 'JavaScript', FALSE),
    ('Accenture', 'Associate Software Engineer', 'Communication', TRUE),
    ('Zoho', 'Member Technical Staff', 'Java', TRUE),
    ('Zoho', 'Member Technical Staff', 'PostgreSQL', TRUE),
    ('Zoho', 'QA Automation Engineer', 'Python', TRUE),
    ('Zoho', 'QA Automation Engineer', 'Docker', FALSE),
    ('Bosch', 'Embedded Systems Engineer', 'Embedded C', TRUE),
    ('Bosch', 'Embedded Systems Engineer', 'C++', TRUE),
    ('Bosch', 'CAD & Simulation Trainee', 'AutoCAD', TRUE),
    ('Bosch', 'CAD & Simulation Trainee', 'Communication', FALSE)
) AS v(company_name, job_title, skill_name, is_mandatory)
JOIN companies c ON c.company_name = v.company_name
JOIN job_openings j ON j.company_id = c.company_id AND j.job_title = v.job_title
JOIN skills sk ON sk.skill_name = v.skill_name
ON CONFLICT (job_id, skill_id) DO NOTHING;

SELECT
    (SELECT COUNT(*) FROM job_eligible_departments) AS total_job_dept_links,
    (SELECT COUNT(*) FROM job_required_skills) AS total_job_skill_links;
