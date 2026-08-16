-- =============================================================
--  CORPORATE EXPENSE REIMBURSEMENT ANALYSIS — FY 2024
--  Tool: MySQL Workbench
--  Currency: Indian Rupees (INR ₹)
-- =============================================================


-- =============================================================
--  STEP 1: DATABASE & TABLE SETUP
-- =============================================================

CREATE DATABASE IF NOT EXISTS reimbursement_db;
USE reimbursement_db;

-- Main fact table
CREATE TABLE IF NOT EXISTS employee_claims (
    claim_id        VARCHAR(10)    PRIMARY KEY,
    emp_id          VARCHAR(10)    NOT NULL,
    emp_name        VARCHAR(100)   NOT NULL,
    department      VARCHAR(50)    NOT NULL,
    claim_category  VARCHAR(50)    NOT NULL,
    claim_date      DATE           NOT NULL,
    claim_amount    INT            NOT NULL,
    policy_limit    INT            NOT NULL,
    violation_flag  VARCHAR(3)     NOT NULL,   -- 'Yes' / 'No'
    status          VARCHAR(10)    NOT NULL,   -- 'Approved' / 'Rejected' / 'Pending'
    approval_date   DATE           NULL,
    manager_id      VARCHAR(10)    NOT NULL
);

-- Reference / dimension table
CREATE TABLE IF NOT EXISTS policy_limits (
    department        VARCHAR(50)  NOT NULL,
    claim_category    VARCHAR(50)  NOT NULL,
    policy_limit_inr  INT          NOT NULL,
    PRIMARY KEY (department, claim_category)
);

-- ---------------------------------------------------------------
-- LOAD DATA
-- After creating the tables, import both CSVs using:
--   Table Data Import Wizard  →  right-click the table in the
--   left panel → "Table Data Import Wizard" → browse to CSV.
--
-- OR use LOAD DATA INFILE if your MySQL allows it:
--   LOAD DATA INFILE '/path/to/employee_claims.csv'
--   INTO TABLE employee_claims
--   FIELDS TERMINATED BY ','
--   ENCLOSED BY '"'
--   LINES TERMINATED BY '\n'
--   IGNORE 1 ROWS
--   (claim_id, emp_id, emp_name, department, claim_category,
--    claim_date, claim_amount, policy_limit, violation_flag,
--    status, @approval_date, manager_id)
--   SET approval_date = NULLIF(@approval_date, 'NULL');
-- ---------------------------------------------------------------


-- =============================================================
--  STEP 2: DATA VALIDATION  (run once after import)
-- =============================================================

-- Total row count — expect 300
SELECT COUNT(*) AS total_claims FROM employee_claims;

-- Check for NULLs in key columns
SELECT
    SUM(claim_id IS NULL)       AS null_claim_id,
    SUM(emp_id IS NULL)         AS null_emp_id,
    SUM(department IS NULL)     AS null_dept,
    SUM(claim_amount IS NULL)   AS null_amount,
    SUM(status IS NULL)         AS null_status
FROM employee_claims;

-- Distinct departments — expect 6
SELECT DISTINCT department FROM employee_claims ORDER BY department;

-- Status distribution
SELECT status, COUNT(*) AS count FROM employee_claims GROUP BY status;


-- =============================================================
--  STEP 3: BUSINESS ANALYSIS QUERIES
-- =============================================================

-- ---------------------------------------------------------------
-- Q1. Total claims and total amount by department
--     Business use: Which department spends the most?
-- ---------------------------------------------------------------
SELECT
    department,
    COUNT(*)                         AS total_claims,
    SUM(claim_amount)                AS total_amount_inr,
    ROUND(AVG(claim_amount), 0)      AS avg_claim_amount,
    SUM(claim_amount) * 100.0 /
        (SELECT SUM(claim_amount) FROM employee_claims)
                                     AS pct_of_total_spend
FROM employee_claims
GROUP BY department
ORDER BY total_amount_inr DESC;


-- ---------------------------------------------------------------
-- Q2. Claim category breakdown — volume and value
--     Business use: Where exactly is money going?
-- ---------------------------------------------------------------
SELECT
    claim_category,
    COUNT(*)                     AS total_claims,
    SUM(claim_amount)            AS total_amount_inr,
    ROUND(AVG(claim_amount), 0)  AS avg_claim_amount,
    MAX(claim_amount)            AS max_single_claim
FROM employee_claims
GROUP BY claim_category
ORDER BY total_amount_inr DESC;


-- ---------------------------------------------------------------
-- Q3. Policy violation summary by department and category
--     Business use: Where is compliance breaking down?
-- ---------------------------------------------------------------
SELECT
    department,
    claim_category,
    COUNT(*)                                              AS total_claims,
    SUM(violation_flag = 'Yes')                           AS violations,
    ROUND(SUM(violation_flag = 'Yes') * 100.0
          / COUNT(*), 1)                                  AS violation_pct,
    SUM(CASE WHEN violation_flag = 'Yes'
             THEN claim_amount - policy_limit ELSE 0 END) AS excess_amount_inr
FROM employee_claims
GROUP BY department, claim_category
HAVING violations > 0
ORDER BY violation_pct DESC;


-- ---------------------------------------------------------------
-- Q4. Approval rate by department
--     Business use: Which departments face more rejections?
-- ---------------------------------------------------------------
SELECT
    department,
    COUNT(*)                                              AS total_claims,
    SUM(status = 'Approved')                              AS approved,
    SUM(status = 'Rejected')                              AS rejected,
    SUM(status = 'Pending')                               AS pending,
    ROUND(SUM(status = 'Approved') * 100.0 / COUNT(*), 1) AS approval_rate_pct,
    ROUND(SUM(status = 'Rejected') * 100.0 / COUNT(*), 1) AS rejection_rate_pct
FROM employee_claims
GROUP BY department
ORDER BY rejection_rate_pct DESC;


-- ---------------------------------------------------------------
-- Q5. Average claim processing time (days to approve/reject)
--     Business use: How fast is the finance team responding?
-- ---------------------------------------------------------------
SELECT
    department,
    ROUND(AVG(DATEDIFF(approval_date, claim_date)), 1)  AS avg_processing_days,
    MIN(DATEDIFF(approval_date, claim_date))             AS min_days,
    MAX(DATEDIFF(approval_date, claim_date))             AS max_days,
    COUNT(*)                                             AS resolved_claims
FROM employee_claims
WHERE approval_date IS NOT NULL
GROUP BY department
ORDER BY avg_processing_days DESC;


-- ---------------------------------------------------------------
-- Q6. Monthly claim trend (volume and spend)
--     Business use: Are expenses growing month over month?
-- ---------------------------------------------------------------
SELECT
    DATE_FORMAT(claim_date, '%Y-%m')  AS claim_month,
    COUNT(*)                          AS total_claims,
    SUM(claim_amount)                 AS total_amount_inr,
    SUM(violation_flag = 'Yes')       AS violations_that_month
FROM employee_claims
GROUP BY claim_month
ORDER BY claim_month;


-- ---------------------------------------------------------------
-- Q7. Top 10 employees by total claimed amount
--     Business use: Flag frequent high-value claimants for review
-- ---------------------------------------------------------------
SELECT
    emp_id,
    emp_name,
    department,
    COUNT(*)                   AS total_claims,
    SUM(claim_amount)          AS total_claimed_inr,
    SUM(violation_flag = 'Yes') AS violation_count,
    ROUND(SUM(violation_flag = 'Yes') * 100.0 / COUNT(*), 1) AS violation_pct
FROM employee_claims
GROUP BY emp_id, emp_name, department
ORDER BY total_claimed_inr DESC
LIMIT 10;


-- ---------------------------------------------------------------
-- Q8. Violation detail — claims that exceeded policy limits
--     Business use: Exact list for finance audit report
-- ---------------------------------------------------------------
SELECT
    claim_id,
    emp_name,
    department,
    claim_category,
    claim_date,
    claim_amount,
    policy_limit,
    (claim_amount - policy_limit)  AS excess_inr,
    ROUND((claim_amount - policy_limit) * 100.0
          / policy_limit, 1)       AS excess_pct,
    status
FROM employee_claims
WHERE violation_flag = 'Yes'
ORDER BY excess_inr DESC;


-- ---------------------------------------------------------------
-- Q9. Department vs policy limit comparison (join with reference table)
--     Business use: Per-category compliance view with limits visible
-- ---------------------------------------------------------------
SELECT
    ec.department,
    ec.claim_category,
    pl.policy_limit_inr,
    COUNT(*)                                              AS total_claims,
    ROUND(AVG(ec.claim_amount), 0)                        AS avg_claimed,
    ROUND(AVG(ec.claim_amount) * 100.0
          / pl.policy_limit_inr, 1)                       AS avg_utilisation_pct,
    SUM(ec.violation_flag = 'Yes')                        AS violations
FROM employee_claims ec
JOIN policy_limits pl
    ON ec.department = pl.department
    AND ec.claim_category = pl.claim_category
GROUP BY ec.department, ec.claim_category, pl.policy_limit_inr
ORDER BY avg_utilisation_pct DESC;


-- ---------------------------------------------------------------
-- Q10. Pending claims older than 7 days  (actionable list)
--      Business use: Escalation report for delayed approvals
-- ---------------------------------------------------------------
SELECT
    claim_id,
    emp_name,
    department,
    claim_category,
    claim_date,
    claim_amount,
    DATEDIFF('2024-12-31', claim_date)  AS days_pending,
    manager_id
FROM employee_claims
WHERE status = 'Pending'
  AND DATEDIFF('2024-12-31', claim_date) > 7
ORDER BY days_pending DESC;


-- =============================================================
--  STEP 4: VIEWS FOR POWER BI  (create these, then connect)
-- =============================================================

-- View 1: Department summary (main KPI source)
CREATE OR REPLACE VIEW vw_dept_summary AS
SELECT
    department,
    COUNT(*)                                               AS total_claims,
    SUM(claim_amount)                                      AS total_spend,
    ROUND(AVG(claim_amount), 0)                            AS avg_claim,
    SUM(violation_flag = 'Yes')                            AS violations,
    ROUND(SUM(violation_flag = 'Yes') * 100.0
          / COUNT(*), 1)                                   AS violation_rate,
    ROUND(SUM(status = 'Approved') * 100.0
          / COUNT(*), 1)                                   AS approval_rate,
    ROUND(AVG(CASE WHEN approval_date IS NOT NULL
                   THEN DATEDIFF(approval_date, claim_date)
              END), 1)                                     AS avg_processing_days
FROM employee_claims
GROUP BY department;

-- View 2: Monthly trend
CREATE OR REPLACE VIEW vw_monthly_trend AS
SELECT
    DATE_FORMAT(claim_date, '%Y-%m')  AS claim_month,
    department,
    COUNT(*)                          AS claims,
    SUM(claim_amount)                 AS spend,
    SUM(violation_flag = 'Yes')       AS violations
FROM employee_claims
GROUP BY claim_month, department;

-- View 3: Violation detail (for Power BI drill-through table)
CREATE OR REPLACE VIEW vw_violations AS
SELECT
    claim_id, emp_name, department, claim_category,
    claim_date, claim_amount, policy_limit,
    (claim_amount - policy_limit)   AS excess_amount,
    status, manager_id
FROM employee_claims
WHERE violation_flag = 'Yes';


-- =============================================================
--  END OF SCRIPT
-- =============================================================
