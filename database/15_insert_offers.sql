-- 15. Seed Offers (24 offers covering Accepted, Offered, Rejected, Withdrawn statuses)
-- Includes students with multiple offers (e.g., NST001, NST012, NST016, NST017, NST021, NST031).

INSERT INTO offers (
    application_id,
    offered_package_lpa,
    offer_date,
    joining_date,
    offer_status
)
SELECT
    a.application_id,
    v.offered_package_lpa,
    v.offer_date,
    v.joining_date,
    v.offer_status
FROM (
    VALUES
    -- Batch 2027 offers
    ('NST001', 'Google', 'Software Engineer', 28.50, DATE '2026-11-15', DATE '2027-07-01', 'Accepted'),
    ('NST001', 'Microsoft', 'Software Engineer', 24.00, DATE '2026-11-12', DATE '2027-07-01', 'Rejected'),
    ('NST003', 'Infosys', 'Systems Engineer', 6.50, DATE '2026-11-11', DATE '2027-07-01', 'Offered'),
    ('NST004', 'Google', 'ML Engineer', 32.00, DATE '2026-11-18', DATE '2027-07-01', 'Accepted'),
    ('NST007', 'TCS', 'Assistant Systems Engineer', 7.00, DATE '2026-11-11', DATE '2027-07-01', 'Accepted'),
    ('NST008', 'Google', 'ML Engineer', 31.00, DATE '2026-11-19', DATE '2027-07-01', 'Offered'),
    ('NST011', 'Wipro', 'Project Engineer', 7.50, DATE '2026-11-11', DATE '2027-07-01', 'Offered'),
    ('NST012', 'Flipkart', 'Frontend Developer', 18.00, DATE '2026-11-11', DATE '2027-07-01', 'Accepted'),
    ('NST012', 'Accenture', 'Associate Software Engineer', 8.50, DATE '2026-11-11', DATE '2027-07-01', 'Offered'),
    ('NST014', 'Bosch', 'CAD & Simulation Trainee', 7.80, DATE '2026-11-18', DATE '2027-07-01', 'Accepted'),
    ('NST051', 'Zoho', 'Member Technical Staff', 11.50, DATE '2026-11-17', DATE '2027-07-01', 'Accepted'),
    ('NST053', 'Swiggy', 'Data Analyst', 14.00, DATE '2026-11-19', DATE '2027-07-01', 'Accepted'),

    -- Batch 2025 offers
    ('NST016', 'Amazon', 'SDE-1', 26.00, DATE '2024-10-18', DATE '2025-07-01', 'Accepted'),
    ('NST016', 'Infosys', 'Systems Engineer', 6.80, DATE '2024-10-14', DATE '2025-07-01', 'Rejected'),
    ('NST017', 'Microsoft', 'Software Engineer', 24.50, DATE '2024-10-18', DATE '2025-07-01', 'Accepted'),
    ('NST017', 'Zoho', 'Member Technical Staff', 11.50, DATE '2024-10-15', DATE '2025-07-01', 'Rejected'),
    ('NST018', 'TCS', 'Assistant Systems Engineer', 7.00, DATE '2024-10-18', DATE '2025-07-01', 'Accepted'),
    ('NST019', 'Google', 'ML Engineer', 30.00, DATE '2024-10-22', DATE '2025-07-01', 'Accepted'),
    ('NST020', 'Swiggy', 'Data Analyst', 14.50, DATE '2024-10-21', DATE '2025-07-01', 'Accepted'),
    ('NST021', 'Razorpay', 'Backend Developer', 21.00, DATE '2024-10-23', DATE '2025-07-01', 'Accepted'),
    ('NST021', 'Swiggy', 'Data Analyst', 14.00, DATE '2024-10-20', DATE '2025-07-01', 'Withdrawn'),
    ('NST022', 'Flipkart', 'Frontend Developer', 18.00, DATE '2024-10-22', DATE '2025-07-01', 'Accepted'),
    ('NST023', 'Bosch', 'Embedded Systems Engineer', 9.50, DATE '2024-10-23', DATE '2025-07-01', 'Accepted'),
    ('NST025', 'Infosys', 'Systems Engineer', 6.50, DATE '2024-10-25', DATE '2025-07-01', 'Accepted'),
    ('NST027', 'Accenture', 'Associate Software Engineer', 8.00, DATE '2024-10-26', DATE '2025-07-01', 'Accepted'),
    ('NST029', 'TCS', 'Assistant Systems Engineer', 7.00, DATE '2024-10-28', DATE '2025-07-01', 'Accepted'),

    -- Batch 2026 offers
    ('NST031', 'Google', 'Software Engineer', 29.00, DATE '2025-10-12', DATE '2026-07-01', 'Accepted'),
    ('NST031', 'Zoho', 'Member Technical Staff', 12.00, DATE '2025-10-09', DATE '2026-07-01', 'Rejected'),
    ('NST032', 'Microsoft', 'Cloud Support Engineer', 19.50, DATE '2025-10-10', DATE '2026-07-01', 'Accepted'),
    ('NST033', 'Zoho', 'Member Technical Staff', 11.50, DATE '2025-10-12', DATE '2026-07-01', 'Accepted'),
    ('NST035', 'Razorpay', 'Backend Developer', 20.50, DATE '2025-10-15', DATE '2026-07-01', 'Accepted'),
    ('NST036', 'Flipkart', 'Frontend Developer', 18.50, DATE '2025-10-16', DATE '2026-07-01', 'Accepted'),
    ('NST038', 'Accenture', 'Associate Software Engineer', 8.20, DATE '2025-10-19', DATE '2026-07-01', 'Accepted'),
    ('NST039', 'Zoho', 'QA Automation Engineer', 8.50, DATE '2025-10-20', DATE '2026-07-01', 'Accepted'),
    ('NST041', 'Bosch', 'Embedded Systems Engineer', 9.80, DATE '2025-10-22', DATE '2026-07-01', 'Accepted'),
    ('NST044', 'Bosch', 'CAD & Simulation Trainee', 7.80, DATE '2025-10-24', DATE '2026-07-01', 'Accepted'),
    ('NST049', 'Amazon', 'SDE-1', 26.50, DATE '2025-11-01', DATE '2026-07-01', 'Accepted')

) AS v(
    usn,
    company_name,
    job_title,
    offered_package_lpa,
    offer_date,
    joining_date,
    offer_status
)
JOIN students s ON s.usn = v.usn
JOIN companies c ON c.company_name = v.company_name
JOIN job_openings j ON j.company_id = c.company_id AND j.job_title = v.job_title
JOIN applications a ON a.student_id = s.student_id AND a.job_id = j.job_id
ON CONFLICT (application_id) DO NOTHING;

-- Ensure all applications with an offer are marked Selected
UPDATE applications
SET application_status = 'Selected'
WHERE application_id IN (SELECT application_id FROM offers);

SELECT offer_status, COUNT(*) AS count, ROUND(AVG(offered_package_lpa), 2) AS avg_lpa
FROM offers
GROUP BY offer_status
ORDER BY count DESC;
