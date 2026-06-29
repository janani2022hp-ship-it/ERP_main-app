CREATE TABLE IF NOT EXISTS franchise_branches (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    branch_code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    manager_name VARCHAR(120),
    city VARCHAR(100),
    status VARCHAR(40) DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS franchise_revenue_shares (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    branch_id UUID NOT NULL REFERENCES franchise_branches(id) ON DELETE CASCADE,
    revenue_month DATE NOT NULL,
    gross_revenue NUMERIC(12, 2) NOT NULL DEFAULT 0,
    franchise_share_percent NUMERIC(5, 2) NOT NULL DEFAULT 28,
    franchise_share_amount NUMERIC(12, 2) NOT NULL DEFAULT 0,
    head_office_share_amount NUMERIC(12, 2) NOT NULL DEFAULT 0,
    settlement_status VARCHAR(40) DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS franchise_curriculum_status (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    branch_id UUID NOT NULL REFERENCES franchise_branches(id) ON DELETE CASCADE,
    curriculum_name VARCHAR(150) NOT NULL,
    completion_percent INT NOT NULL DEFAULT 0,
    standardized BOOLEAN DEFAULT TRUE,
    last_audit_date DATE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS franchise_trainer_certifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    branch_id UUID NOT NULL REFERENCES franchise_branches(id) ON DELETE CASCADE,
    trainer_name VARCHAR(120) NOT NULL,
    certification_name VARCHAR(150) NOT NULL,
    certified BOOLEAN DEFAULT FALSE,
    issued_on DATE,
    expires_on DATE,
    created_at TIMESTAMP DEFAULT NOW()
);

INSERT INTO franchise_branches (branch_code, name, manager_name, city, status)
VALUES
    ('CHN-ADY', 'Chennai Adyar', 'Priya Raman', 'Chennai', 'Active'),
    ('CBE-RSP', 'Coimbatore RS Puram', 'Arun Kumar', 'Coimbatore', 'Active'),
    ('MDU-KKN', 'Madurai KK Nagar', 'Nivetha S', 'Madurai', 'Active')
ON CONFLICT (branch_code) DO NOTHING;

INSERT INTO franchise_revenue_shares (
    branch_id,
    revenue_month,
    gross_revenue,
    franchise_share_percent,
    franchise_share_amount,
    head_office_share_amount,
    settlement_status
)
SELECT
    id,
    DATE '2026-06-01',
    CASE branch_code
        WHEN 'CHN-ADY' THEN 420000
        WHEN 'CBE-RSP' THEN 336000
        ELSE 214000
    END,
    28,
    CASE branch_code
        WHEN 'CHN-ADY' THEN 117600
        WHEN 'CBE-RSP' THEN 94080
        ELSE 59920
    END,
    CASE branch_code
        WHEN 'CHN-ADY' THEN 302400
        WHEN 'CBE-RSP' THEN 241920
        ELSE 154080
    END,
    'Pending'
FROM franchise_branches
WHERE branch_code IN ('CHN-ADY', 'CBE-RSP', 'MDU-KKN');

INSERT INTO franchise_curriculum_status (
    branch_id,
    curriculum_name,
    completion_percent,
    standardized,
    last_audit_date
)
SELECT
    id,
    'Robotics Foundation Track',
    CASE branch_code
        WHEN 'CHN-ADY' THEN 94
        WHEN 'CBE-RSP' THEN 89
        ELSE 81
    END,
    TRUE,
    DATE '2026-06-10'
FROM franchise_branches
WHERE branch_code IN ('CHN-ADY', 'CBE-RSP', 'MDU-KKN');

INSERT INTO franchise_trainer_certifications (
    branch_id,
    trainer_name,
    certification_name,
    certified,
    issued_on,
    expires_on
)
SELECT id, manager_name, 'Robotics Trainer Certification', TRUE, DATE '2026-01-01', DATE '2027-01-01'
FROM franchise_branches
WHERE branch_code IN ('CHN-ADY', 'CBE-RSP', 'MDU-KKN');

SELECT
    b.name AS branch,
    b.manager_name,
    r.gross_revenue,
    r.franchise_share_amount,
    c.completion_percent AS curriculum_completion,
    COUNT(t.id) FILTER (WHERE t.certified = TRUE) AS certified_trainers,
    RANK() OVER (
        ORDER BY
            r.gross_revenue DESC,
            c.completion_percent DESC,
            COUNT(t.id) FILTER (WHERE t.certified = TRUE) DESC
    ) AS leaderboard_rank
FROM franchise_branches b
LEFT JOIN franchise_revenue_shares r ON r.branch_id = b.id
LEFT JOIN franchise_curriculum_status c ON c.branch_id = b.id
LEFT JOIN franchise_trainer_certifications t ON t.branch_id = b.id
GROUP BY b.name, b.manager_name, r.gross_revenue, r.franchise_share_amount, c.completion_percent
ORDER BY leaderboard_rank;
