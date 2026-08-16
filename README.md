 # Corporate Expense Reimbursement Analysis — FY 2024

## Project Overview
A SQL + Power BI project analyzing 300 employee reimbursement 
claims across 6 departments of a mid-sized Indian IT company 
for Financial Year 2024.

**Domain:** Finance — Internal Operations  
**Tools:** MySQL Workbench | Microsoft Power BI Desktop  
**Dataset:** 300 claims | 6 Departments | 5 Expense Categories  
**Currency:** Indian Rupees (₹ INR)  

---

## Business Problem
The Finance team needed visibility into:
- Which departments are overspending on reimbursements
- Where policy violations are occurring
- How efficiently claims are being approved
- Which employees need compliance training

---

## Dataset Description

### employee_claims.csv (300 rows)
| Column | Description |
|---|---|
| claim_id | Unique claim identifier |
| emp_id | Employee ID |
| emp_name | Employee name |
| department | Department name |
| claim_category | Travel / Meals / Accommodation / Office Supplies / Training |
| claim_date | Date claim was submitted |
| claim_amount | Amount claimed in ₹ |
| policy_limit | Maximum allowed amount for that category |
| violation_flag | Yes if claim exceeds policy limit |
| status | Approved / Rejected / Pending |
| approval_date | Date of approval or rejection |
| manager_id | Approving manager ID |

### policy_limits.csv (30 rows)
| Column | Description |
|---|---|
| department | Department name |
| claim_category | Expense category |
| policy_limit_inr | Maximum allowed claim amount in ₹ |

---

## SQL Analysis — 10 Business Queries

| Query | Business Question |
|---|---|
| Q1 | Which department spends the most? |
| Q2 | Which expense category has highest value? |
| Q3 | Where are policy violations occurring? |
| Q4 | Which department has lowest approval rate? |
| Q5 | How long does claim approval take? |
| Q6 | Is spend growing month over month? |
| Q7 | Which employees are highest risk? |
| Q8 | Full violation audit list |
| Q9 | Department vs policy limit utilisation |
| Q10 | Pending claims older than 7 days |

---

## Key Business Insights

- **Operations** consumed 33% of total reimbursement budget 
  with 117 claims
- **Finance Travel** had the highest violation rate at 50% — 
  4 out of 8 claims exceeded policy limit
- **HR Travel** caused the highest financial damage with 
  ₹18,520 in excess claims
- **Sales** had the slowest average approval time at 7.2 days
- **June 2024** was the worst month with 12 policy violations
- **Sales Training** exceeded 108.5% average policy utilisation

---

## Power BI Dashboard

### Page 1 — Executive Summary
- KPI Cards: Total Claims | Total Spend | Violation Rate % | 
  Avg Approval Days
- Bar Chart: Department vs Total Spend
- Donut Chart: Claims by Category
- Slicer: Department filter

### Page 2 — Violations & Monthly Trends
- Line Chart: Monthly spend trend by department
- Bar Chart: Violation rate by department
- Table: Policy violation detail with excess amounts
- Slicer: Claim category filter

---

## Dashboard Screenshots

### Page 1 — Executive Summary
![Page 1](screenshots/page1_executive_summary.png)

### Page 2 — Violations & Monthly Trends
![Page 2](screenshots/page2_violations_trends.png)

---

## How to Run This Project

### SQL Setup
1. Open MySQL Workbench
2. Run `sql/reimbursement_analysis.sql`
3. Import `dataset/employee_claims.csv` into `employee_claims` table
4. Import `dataset/policy_limits.csv` into `policy_limits` table
5. Run all queries in STEP 3 section

### Power BI Setup
1. Install MySQL Connector/NET
2. Open `powerbi/reimbursement_dashboard.pbix`
3. Update data source to your local MySQL credentials
4. Refresh data

---

## Skills Demonstrated
- MySQL database design with composite primary keys
- SQL aggregations, JOINs, CASE WHEN, DATEDIFF, DATE_FORMAT
- SQL Views for Power BI consumption
- Power BI data modeling and visualization
- Business insight generation from data

---

*Dataset is simulated to mirror real corporate reimbursement 
processes. Schema and business logic are based on actual 
operational finance workflows.*
