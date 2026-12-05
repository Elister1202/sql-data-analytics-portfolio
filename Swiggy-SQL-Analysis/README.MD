# 🍔 Swiggy Sales Analysis | PostgreSQL

## 📌 Project Overview

This project focuses on analyzing Swiggy food delivery data using PostgreSQL.

The objective is to clean raw data, design a Star Schema data model, develop key performance indicators (KPIs), and perform business analysis to identify trends and insights.

## 🛠️ Tools & Technologies

- PostgreSQL
- pgAdmin 4
- SQL

## 🎯 Project Objectives

1. Perform data cleaning and validation.
2. Identify and remove duplicate records.
3. Build a Star Schema data model.
4. Calculate key business performance indicators.
5. Analyze sales, orders, restaurants, locations, dishes, and ratings.
6. Extract meaningful business insights.

## 🗄️ Database Design

The project uses a Star Schema consisting of:

**Dimension Tables**
- `dim_date`
- `dim_location`
- `dim_restaurant`
- `dim_category`
- `dim_dish`

**Fact Table**
- `fact_swiggy_orders`

## 🧹 Data Cleaning

- NULL value identification
- Blank value detection
- Duplicate record identification
- Duplicate removal using `ROW_NUMBER()`

## 📊 Key Performance Indicators

- Total Orders
- Total Revenue (INR Million)
- Average Dish Price
- Average Rating

## 🔍 Business Analysis

### Date-Based Analysis
- Monthly order trends
- Quarterly order trends
- Year-wise growth
- Day-of-week patterns

### Location-Based Analysis
- Top 10 cities by order volume
- State-wise revenue contribution

### Food Performance
- Top 10 restaurants by orders
- Top food categories
- Most ordered dishes
- Cuisine performance by orders and average rating

### Customer Spending Insights
- Under ₹100
- ₹100–₹199
- ₹200–₹299
- ₹300–₹499
- ₹500+

### Ratings Analysis
- Dish rating distribution from 1 to 5

## 📁 Project Files

| File | Description |
|---|---|
| `Swiggy.sql` | SQL queries and analysis |
| `Swiggy_Business_Requirements.pdf` | Project business requirements |

## 📚 SQL Concepts Used

- SELECT, WHERE, GROUP BY, ORDER BY
- Aggregate Functions
- JOIN
- Common Table Expressions (CTEs)
- Window Functions
- ROW_NUMBER()
- CASE Statements
- Date Functions
- Data Cleaning
- Dimensional Modelling

## 👨‍💻 Author

Elister Anthony

**Project:** Swiggy Sales Analysis  
**Database:** PostgreSQL
