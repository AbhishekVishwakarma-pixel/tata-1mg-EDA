# Tata 1mg – SQL Data Analytics Project

## 📌 Project Overview

This project focuses on analyzing healthcare e-commerce data inspired by Tata 1mg using **MySQL**.

The objective was to solve 13 business-related questions and extract meaningful insights about sales performance, delivery operations, customer behavior, product substitutions, inventory management, and laboratory operations.

Through this project, I applied SQL concepts to explore data and answer practical business questions.

## 🎯 Business Questions & Analysis

### 1. Business & Sales Analysis

**Q1.** What were the total orders, delivered orders, revenue, and average order value (AOV) in October 2026?

![Q1 - Business Performance](Screenshots/Q1_Business_Performance.png)

**Q2.** Which cities generated the highest number of orders, and what was their percentage share of total orders?

![Q2 - Orders by City](Screenshots/Q2_Orders_By_City.png)

**Q3.** How did Fever & Cold product sales change between September–October 2025 and September–October 2026 across different regions?

![Q3 - Year over Year Sales](Screenshots/Q3_YoY_Sales.png)

---

### 2. Delivery & Operations Analysis

**Q4.** What percentage of Express orders were delivered after 60 minutes in each city?

![Q4 - Express Delivery Delays](Screenshots/Q4_Express_Delivery_Delays.png)

**Q5.** In Pune, which hour of the day had the highest average Express delivery time?

![Q5 - Pune Delivery Analysis](Screenshots/Q5_Pune_Delivery_Analysis.png)

**Q6.** Were COD orders cancelled more often than UPI or card orders?

![Q6 - Payment Cancellation Analysis](Screenshots/Q6_Payment_Cancellation.png)

---

### 3. Customer Analysis

**Q7.** Which customer acquisition channel brought customers with the highest average order value (AOV)?

![Q7 - Acquisition Channel AOV](Screenshots/Q7_Acquisition_Channel_AOV.png)

**Q8.** Which customers purchased Diabetes medicines three or more times but placed no orders in October 2026?

![Q8 - Repeat Diabetes Customers](Screenshots/Q8_Repeat_Diabetes_Customers.png)

---

### 4. Product Analysis

**Q9.** Which Fever & Cold products were out of stock during September–October 2026, and how many orders and units were affected in each city?

![Q9 - Out of Stock Analysis](Screenshots/Q9_Out_Of_Stock.png)

**Q10.** How many items were switched to cheaper generic alternatives, what percentage of items were switched, and how much did customers save?

![Q10 - Product Substitution Analysis](Screenshots/Q10_Product_Substitution.png)

---

### 5. Healthcare & Laboratory Operations

**Q11.** How did Fever Panel test bookings change week by week in each city, and which weeks experienced a jump of more than 50%?

![Q11 - Weekly Fever Panel Bookings](Screenshots/Q11_Weekly_Fever_Bookings.png)

**Q12.** Which lab tests had the highest percentage of missed or rescheduled collections?

![Q12 - Missed and Rescheduled Tests](Screenshots/Q12_Missed_Rescheduled_Tests.png)

**Q13.** Who were the top three phlebotomists in each city based on completed collections, including ties?

![Q13 - Phlebotomist Ranking](Screenshots/Q13_Phlebotomist_Ranking.png)

---

## 🛠️ SQL Concepts & Skills Used

- SELECT, WHERE, ORDER BY, GROUP BY, HAVING
- Aggregate Functions: COUNT, SUM, AVG
- JOINs: INNER JOIN, LEFT JOIN
- Subqueries and Correlated Subqueries
- Common Table Expressions (CTEs)
- CASE WHEN and Conditional Aggregation
- Window Functions:
  - ROW_NUMBER()
  - DENSE_RANK()
  - LAG()
- Date and Time Functions
- TIMESTAMPDIFF()
- NULLIF() and NULL Handling
- Business KPI Calculations

## 📂 Repository Structure

```text
Tata-1mg-SQL-Data-Analytics/
│
├── SQL/
│   ├── 01_Business_Sales_Analysis.sql
│   ├── 02_Delivery_Operations_Analysis.sql
│   ├── 03_Customer_Analysis.sql
│   ├── 04_Product_Analysis.sql
│   └── 05_Lab_Operations_Analysis.sql
│
├── Screenshots/
│   ├── Q1_Business_Performance.png
│   ├── Q2_Orders_By_City.png
│   ├── Q3_YoY_Sales.png
│   ├── Q4_Express_Delivery_Delays.png
│   ├── Q5_Pune_Delivery_Analysis.png
│   ├── Q6_Payment_Cancellation.png
│   ├── Q7_Acquisition_Channel_AOV.png
│   ├── Q8_Repeat_Diabetes_Customers.png
│   ├── Q9_Out_Of_Stock.png
│   ├── Q10_Product_Substitution.png
│   ├── Q11_Weekly_Fever_Bookings.png
│   ├── Q12_Missed_Rescheduled_Tests.png
│   └── Q13_Phlebotomist_Ranking.png
│
└── README.md
```

## 🎓 Key Learnings

- Practiced solving business problems using SQL.
- Improved understanding of multi-table joins and data relationships.
- Learned to use CTEs and window functions for advanced analysis.
- Applied SQL to calculate business metrics and identify operational patterns.
- Developed a better understanding of how data supports business decisions.

## 👨‍💻 Tools Used

- **Database:** MySQL
- **Language:** SQL
- **Platform:** MySQL Workbench
- **Version Control:** Git & GitHub

---

*This project was created for learning and portfolio development as part of my journey into Data Analytics.*
