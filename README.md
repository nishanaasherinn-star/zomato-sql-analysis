<div align="center">

![Zomato Data Analysis](banner.gif)

![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Data%20Analysis-E23744?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Completed-2EA44F?style=for-the-badge)

</div>

## 📌 Overview
Cleaning and analysing Zomato data in MySQL to answer 20 business questions on revenue, restaurants, cuisines and customers. Done as part of data analytics training at Route Upskill Academy, Calicut.

## 🗂️ Data Model
```mermaid
erDiagram
    users ||--o{ orders : places
    restaurant ||--o{ orders : receives
    restaurant ||--o{ menu : offers
    food ||--o{ menu : "listed in"
```
> Sample data: some `menu` and `orders` rows have no matching parent row, so join-based results cover matched records only.

## 🧹 Data Cleaning
- Checked NULLs, duplicates and extra spaces
- Fixed data types for rating and cost
- Cleaned currency values and a spelling error

## 🛠️ SQL Skills Used
`Joins` · `CASE` · `GROUP BY / HAVING` · `Subqueries` · `CTEs` · `LAG` · `DENSE_RANK` · `Running Total`

## 📊 Key Insights
| Area | Finding |
|---|---|
| Revenue | About 92.5M INR from 4,949 valid INR orders |
| Peak month | January 2018 (10.4M INR) |
| Restaurants | Top one has 1.7% of sales, top 10 have 11.8% |
| Customers | Students are 53% of users and about 64% of spend |
| Pricing | Avg non-veg about 205 INR, veg about 152 INR |

## 💡 Recommendations
- Free delivery or discounts above a set order amount
- Offers ahead of busy months, bundle deals in slow months
- Loyalty points for students
- Promote premium cuisines
- Ask customers to rate every order

## 📁 Repository Structure
```
├── zomato_data_analysis.sql   # cleaning, queries, insights
├── banner.gif                 # README banner
└── README.md
```

## 👩‍💻 Author
**Nishana Sherin MP** · Aspiring Data Analyst · Kozhikode, Kerala
