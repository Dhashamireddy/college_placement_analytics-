-- 03. Companies Table
-- Stores recruiting partner companies and organization metadata.

CREATE TABLE IF NOT EXISTS companies (
    company_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_name VARCHAR(150) NOT NULL UNIQUE,
    industry VARCHAR(100) NOT NULL,
    company_website VARCHAR(255),
    location VARCHAR(150) NOT NULL,
    company_size VARCHAR(50)
        CHECK (company_size IS NULL OR company_size IN ('Startup', 'Mid-size', 'Large', 'Enterprise')),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
