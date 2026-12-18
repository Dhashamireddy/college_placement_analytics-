-- 13. Seed Applications (76 applications across 54 students and 17 job openings)
-- Edge cases included:
--   - Students NST055..NST060 have 0 applications
--   - Job opening 'Site Reliability Specialist' at Infosys has 0 applications
--   - Statuses cover Applied, Shortlisted, Rejected, Selected, Withdrawn

INSERT INTO applications (
    student_id,
    job_id,
    application_date,
    application_status
)
SELECT
    s.student_id,
    j.job_id,
    v.application_date,
    v.application_status
FROM (
    VALUES
    -- Batch 2027 applications (original + expanded)
    ('NST001', 'Google', 'Software Engineer', DATE '2026-11-01', 'Selected'),
    ('NST002', 'Google', 'Software Engineer', DATE '2026-11-02', 'Applied'),
    ('NST004', 'Google', 'Software Engineer', DATE '2026-11-03', 'Shortlisted'),
    ('NST001', 'Microsoft', 'Software Engineer', DATE '2026-11-04', 'Selected'),
    ('NST003', 'Microsoft', 'Software Engineer', DATE '2026-11-04', 'Rejected'),
    ('NST008', 'Microsoft', 'Software Engineer', DATE '2026-11-05', 'Shortlisted'),
    ('NST002', 'Amazon', 'SDE Intern', DATE '2026-11-05', 'Shortlisted'),
    ('NST005', 'Amazon', 'SDE Intern', DATE '2026-11-06', 'Applied'),
    ('NST009', 'Amazon', 'SDE Intern', DATE '2026-11-06', 'Withdrawn'),
    ('NST003', 'Infosys', 'Systems Engineer', DATE '2026-11-07', 'Selected'),
    ('NST006', 'Infosys', 'Systems Engineer', DATE '2026-11-07', 'Applied'),
    ('NST010', 'Infosys', 'Systems Engineer', DATE '2026-11-08', 'Rejected'),
    ('NST005', 'TCS', 'Assistant Systems Engineer', DATE '2026-11-08', 'Applied'),
    ('NST007', 'TCS', 'Assistant Systems Engineer', DATE '2026-11-09', 'Selected'),
    ('NST006', 'Wipro', 'Project Engineer', DATE '2026-11-09', 'Applied'),
    ('NST011', 'Wipro', 'Project Engineer', DATE '2026-11-10', 'Selected'),
    ('NST008', 'Flipkart', 'Frontend Developer', DATE '2026-11-10', 'Shortlisted'),
    ('NST012', 'Flipkart', 'Frontend Developer', DATE '2026-11-10', 'Selected'),
    ('NST009', 'Razorpay', 'Backend Developer', DATE '2026-11-11', 'Applied'),
    ('NST013', 'Razorpay', 'Backend Developer', DATE '2026-11-11', 'Rejected'),
    ('NST011', 'Swiggy', 'Data Analyst', DATE '2026-11-11', 'Applied'),
    ('NST014', 'Swiggy', 'Data Analyst', DATE '2026-11-11', 'Applied'),
    ('NST012', 'Accenture', 'Associate Software Engineer', DATE '2026-11-11', 'Selected'),
    ('NST015', 'Accenture', 'Associate Software Engineer', DATE '2026-11-11', 'Applied'),
    ('NST004', 'Google', 'ML Engineer', DATE '2026-11-12', 'Selected'),
    ('NST008', 'Google', 'ML Engineer', DATE '2026-11-12', 'Selected'),
    ('NST051', 'Zoho', 'Member Technical Staff', DATE '2026-11-12', 'Selected'),
    ('NST052', 'Zoho', 'QA Automation Engineer', DATE '2026-11-13', 'Shortlisted'),
    ('NST053', 'Swiggy', 'Data Analyst', DATE '2026-11-13', 'Selected'),
    ('NST054', 'Bosch', 'Embedded Systems Engineer', DATE '2026-11-13', 'Shortlisted'),
    ('NST014', 'Bosch', 'CAD & Simulation Trainee', DATE '2026-11-14', 'Selected'),
    ('NST015', 'Bosch', 'CAD & Simulation Trainee', DATE '2026-11-14', 'Rejected'),

    -- Batch 2025 applications
    ('NST016', 'Amazon', 'SDE-1', DATE '2024-10-05', 'Selected'),
    ('NST016', 'Infosys', 'Systems Engineer', DATE '2024-10-06', 'Selected'),
    ('NST017', 'Microsoft', 'Software Engineer', DATE '2024-10-07', 'Selected'),
    ('NST017', 'Zoho', 'Member Technical Staff', DATE '2024-10-08', 'Selected'),
    ('NST018', 'TCS', 'Assistant Systems Engineer', DATE '2024-10-10', 'Selected'),
    ('NST018', 'Wipro', 'Project Engineer', DATE '2024-10-11', 'Rejected'),
    ('NST019', 'Google', 'ML Engineer', DATE '2024-10-12', 'Selected'),
    ('NST020', 'Swiggy', 'Data Analyst', DATE '2024-10-14', 'Selected'),
    ('NST021', 'Razorpay', 'Backend Developer', DATE '2024-10-15', 'Selected'),
    ('NST021', 'Swiggy', 'Data Analyst', DATE '2024-10-16', 'Selected'),
    ('NST022', 'Flipkart', 'Frontend Developer', DATE '2024-10-17', 'Selected'),
    ('NST023', 'Bosch', 'Embedded Systems Engineer', DATE '2024-10-18', 'Selected'),
    ('NST024', 'Accenture', 'Associate Software Engineer', DATE '2024-10-19', 'Rejected'),
    ('NST025', 'Infosys', 'Systems Engineer', DATE '2024-10-20', 'Selected'),
    ('NST026', 'Bosch', 'CAD & Simulation Trainee', DATE '2024-10-21', 'Rejected'),
    ('NST027', 'Accenture', 'Associate Software Engineer', DATE '2024-10-22', 'Selected'),
    ('NST028', 'Accenture', 'Associate Software Engineer', DATE '2024-10-23', 'Rejected'),
    ('NST029', 'TCS', 'Assistant Systems Engineer', DATE '2024-10-24', 'Selected'),
    ('NST030', 'Wipro', 'Project Engineer', DATE '2024-10-25', 'Withdrawn'),

    -- Batch 2026 applications
    ('NST031', 'Google', 'Software Engineer', DATE '2025-10-02', 'Selected'),
    ('NST031', 'Zoho', 'Member Technical Staff', DATE '2025-10-03', 'Selected'),
    ('NST032', 'Microsoft', 'Cloud Support Engineer', DATE '2025-10-04', 'Selected'),
    ('NST033', 'Amazon', 'SDE-1', DATE '2025-10-05', 'Rejected'),
    ('NST033', 'Zoho', 'Member Technical Staff', DATE '2025-10-06', 'Selected'),
    ('NST034', 'TCS', 'Assistant Systems Engineer', DATE '2025-10-07', 'Rejected'),
    ('NST035', 'Google', 'ML Engineer', DATE '2025-10-08', 'Shortlisted'),
    ('NST035', 'Razorpay', 'Backend Developer', DATE '2025-10-09', 'Selected'),
    ('NST036', 'Flipkart', 'Frontend Developer', DATE '2025-10-10', 'Selected'),
    ('NST037', 'Infosys', 'Systems Engineer', DATE '2025-10-11', 'Shortlisted'),
    ('NST038', 'Microsoft', 'Cloud Support Engineer', DATE '2025-10-12', 'Rejected'),
    ('NST038', 'Accenture', 'Associate Software Engineer', DATE '2025-10-13', 'Selected'),
    ('NST039', 'Zoho', 'QA Automation Engineer', DATE '2025-10-14', 'Selected'),
    ('NST040', 'Wipro', 'Project Engineer', DATE '2025-10-15', 'Rejected'),
    ('NST041', 'Bosch', 'Embedded Systems Engineer', DATE '2025-10-16', 'Selected'),
    ('NST042', 'TCS', 'Assistant Systems Engineer', DATE '2025-10-17', 'Applied'),
    ('NST043', 'Infosys', 'Systems Engineer', DATE '2025-10-18', 'Rejected'),
    ('NST044', 'Bosch', 'CAD & Simulation Trainee', DATE '2025-10-19', 'Selected'),
    ('NST045', 'Accenture', 'Associate Software Engineer', DATE '2025-10-20', 'Shortlisted'),
    ('NST046', 'TCS', 'Assistant Systems Engineer', DATE '2025-10-21', 'Rejected'),
    ('NST047', 'Wipro', 'Project Engineer', DATE '2025-10-22', 'Applied'),
    ('NST048', 'Infosys', 'Systems Engineer', DATE '2025-10-23', 'Withdrawn'),
    ('NST049', 'Amazon', 'SDE-1', DATE '2025-10-24', 'Selected'),
    ('NST049', 'Flipkart', 'Frontend Developer', DATE '2025-10-25', 'Shortlisted'),
    ('NST050', 'Swiggy', 'Data Analyst', DATE '2025-10-26', 'Rejected')

) AS v(usn, company_name, job_title, application_date, application_status)
JOIN students s ON s.usn = v.usn
JOIN companies c ON c.company_name = v.company_name
JOIN job_openings j ON j.company_id = c.company_id AND j.job_title = v.job_title
ON CONFLICT (student_id, job_id) DO NOTHING;

SELECT application_status, COUNT(*) AS count
FROM applications
GROUP BY application_status
ORDER BY count DESC;
