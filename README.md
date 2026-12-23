# 🗄️ Databases 1 — Course Materials

<p align="center">
  <img alt="University: ELTE" src="https://img.shields.io/badge/University-ELTE-1F4E79?style=for-the-badge">
  <img alt="Program: BSc Computer Science" src="https://img.shields.io/badge/Program-BSc%20Computer%20Science-1F4E79?style=for-the-badge">
  <img alt="Semester: 4" src="https://img.shields.io/badge/Semester-4-6A1B9A?style=for-the-badge">
  <img alt="Summaries: 16" src="https://img.shields.io/badge/Summaries-16-B26A00?style=for-the-badge">
  <img alt="Status: Completed" src="https://img.shields.io/badge/Status-Completed-2E7D32?style=for-the-badge">
</p>

<p align="center">
  <img alt="SQL" src="https://img.shields.io/badge/SQL-336791?style=for-the-badge">
  <img alt="Oracle" src="https://img.shields.io/badge/Oracle-C74634?style=for-the-badge">
  <img alt="PL/SQL" src="https://img.shields.io/badge/PL%2FSQL-C74634?style=for-the-badge">
</p>

> **Lecture summaries, practice summaries and exam practice for the course Databases 1, sorted class by class.** Made for students who take this course now, prepare for the exam, or want to learn the topic on their own.

---

## 📖 Table of Contents

- [📚 About the Course](#-about-the-course)
- [🧠 Topics Covered](#-topics-covered)
- [📅 Class by Class](#-class-by-class)
- [📂 Repository Structure](#-repository-structure)
- [🚀 Getting Started](#-getting-started)
- [🔗 External Resources](#-external-resources)
- [📜 Disclaimer](#-disclaimer)
- [🌟 Star This Repo](#-star-this-repo)

---

## 📚 About the Course

| Detail | Info |
|---|---|
| **🏫 University** | Eötvös Loránd University (ELTE), Budapest |
| **🎓 Program** | BSc Computer Science |
| **📆 Semester** | 4 |
| **📘 Lectures** | 6 summaries (PDF and Markdown) |
| **📝 Practices** | 10 summaries (PDF and Markdown) |
| **🧾 Exams** | 16 files in [`exams/`](exams) |
| **🧰 Tools** | SQL, Oracle, PL/SQL |

Semester 4 introduction to relational databases. It covers the relational model and relational algebra, SQL queries, functions, aggregation, joins and subqueries, data modification and transactions, PL/SQL procedures and cursors, recursive queries and Datalog, functional dependencies and normal forms, and the entity-relationship model.

🎯 In this course we learned to design a database, ask it questions in SQL and write small programs in PL/SQL.

---

## 🧠 Topics Covered

- **Relational model** — tables, keys and relational algebra
- **SQL queries** — joins, subqueries, grouping and functions
- **Changing data** — INSERT, UPDATE, DELETE and transactions
- **PL/SQL** — functions, procedures, cursors and exceptions
- **Recursion** — Datalog, recursive WITH and CONNECT BY
- **Database design** — functional dependencies and normal forms
- **Entity-relationship model** — from an idea to tables

---

## 📅 Class by Class

The number of a class is also the number at the start of the file names, so every file with `01-` belongs to class 1. A missing number means that there is no summary for this class.

| Class | Lecture | Practice |
|:---:|---|---|
| **01** | [Relational Model and Relational Algebra](<lectures/01-relational-model-and-algebra.pdf>) | [Basic SQL Queries on One Table](<practices/01-basic-sql-queries.pdf>) |
| **02** | [SQL SELECT Queries](<lectures/02-sql-select.pdf>) | [Relational Algebra and SQL with Self-Joins](<practices/02-relational-algebra-and-self-joins.pdf>) |
| **03** | – | [Built-in SQL Functions and Range Joins](<practices/03-sql-functions-and-range-joins.pdf>) |
| **04** | [Database Modifications and Transactions](<lectures/04-modifications-and-transactions.pdf>) | [Aggregation and Grouping](<practices/04-aggregation-and-grouping.pdf>) |
| **05** | – | [Extended Relational Algebra, Joins and Subqueries](<practices/05-extended-algebra-joins-and-subqueries.pdf>) |
| **06** | – | [Modifying Data: DELETE, INSERT, UPDATE](<practices/06-insert-update-delete.pdf>) |
| **08** | – | [Introduction to PL/SQL Functions and Procedures](<practices/08-plsql-functions-and-procedures.pdf>) |
| **09** | [Datalog, Logical Rules and Recursion](<lectures/09-datalog-and-recursion.pdf>) | [PL/SQL with Queries, Cursors and Associative Arrays](<practices/09-plsql-cursors-and-arrays.pdf>) |
| **10** | – | [PL/SQL Procedures: Complex Updates and Exceptions](<practices/10-plsql-complex-updates-and-exceptions.pdf>) |
| **11** | [Functional Dependencies and Normal Forms](<lectures/11-functional-dependencies-and-normal-forms.pdf>) | [Recursive Queries: Recursive WITH and CONNECT BY](<practices/11-recursive-queries.pdf>) |
| **12** | [The Entity-Relationship Model](<lectures/12-er-model.pdf>) | – |

---

## 📂 Repository Structure

Click a name to open it. ✅ is in this repository, 🔒 is not included.

<details>
<summary><b>Open the file tree</b> (64 lines)</summary>

<pre>
<b>Databases 1/</b>
│
├── ✅ <a href="README.md">README.md</a>
│
├── <b>lectures/</b>  <i>6 summaries (PDF + md)</i>
│   ├── ✅ <a href="lectures/01-relational-model-and-algebra.pdf">01-relational-model-and-algebra</a>  (<a href="lectures/01-relational-model-and-algebra.md">md</a>)
│   ├── ✅ <a href="lectures/02-sql-select.pdf">02-sql-select</a>  (<a href="lectures/02-sql-select.md">md</a>)
│   ├── ✅ <a href="lectures/04-modifications-and-transactions.pdf">04-modifications-and-transactions</a>  (<a href="lectures/04-modifications-and-transactions.md">md</a>)
│   ├── ✅ <a href="lectures/09-datalog-and-recursion.pdf">09-datalog-and-recursion</a>  (<a href="lectures/09-datalog-and-recursion.md">md</a>)
│   ├── ✅ <a href="lectures/11-functional-dependencies-and-normal-forms.pdf">11-functional-dependencies-and-normal-forms</a>  (<a href="lectures/11-functional-dependencies-and-normal-forms.md">md</a>)
│   └── ✅ <a href="lectures/12-er-model.pdf">12-er-model</a>  (<a href="lectures/12-er-model.md">md</a>)
│
├── <b>practices/</b>  <i>10 summaries (PDF + md) + solutions (docx and sql)</i>
│   ├── ✅ <a href="practices/01-basic-sql-queries.pdf">01-basic-sql-queries</a>  (<a href="practices/01-basic-sql-queries.md">md</a>)
│   ├── ✅ <a href="practices/01-basic-sql-queries-my-solution.docx">01-basic-sql-queries-my-solution.docx</a>
│   ├── ✅ <a href="practices/01-basic-sql-queries-my-solution.sql">01-basic-sql-queries-my-solution.sql</a>
│   ├── ✅ <a href="practices/02-relational-algebra-and-self-joins.pdf">02-relational-algebra-and-self-joins</a>  (<a href="practices/02-relational-algebra-and-self-joins.md">md</a>)
│   ├── ✅ <a href="practices/02-relational-algebra-and-self-joins-my-solution.docx">02-relational-algebra-and-self-joins-my-solution.docx</a>
│   ├── ✅ <a href="practices/02-relational-algebra-and-self-joins-my-solution.sql">02-relational-algebra-and-self-joins-my-solution.sql</a>
│   ├── ✅ <a href="practices/03-sql-functions-and-range-joins.pdf">03-sql-functions-and-range-joins</a>  (<a href="practices/03-sql-functions-and-range-joins.md">md</a>)
│   ├── ✅ <a href="practices/03-sql-functions-and-range-joins-my-solution.docx">03-sql-functions-and-range-joins-my-solution.docx</a>
│   ├── ✅ <a href="practices/03-sql-functions-and-range-joins-my-solution.sql">03-sql-functions-and-range-joins-my-solution.sql</a>
│   ├── ✅ <a href="practices/04-aggregation-and-grouping.pdf">04-aggregation-and-grouping</a>  (<a href="practices/04-aggregation-and-grouping.md">md</a>)
│   ├── ✅ <a href="practices/04-aggregation-and-grouping-my-solution.docx">04-aggregation-and-grouping-my-solution.docx</a>
│   ├── ✅ <a href="practices/04-aggregation-and-grouping-my-solution.sql">04-aggregation-and-grouping-my-solution.sql</a>
│   ├── ✅ <a href="practices/05-extended-algebra-joins-and-subqueries.pdf">05-extended-algebra-joins-and-subqueries</a>  (<a href="practices/05-extended-algebra-joins-and-subqueries.md">md</a>)
│   ├── ✅ <a href="practices/05-extended-algebra-joins-and-subqueries-my-solution.docx">05-extended-algebra-joins-and-subqueries-my-solution.docx</a>
│   ├── ✅ <a href="practices/05-extended-algebra-joins-and-subqueries-my-solution.sql">05-extended-algebra-joins-and-subqueries-my-solution.sql</a>
│   ├── ✅ <a href="practices/06-insert-update-delete.pdf">06-insert-update-delete</a>  (<a href="practices/06-insert-update-delete.md">md</a>)
│   ├── ✅ <a href="practices/06-insert-update-delete-my-solution.docx">06-insert-update-delete-my-solution.docx</a>
│   ├── ✅ <a href="practices/06-insert-update-delete-my-solution.sql">06-insert-update-delete-my-solution.sql</a>
│   ├── ✅ <a href="practices/08-plsql-functions-and-procedures.pdf">08-plsql-functions-and-procedures</a>  (<a href="practices/08-plsql-functions-and-procedures.md">md</a>)
│   ├── ✅ <a href="practices/08-plsql-functions-and-procedures-my-solution.docx">08-plsql-functions-and-procedures-my-solution.docx</a>
│   ├── ✅ <a href="practices/08-plsql-functions-and-procedures-my-solution.sql">08-plsql-functions-and-procedures-my-solution.sql</a>
│   ├── ✅ <a href="practices/09-plsql-cursors-and-arrays.pdf">09-plsql-cursors-and-arrays</a>  (<a href="practices/09-plsql-cursors-and-arrays.md">md</a>)
│   ├── ✅ <a href="practices/09-plsql-cursors-and-arrays-my-solution.docx">09-plsql-cursors-and-arrays-my-solution.docx</a>
│   ├── ✅ <a href="practices/09-plsql-cursors-and-arrays-my-solution.sql">09-plsql-cursors-and-arrays-my-solution.sql</a>
│   ├── ✅ <a href="practices/10-plsql-complex-updates-and-exceptions.pdf">10-plsql-complex-updates-and-exceptions</a>  (<a href="practices/10-plsql-complex-updates-and-exceptions.md">md</a>)
│   ├── ✅ <a href="practices/10-plsql-complex-updates-and-exceptions-my-solution.docx">10-plsql-complex-updates-and-exceptions-my-solution.docx</a>
│   ├── ✅ <a href="practices/10-plsql-complex-updates-and-exceptions-my-solution.sql">10-plsql-complex-updates-and-exceptions-my-solution.sql</a>
│   ├── ✅ <a href="practices/11-recursive-queries.pdf">11-recursive-queries</a>  (<a href="practices/11-recursive-queries.md">md</a>)
│   ├── ✅ <a href="practices/11-recursive-queries-my-solution.docx">11-recursive-queries-my-solution.docx</a>
│   └── ✅ <a href="practices/11-recursive-queries-my-solution.sql">11-recursive-queries-my-solution.sql</a>
│
├── <b>exams/</b>  <i>exam papers and solutions</i>
│   ├── ✅ <a href="exams/endterm-2025-05-06-group-a-unsolved.docx">endterm-2025-05-06-group-a-unsolved.docx</a>
│   ├── ✅ <a href="exams/endterm-2025-05-06-group-b-my-solution.txt">endterm-2025-05-06-group-b-my-solution.txt</a>
│   ├── ✅ <a href="exams/endterm-2025-05-06-group-b-unsolved.docx">endterm-2025-05-06-group-b-unsolved.docx</a>
│   ├── ✅ <a href="exams/exam-2025-05-22-unsolved.pdf">exam-2025-05-22-unsolved.pdf</a>
│   ├── ✅ <a href="exams/exam-2025-05-29-page-1.jpg">exam-2025-05-29-page-1.jpg</a>
│   ├── ✅ <a href="exams/exam-2025-05-29-page-2.jpg">exam-2025-05-29-page-2.jpg</a>
│   ├── ✅ <a href="exams/exam-2025-06-24-my-solution.docx">exam-2025-06-24-my-solution.docx</a>
│   ├── ✅ <a href="exams/exam-sample-unsolved.pdf">exam-sample-unsolved.pdf</a>
│   ├── ✅ <a href="exams/exam-undated-chase-test-object-oriented-er-page-1.jpg">exam-undated-chase-test-object-oriented-er-page-1.jpg</a>
│   ├── ✅ <a href="exams/exam-undated-chase-test-object-oriented-er-page-2.jpg">exam-undated-chase-test-object-oriented-er-page-2.jpg</a>
│   ├── ✅ <a href="exams/midterm-2025-03-25-group-a-unsolved.pdf">midterm-2025-03-25-group-a-unsolved.pdf</a>
│   ├── ✅ <a href="exams/midterm-2025-03-25-group-b-my-solution.docx">midterm-2025-03-25-group-b-my-solution.docx</a>
│   ├── ✅ <a href="exams/midterm-2025-03-25-group-b-unsolved.pdf">midterm-2025-03-25-group-b-unsolved.pdf</a>
│   ├── ✅ <a href="exams/midterm-sample-1-my-solution.docx">midterm-sample-1-my-solution.docx</a>
│   ├── ✅ <a href="exams/midterm-sample-2-page-1.jpg">midterm-sample-2-page-1.jpg</a>
│   ├── ✅ <a href="exams/midterm-sample-2-page-2.jpg">midterm-sample-2-page-2.jpg</a>
│   └── 🔒 <i>1 file not included</i>
│
└── 🔒 university/  <i>slides and sheets from the university, not included</i>
</pre>

</details>

---

## 🚀 Getting Started

```sql
-- open a script in SQL Developer or Oracle Live SQL and run one statement at a time;
-- some files also contain relational algebra, which is not SQL
-- most scripts use the practice tables EMP, DEPT, SAL_CAT and LIKES, create them first
-- without any table: the functions in practices/08-plsql-functions-and-procedures-my-solution.sql
SELECT gcd(3570, 7293) FROM dual;   -- 51
```

---

## 🔗 External Resources

| Resource | What it is good for |
|---|---|
| [Oracle Live SQL](https://livesql.oracle.com/) | Run Oracle SQL in the browser |
| [Relational Algebra Calculator (RelaX)](https://dbis-uibk.github.io/relax/) | Type relational algebra and see the result |
| [SQLBolt](https://sqlbolt.com/) | Short interactive SQL lessons |
| [Use The Index, Luke](https://use-the-index-luke.com/) | Why a query is fast or slow |

---

## 📜 Disclaimer

This repository is for learning only. It is a student project, not an official page of ELTE, and not connected to it.

- Slides, exercise sheets, official solutions and exam papers belong to the university and their authors.
- There can be mistakes. Check important things with the official course material.
- Use this material to learn, not to submit it as homework.

---

## 🌟 Star This Repo

If these materials help you, please give this repository a ⭐. It costs one click and helps other students to find it.

Found a mistake? Open an issue, every correction is welcome.

---

<p align="center">
  Made with 🗄️ by <a href="https://github.com/ELUCKTRON">ELUCKTRON</a> for computer science students
</p>
