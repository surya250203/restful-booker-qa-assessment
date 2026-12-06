# restful-booker-qa-assessment

# Restful-Booker QA Engineering Assessment

**Walkthrough Video (≤ 3 mins):** [Watch Walkthrough Video](https://drive.google.com/drive/folders/1SbT9TwPGe36DrgGrhYD4fFE0LYD765-t?usp=sharing)

## Repository Index
| Deliverable | Path / Link | Description |
| :--- | :--- | :--- |
| **Assessment Report** | [`report/report.pdf`](./report/report.pdf) | Written findings covering Parts 1, 2, 4, 6, and 7 (with inline defect and execution screenshots) |
| **Test Cases** | [`test-cases/test-cases.xlsx`](./test-cases/test-cases.xlsx) | 35 structured test cases across UI, UX, Functional, Negative/Edge, Integration, and Non-Functional layers (Part 3) |
| **API Collection** | [`api/collection.json`](./api/collection.json) | Chained Postman API lifecycle and negative tests with sanitized [`api/environment.json`](./api/environment.json) (Part 4) |
| **SQL Verification** | [`sql/queries.sql`](./sql/queries.sql) | SQL data integrity, double-booking, date validation, and ledger audit queries (Part 5) |
| **Evidence** | [`evidence/`](./evidence/) | Supporting screenshots (additional visual evidence and query outputs are embedded inline in `report/report.pdf`) |
| **Automation (Bonus)** | [`automation/`](./automation/) | Playwright end-to-end UI and API automation suite with dedicated [`automation/README.md`](./automation/README.md) |
| **Walkthrough Video** | [Google Drive Video](https://drive.google.com/drive/folders/1SbT9TwPGe36DrgGrhYD4fFE0LYD765-t?usp=sharing) | Live chained API execution and bug reproduction walkthrough (≤ 3 minutes) |

## Scope & Test Environment
- **Scope:** End-to-end exploratory, UI/UX, functional, REST API lifecycle, boundary/negative validation, and database integrity verification of the Restful-Booker hotel reservation platform.
- **Target Applications:** Web UI (`https://automationintesting.online`) and REST API (`https://restful-booker.herokuapp.com`)
- **Test Environment:** Windows 11, Google Chrome / Microsoft Edge, Postman, Playwright (Node.js), SQL verification scripts.

## AI Tools Disclosure
Used Gemini to brainstorm edge-case test scenarios, structure report sections, and review Playwright and Postman script syntax. All test cases, SQL queries, API assertions, and bug reproduction steps were executed manually and verified live against the Restful-Booker UI and API endpoints before inclusion.
