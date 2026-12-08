/*===================================================
Week 10 - Retail Sales Operation Analysis
====================================================*/

-- Step 1: Create and Use Meridian_Retail_Operations Database
CREATE DATABASE Meridian_Retail_Operations;
GO

USE Meridian_Retail_Operations;
GO

--Step 2: Create the tables
CREATE TABLE Retail_Operations (
	Transaction_ID VARCHAR(10),
	Transaction_Date DATE,
	Staff_ID VARCHAR(10),
	Branch VARCHAR(20),
	Product_ID VARCHAR(10),
	Product VARCHAR(100),
	Customer_Type VARCHAR(10),
	Units INT,
	Unit_Price INT,
	Discount INT,
	Gross_Sales INT, 
	Net_Sales INT,
	Payment_Method VARCHAR(10),
	Delivery_Days INT,
	Status VARCHAR(20)
);
GO

-- Step 3: Bult Insert the Datasets
BULK INSERT Retail_Operations
FROM 'C:\Users\CHIBUEZE\Downloads\WEEK 10 ASSIGNMENT\Retail_Operations.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    TABLOCK
);
GO

-- Step 4: Analysis
-- Q1: Show the total number of records and No. of distinct Transaction_ID
SELECT 
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT Transaction_ID) AS Distinct_Transaction_IDs
FROM Retail_Operations;
GO

-- Q2: Summarize transaction counts by Status
SELECT 
    Status,
    COUNT(*) AS Transaction_Count
FROM Retail_Operations
GROUP BY Status
ORDER BY Transaction_Count DESC;
GO

-- Q3: Calculate completed net sales by month. State how the query defines completed net sales.
SELECT 
    FORMAT(Transaction_Date, 'yyyy-MM') AS Month,
    SUM(Units * Unit_Price) AS Completed_Net_Sales
FROM Retail_Operations
WHERE Status = 'Completed'
GROUP BY FORMAT(Transaction_Date, 'yyyy-MM')
ORDER BY Month;
GO

-- Q4: Compare completed net sales across branches
SELECT 
    Branch,
    SUM(Units * Unit_Price) AS Completed_Net_Sales
FROM Retail_Operations
WHERE Status = 'Completed'
GROUP BY Branch
ORDER BY Completed_Net_Sales DESC;
GO

-- Q5: Top five products by completed net sales
SELECT TOP 5
    Product,
    SUM(Units * Unit_Price) AS Completed_Net_Sales
FROM Retail_Operations
WHERE Status = 'Completed'
GROUP BY Product
ORDER BY Completed_Net_Sales DESC;
GO

-- Q6: Compare transaction status by branch
SELECT 
    Branch,
    Status,
    COUNT(*) AS Transaction_Count,
    CAST(ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY Branch),
        2
    ) AS DECIMAL(10,2)) AS Status_Percentage
FROM Retail_Operations
GROUP BY Branch, Status
ORDER BY Branch, Status;
GO

-- Q7: Completed sales by day of week
SELECT 
    DATENAME(WEEKDAY, Transaction_Date) AS DayOfWeek,
    SUM(Units * Unit_Price) AS Completed_Net_Sales
FROM Retail_Operations
WHERE Status = 'Completed'
GROUP BY DATENAME(WEEKDAY, Transaction_Date)
ORDER BY Completed_Net_Sales DESC;
GO

/*====================================================
Findings 
====================================================*/

-- Finding 1: Completed sales declined throughout the reporting period
/* 
-- i. What this means: Completed net sales decreased by approximately 23.62% between July and September.
-- ii. Why management should care: If this trend continues, the business may experience declining revenue. Management should investigate whether this pattern is related to customer demand, product availability, pricing, promotions or transaction completion.
The dataset shows the decline, but does not establish its cause.
*/

-- Finding 2: A significant proportion of transactions were not completed
/*
-- i.What this means: Approximately 39% of all recorded transactions did not have completed status.
-- ii. Why management should care: Pending transactions may represent business that has not yet been finalized, 
while cancelled transactions represent transactions that did not complete. 
Management should investigate the reasons behind both categories instead of treating every recorded transaction as revenue.
*/

-- Finding 3: Branch performance differs
/*
-- i. What this means: Port Harcourt recorded the highest completed net sales, while Umuahia recorded the lowest.
-- ii. Why management should care: The difference provides a reason to investigate branch-level performance, 
including customer demand, product availability, staffing and transaction volumes. 
It does not automatically mean that the highest-revenue branch is the most profitable.
*/

-- Finding 4: Transaction completion problems vary by branch
/*
-- i. What this means:
- Owerri has the highest pending transaction share.
- Umuahia has the highest cancellation share.
- Aba also has a relatively high cancellation share.
-- ii. Why management should care: Different branches may require different investigations. 
For example, Owerri's pending transactions deserve attention, while Umuahia's cancellations deserve investigation. 
These figures identify where to investigate, not the reasons the problems occurred.
*/

-- Finding 5: The dataset has some quality issues, but its financial calculations are consistent
/*
-- i. What this means: The transaction IDs are unique and there are no actual blank values in the supplied dataset. 
However, one branch name has inconsistent capitalization, and two records have an Unknown payment method.
The source column named Gross Profit also needs a naming correction because its values represent gross sales, not actual profit.
-- ii. Why management should care: Inconsistent naming can split one branch into separate categories in reports. Unknown payment methods also reduce the completeness of payment reporting.
*/

-- Recommendations and backedup facts and figures
/*
-- 1. Recommendation: Investigate declining sales.
-- 2. Evidence: Sales declined 23.62% from July to September.
-- 3. Proposed action: Review monthly product demand, stock availability, prices and promotions.
-- 4. How to measure success: Monthly completed net sales and units sold.
*/

/*
-- 1. Recommendation: Improve transaction completion.
-- 2. Evidence: 34 pending and 37 cancelled transactions.
-- 3. Proposed action: Introduce branch-level monitoring and record reasons for pending and cancelled transactions.
-- 4. How to measure success: Pending rate, cancellation rate and completion rate.
*/

/*
-- 1. Recommedation: Improve transaction recording.
-- 2. Evidence: One inconsistent branch name and two unknown payment methods.
-- 3. Proposed action: Standardize branch names and require valid payment-method selections when recording transactions.
-- 4. How to measure success: Missing/unknown field counts and inconsistent branch-name counts.
*/

/*
-- How management should monitor improvement
    I recommend tracking these five KPIs every month:
1. Completed net sales: Total sales after discounts for completed transactions.
2. Completion rate: Completed transactions divided by all recorded transactions.
3. Cancellation rate: Cancelled transactions divided by all recorded transactions.
4. Pending rate: Pending transactions divided by all recorded transactions.
5. Data-quality exception count: Number of missing, inconsistent or invalid records.
These measures will allow management to compare performance over time rather than relying on one report.
*/

-- Limitations of this analysis

/*
-- Limitation 1 — No cost information
The dataset contains unit prices and discounts but does not contain purchase costs, operating expenses or other expenses.
Therefore, we can calculate sales revenue but cannot calculate actual profit or determine which branch is most profitable.
Additional information needed: product purchase costs, branch operating expenses and other relevant costs.
*/

/*
-- Limitation 2 — No reasons for pending and cancelled transactions
The dataset records transaction statuses but does not explain why transactions remain pending or become cancelled.
Additional information needed: cancellation reasons, payment failure records, customer complaints and transaction-processing timestamps.
*/

/*
-- Limitation 3 — Limited reporting period
The dataset covers only three months: July to September 2026.
This is insufficient to establish long-term seasonal patterns or make reliable annual comparisons.
Additional information needed: at least 12 months of comparable transaction records.
*/

