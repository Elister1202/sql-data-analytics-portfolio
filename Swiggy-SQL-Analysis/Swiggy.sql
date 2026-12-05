-- ============================================================
-- SWIGGY DATA ANALYSIS PROJECT
-- Database: PostgreSQL
-- Purpose: Clean the source data, build a dimensional model,
-- load the fact table, and answer business questions.
-- ============================================================

-- Table
-- Preview all rows and columns in the original Swiggy source table.
select * from swiggy

--Blank/Empty String Check
-- Find records with missing values or empty strings in important columns.
-- This is a data-quality check; it does not modify the table.
select *
from swiggy
where state = '' 
or city = '' 
or order_date is null
or restaurant_name = ''
or location = '' 
or category = '' 
or dish_name = '' 
or "Price_(INR)" is null 
or rating is null
or rating_count is null;

--Duplicate Detection

-- Group rows by all business fields and show combinations appearing
-- more than once. These groups are potential duplicate records.
select 
	state,
	city,
	order_date,
	restaurant_name,
	location,
	category,
	dish_name,
	"Price_(INR)",
	rating,
	rating_count,
count(*) as count_value 
from swiggy
group by state,
	city,
	order_date,
	restaurant_name,
	location,
	category,
	dish_name,
	"Price_(INR)",
	rating,
	rating_count
having count(*) > 1


--Duplicate Removal

-- Assign a row number within each group of identical records.
-- ctid is PostgreSQL’s physical row identifier; the first row is kept.
WITH CTE AS (
    SELECT
        ctid,
        ROW_NUMBER() OVER (
            PARTITION BY
                state,
                city,
                order_date,
                restaurant_name,
                location,
                category,
                dish_name,
                "Price_(INR)",
                rating,
                rating_count
            ORDER BY ctid
        ) AS rn
    FROM swiggy
)
-- Delete rows marked rn > 1, keeping one row from each duplicate group.
-- WARNING: DELETE permanently changes the table. Back up the data first.
DELETE FROM swiggy
WHERE ctid IN (
    SELECT ctid
    FROM CTE
    WHERE rn > 1
);


--Dimensional Modelling 

-- Create a date dimension containing calendar attributes for each date.
CREATE TABLE DIM_DATE (
    date_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_date DATE,
    year INT,
    month INT,
    monthly_name VARCHAR(20),
    quarter INT,
    day INT,
    week INT
);
-- Preview the date dimension table.
select * from dim_date

-- Create a location dimension to store state, city, and locality details.
CREATE TABLE DIM_LOCATION (
    location_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    state varchar(100),
    city varchar(100),
    location varchar(100)
);

-- Create a restaurant dimension with one generated ID per restaurant.
CREATE TABLE DIM_RESTAURANT (
    restaurant_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	restaurant_name varchar(200)
);

-- Create a food-category dimension.
CREATE TABLE DIM_CATEGORY (
    Category_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	Category varchar(200)
);

-- Create a dish dimension with one generated ID per dish.
CREATE TABLE DIM_DISH (
    Dish_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	Dish_name varchar(200)
);


-- Fact Table

-- Create the fact table: each row represents a Swiggy source order record.
-- It stores numeric measures and foreign keys to the dimension tables.
create table fact_swiggy_orders(
	order_id int generated always as identity primary key,

	date_id int,
	price_INR decimal(10,2),
	Rating decimal(4,2),
	Rating_Count INT,

	location_id int,
	restaurant_id int,
	Category_id int,
	dish_id int,

	foreign key (date_id) references DIM_DATE(date_id),
	foreign key (location_id) references DIM_LOCATION(location_id),
	foreign key (restaurant_id) references DIM_RESTAURANT(restaurant_id),
	foreign key (Category_id) references DIM_CATEGORY(Category_id),
	foreign key (dish_id) references DIM_DISH(dish_id)
) 

-- Preview the newly created fact table.
select * from fact_swiggy_orders

--INSERT DATA

-- Insert unique calendar dates and derived year/month/quarter/day/week
-- attributes into DIM_DATE. Rows without an order date are excluded.
INSERT INTO dim_date (
    full_date,
    year,
    month,
    monthly_name,
    quarter,
    day,
    week
)
SELECT DISTINCT
    order_date,
    EXTRACT(YEAR FROM order_date)::INT,
    EXTRACT(MONTH FROM order_date)::INT,
    TO_CHAR(order_date, 'Month'),
    EXTRACT(QUARTER FROM order_date)::INT,
    EXTRACT(DAY FROM order_date)::INT,
    EXTRACT(WEEK FROM order_date)::INT
FROM swiggy
WHERE order_date IS NOT NULL;
-- Check the rows loaded into DIM_DATE.
select * from DIM_DAte


-- Insert unique state, city, and location combinations into DIM_LOCATION.
INSERT INTO dim_location (state,city,location)
select distinct 
	state,
	city,
	location
from swiggy
-- Check the rows loaded into DIM_LOCATION.
select * from dim_Location


-- Insert each distinct restaurant name into DIM_RESTAURANT.
insert into dim_restaurant(restaurant_name)
select distinct
	restaurant_name
from swiggy
-- Check the rows loaded into DIM_RESTAURANT.
select * from dim_restaurant


-- Insert each distinct food category into DIM_CATEGORY.
insert into dim_category(Category)
select distinct
	Category
from swiggy
-- Check the rows loaded into DIM_CATEGORY.
select * from dim_Category



-- Insert each distinct dish name into DIM_DISH.
insert into DIM_DISH(dish_name)
select Distinct
	dish_name
from swiggy

-- Check the rows loaded into DIM_DISH.
select* from DIM_DISH


--fact Table

-- Load the fact table by looking up dimension IDs for each source row.
-- The joins connect the source data to its matching dimension records.
insert into fact_swiggy_orders(
	date_id,
	price_INR,
	Rating,
	Rating_Count,

	location_id,
	restaurant_id ,
	Category_id,
	dish_id
) 
select 
	da.date_id,
	ss."Price_(INR)",
	ss.Rating,
	ss.Rating_Count,
	dl.location_id,
	dr.restaurant_id ,
	dc.Category_id,
	dd.dish_id
from swiggy ss

join dim_Date da
	on da.full_date = ss.order_date

join dim_location dl
	on dl.state = ss.state
	and dl.city = ss.city
	and dl.location = ss.location

join dim_restaurant dr
	on dr.restaurant_name = ss.restaurant_name

join dim_category dc
	on dc.category = ss.category

join dim_dish dd
	on dd.dish_name = ss.dish_name

-- Preview the loaded fact table.
select * from fact_swiggy_orders

-- Join the fact table to all dimensions to view a readable, combined dataset.
select * from fact_swiggy_orders as f
join dim_date da on f.date_id = da.date_id
join dim_location dl on f.location_id = dl.location_id
join dim_restaurant dr on f.restaurant_id = dr.restaurant_id
join dim_category dc on f.category_id = dc.category_id
join dim_dish dd on f.dish_id = dd.dish_id




-- KPI's

-- KPI 1: Count the total number of records/orders in the fact table.
select count(*) as Total_orders
from fact_swiggy_orders

-- KPI 2: Calculate total sales and display the result in INR millions.
SELECT
    TO_CHAR(
        SUM(price_inr) / 1000000,
        'FM999,999,999.00' ) || ' INR Millions' AS total_sales
FROM fact_swiggy_orders;

-- KPI 3: Calculate the average dish price and format it as INR.
select 
to_char( AVG(price_INR),'FM999,999,999.00') || ' INR ' as AVG_Dish_Price
from fact_swiggy_orders


-- KPI 4: Calculate the average customer rating, rounded to one decimal.
select 
round(avg(rating),1) as AVG_Rating
from fact_swiggy_orders



-- ============================================================
-- BUSINESS / EXPLORATORY ANALYSIS
-- The following queries summarize orders, sales, locations,
-- restaurants, categories, dishes, prices, and ratings.
-- ============================================================

-- deep driven data

-- Orders by year and month, sorted from highest to lowest order count.
select 
year,
month,
monthly_name,
count(*) as Total_Orders
from fact_swiggy_orders f 
join dim_date d 
	on f.date_id = d.date_id 
group by d.year,
d.month,
d.monthly_name
order by count(*) desc

-- Sales by year and month, sorted from highest to lowest sales value.
select 
year,
month,
monthly_name,
sum(Price_INR) as Total_Orders
from fact_swiggy_orders f 
join dim_date d 
	on f.date_id = d.date_id 
group by d.year,
d.month,
d.monthly_name
order by sum(Price_INR) desc



-- Orders by year and quarter, sorted by order count.
select 
year,
quarter,
count(*) as Total_Orders
from fact_swiggy_orders f 
join dim_date d 
	on f.date_id = d.date_id 
group by d.year,
d.quarter
order by count(*) desc



-- Orders by day of the week. DOW is used to keep weekday ordering
-- consistent (Sunday = 0 through Saturday = 6 in PostgreSQL).
SELECT
    TO_CHAR(d.full_date, 'FMDay') AS day_name,
    COUNT(*) AS total_orders
FROM fact_swiggy_orders f
JOIN dim_date d
    ON f.date_id = d.date_id
GROUP BY TO_CHAR(d.full_date, 'FMDay'),
         EXTRACT(DOW FROM d.full_date)
ORDER BY EXTRACT(DOW FROM d.full_date) desc;


-- Top 10 cities ranked by number of orders.
select 
dl.city,
COUNT(*) AS total_orders
from fact_swiggy_orders f
join dim_location dl
	on f.location_id = dl.location_id
group by city 
order by count(*) desc
limit 10



-- Top 10 cities ranked by total revenue.
select 
dl.city,
sum(price_INR) AS total_Revenues
from fact_swiggy_orders f
join dim_location dl
	on f.location_id = dl.location_id
group by city 
order by sum(price_INR) desc
limit 10


-- Total revenue by state, sorted from highest to lowest.
select 
dl.state,
sum(f.price_INR) AS total_Revenues
from fact_swiggy_orders f
join dim_location dl
	on f.location_id = dl.location_id
group by state 
order by sum(f.price_INR) desc


-- Number of orders handled by each restaurant.
select 
dr.restaurant_name,
COUNT(*) AS total_orders
from fact_swiggy_orders f
join dim_restaurant dr
	on f.restaurant_id = dr.restaurant_id
group by restaurant_name 
order by count(*) desc

-- Number of orders in each food category.
select 
dc.category,
COUNT(*) AS total_orders
from fact_swiggy_orders f
join dim_category dc
	on f.category_id = dc.category_id
group by category 
order by count(*) desc

-- Number of orders for each dish.
select 
dd.dish_name,
COUNT(*) AS total_orders
from fact_swiggy_orders f
join dim_dish dd
	on f.dish_id = dd.dish_id
group by dish_name 
order by count(*) desc



-- Average rating and total orders for each food category.
select 
dc.category,
round(avg(rating),1) as avg_rating,
COUNT(*) AS total_orders
from fact_swiggy_orders f
join dim_category dc
	on f.category_id = dc.category_id
group by category 
order by total_orders desc



-- Group orders into price ranges and count the records in each range.
-- CASE assigns a price-range label to each order.
select 
	case 
	when price_INR < 100 then 'Under 100'
	when price_INR between 100 and 199 then '100-199'
	when price_INR between 199 and 299 then '200-299'
	when price_INR between 300 and 499 then '300-499'
	ELSE '500+'
	END AS Price_Ranges,
	count(*) as total_Orders
from fact_swiggy_orders
group by 
	case 
	when price_INR < 100 then 'Under 100'
	when price_INR between 100 and 199 then '100-199'
	when price_INR between 199 and 299 then '200-299'
	when price_INR between 300 and 499 then '300-499'
	ELSE '500+'
	end
order by total_orders desc

-- Count how many records have each rating value, highest frequency first.
select 
rating,
count(*) as rating_count
from fact_swiggy_orders
group by rating
order by count(*) desc

-- ============================================================
-- REVIEW NOTES
-- 1. Run this script in the intended PostgreSQL database.
-- 2. The duplicate-removal query uses DELETE; keep a backup first.
-- 3. CREATE TABLE statements will fail if these tables already exist.
-- 4. This commented copy preserves the original SQL statements;
--    comments explain their purpose and do not change query behavior.
-- ============================================================
