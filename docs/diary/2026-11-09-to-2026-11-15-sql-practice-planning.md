# SQL Practice Planning Record — W29

**Period:** 2026-11-09 → 2026-11-15  
**Focus:** Preparing a structured PostgreSQL practice sequence  
**Status:** Practice material prepared; query completion not yet verified

## 1. Context

The previous week's learning record identified a key gap: the learner could execute simple SQL examples but still needed practice translating a task description into a query independently.

The next step was to organize exercises by increasing complexity rather than jumping directly into advanced analytical SQL.

## 2. Confirmed activity on 2026-11-15

The learner requested additional PostgreSQL exercises for continued practice.

A supplementary set of 20 exercises was prepared and numbered Challenge 13–32. The set was divided into three modules:

### Module 03 — Advanced filtering (Challenges 13–20)

- `AND` and `OR`;
- `IN`;
- `LIKE` / `ILIKE`;
- `IS NULL`;
- date and time filtering with PostgreSQL functions and intervals.

### Module 04 — Joins and aggregation (Challenges 21–26)

- `INNER JOIN` and `LEFT JOIN`;
- `COUNT`;
- `GROUP BY`;
- `HAVING`;
- aggregation across users and posts.

### Module 05 — CTEs, subqueries, and window functions (Challenges 27–32)

- common table expressions;
- subqueries;
- `ROW_NUMBER`;
- `DENSE_RANK`;
- monthly aggregation;
- running totals and percentage calculations.

The exercise set uses the existing `users` and `posts` relationship in the FastAPI User Management database.

## 3. What this record does and does not claim

**Confirmed:** A structured set of 20 additional PostgreSQL exercise prompts was prepared on 2026-11-15.

**Not confirmed:** The learner has not yet provided query solutions, execution output, or test results for Challenges 13–32. The exercises must therefore be treated as prepared learning material, not completed practice.

No daily study hours or day-by-day coding activities are claimed for 2026-11-09 to 2026-11-15 because they are not supported by the available record.

## 4. Recommended next session

Start with Challenge 13 rather than attempting all 20 exercises at once.

For each challenge:

1. Identify the table and requested columns.
2. Write the filtering or aggregation logic in plain language.
3. Draft the SQL query without copying a solution.
4. Run it against PostgreSQL.
5. Check the output and explain the query.
6. Save the final query and any debugging notes.

## 5. Learning objective

The immediate objective is to become comfortable with basic filtering and sorting, then build toward joins and aggregation. CTEs and window functions should be attempted after the learner can reliably write and explain the simpler queries.

The next weekly report should distinguish between exercises that were prepared, attempted, successfully executed, and independently understood.
