# E-Commerce Customer Churn Analysis | MySQL

## Project overview
This project investigates customer churn in an e-commerce dataset using SQL. The workflow prepares customer records, transforms binary indicators into readable categories, and answers business questions about tenure, payment preferences, complaints, orders, cashback and returns.

## Contents
- [Data cleaning](#1-data-cleaning)
- [Data transformation](#2-data-transformation)
- [Data exploration and analysis](#3-data-exploration-and-analysis)
- [Business insights and limitations](#4-business-insights-and-limitations)

## Environment and execution order
Use MySQL 8.0+ (for `RENAME COLUMN`) and a SQL client such as MySQL Workbench. Run the cleaning script first, transformation second, and exploration last in the same database. The uploaded scripts use `E_commerce`; the assignment calls it `ecomm`. Use one consistent name throughout.

| File | Purpose |
| --- | --- |
| `E-Commerce Customer Churn Analysis_DATA_CLEANING.sql` | Create and populate the table; clean values |
| `E-Commerce Customer Churn Analysis-DATA TRANSFORMATION.sql` | Rename columns and create readable statuses |
| `E-Commerce_Customer_Churn_Analysis-Data Exploration.sql` | Answer analytical questions and join returns |

**Documentation and verification:** This README follows the uploaded SQL and assignment, with explicitly identified corrections. Numerical results below were calculated from the embedded INSERT records using an in-memory SQLite database with equivalent cleaning and analytical logic; they are not a MySQL execution log. SQL examples target MySQL. Apply the corrections in the source scripts before running them. The original files have not been modified.

# 1. Data cleaning

## 1.1 Create the database and load customer records

```sql
CREATE DATABASE E_commerce;
USE E_commerce;
CREATE TABLE customer_churn(
    CustomerID                  INT  PRIMARY KEY,
    Churn                       BIT,
    Tenure                      INT,
    PreferredLoginDevice        VARCHAR(20),
    CityTier                    INT,
    WarehouseToHome             INT,
    PreferredPaymentMode        VARCHAR(20),
    Gender                      ENUM('Male','Female'),
    HourSpendOnApp              INT,
    NumberOfDeviceRegistered    INT,
    PreferedOrderCat            VARCHAR(20),
    SatisfactionScore           INT,
    MaritalStatus               VARCHAR(10),
    NumberOfAddress             INT,
    Complain                    BIT,
    OrderAmountHikeFromlastYear INT,
    CouponUsed                  INT,
    OrderCount                  INT,
    DaySinceLastOrder           INT,
    CashbackAmount              INT
    );
```

`CREATE DATABASE` creates the database; `USE` selects it. `CREATE TABLE` defines the schema and `PRIMARY KEY` enforces unique, non-null customer IDs. `INT` stores whole numbers, `BIT` stores binary flags, `VARCHAR` stores text and `ENUM` restricts gender values. The original `INSERT INTO ... VALUES` statement loads the records, including SQL NULL values. `SELECT *` previews the table without modifying it. `SET SQL_SAFE_UPDATES = 0` permits updates and deletes that do not filter by a key; review each WHERE clause carefully and restore safe updates afterwards.

**Result:** 5,630 records and 20 columns loaded. The complete INSERT statement is in the cleaning script; it is not duplicated here.

## 1.2 — Impute WarehouseToHome using the mean

**Correction:** The uploaded first UPDATE references `@Median_WareHouseToHome` rather than the declared mean variable. Replace it and remove the duplicate imputation at the end. The calculation here precedes outlier deletion, matching the original intended sequence.

```sql
SET @Mean_WarehouseToHome = (SELECT ROUND(AVG(WarehouseToHome)) FROM customer_churn);
UPDATE customer_churn SET WarehouseToHome = @Mean_WarehouseToHome
WHERE WarehouseToHome IS NULL;
```

`AVG` ignores NULL and computes the arithmetic mean; `ROUND` makes it an integer. `SET` saves the scalar result in a session variable. `UPDATE ... WHERE ... IS NULL` fills only missing cells and preserves existing values. This is the assignment’s requested imputation method.

**Result:** 251 missing values replaced with 16; remaining NULL values: 0.

## 1.3 — Impute HourSpendOnApp using the mean

**Correction:** Use `HourSpendOnApp` during cleaning. `HoursSpentOnApp` does not exist until transformation.

```sql
SET @Mean_HourSpendOnApp = (SELECT ROUND(AVG(HourSpendOnApp)) FROM customer_churn);
UPDATE customer_churn SET HourSpendOnApp = @Mean_HourSpendOnApp
WHERE HourSpendOnApp IS NULL;
```

`AVG` ignores NULL and computes the arithmetic mean; `ROUND` makes it an integer. `SET` saves the scalar result in a session variable. `UPDATE ... WHERE ... IS NULL` fills only missing cells and preserves existing values. This is the assignment’s requested imputation method.

**Result:** 255 missing values replaced with 3; remaining NULL values: 0.

## 1.4 — Impute OrderAmountHikeFromlastYear using the mean

```sql
SET @Mean_OrderAmountHikeFromlastYear = (SELECT ROUND(AVG(OrderAmountHikeFromlastYear)) FROM customer_churn);
UPDATE customer_churn SET OrderAmountHikeFromlastYear = @Mean_OrderAmountHikeFromlastYear
WHERE OrderAmountHikeFromlastYear IS NULL;
```

`AVG` ignores NULL and computes the arithmetic mean; `ROUND` makes it an integer. `SET` saves the scalar result in a session variable. `UPDATE ... WHERE ... IS NULL` fills only missing cells and preserves existing values. This is the assignment’s requested imputation method.

**Result:** 265 missing values replaced with 16; remaining NULL values: 0.

## 1.5 — Impute DaySinceLastOrder using the mean

```sql
SET @Mean_DaySinceLastOrder = (SELECT ROUND(AVG(DaySinceLastOrder)) FROM customer_churn);
UPDATE customer_churn SET DaySinceLastOrder = @Mean_DaySinceLastOrder
WHERE DaySinceLastOrder IS NULL;
```

`AVG` ignores NULL and computes the arithmetic mean; `ROUND` makes it an integer. `SET` saves the scalar result in a session variable. `UPDATE ... WHERE ... IS NULL` fills only missing cells and preserves existing values. This is the assignment’s requested imputation method.

**Result:** 307 missing values replaced with 5; remaining NULL values: 0.

## 1.6 — Impute Tenure using the mode

```sql
SET @Mode_Tenure = (SELECT Tenure FROM customer_churn WHERE Tenure IS NOT NULL GROUP BY Tenure ORDER BY COUNT(*) DESC LIMIT 1);
UPDATE customer_churn SET Tenure = @Mode_Tenure
WHERE Tenure IS NULL;
```

`WHERE ... IS NOT NULL` excludes missing values; `GROUP BY` groups equal values, `COUNT(*)` measures frequency, `ORDER BY ... DESC` ranks the most frequent first, and `LIMIT 1` chooses the mode. If modes tie, add a secondary sort for reproducibility. `SET` saves the scalar result in a session variable. `UPDATE ... WHERE ... IS NULL` fills only missing cells and preserves existing values. This is the assignment’s requested imputation method.

**Result:** 264 missing values replaced with 1; remaining NULL values: 0.

## 1.7 — Impute CouponUsed using the mode

```sql
SET @Mode_CouponUsed = (SELECT CouponUsed FROM customer_churn WHERE CouponUsed IS NOT NULL GROUP BY CouponUsed ORDER BY COUNT(*) DESC LIMIT 1);
UPDATE customer_churn SET CouponUsed = @Mode_CouponUsed
WHERE CouponUsed IS NULL;
```

`WHERE ... IS NOT NULL` excludes missing values; `GROUP BY` groups equal values, `COUNT(*)` measures frequency, `ORDER BY ... DESC` ranks the most frequent first, and `LIMIT 1` chooses the mode. If modes tie, add a secondary sort for reproducibility. `SET` saves the scalar result in a session variable. `UPDATE ... WHERE ... IS NULL` fills only missing cells and preserves existing values. This is the assignment’s requested imputation method.

**Result:** 256 missing values replaced with 1; remaining NULL values: 0.

## 1.8 — Impute OrderCount using the mode

```sql
SET @Mode_OrderCount = (SELECT OrderCount FROM customer_churn WHERE OrderCount IS NOT NULL GROUP BY OrderCount ORDER BY COUNT(*) DESC LIMIT 1);
UPDATE customer_churn SET OrderCount = @Mode_OrderCount
WHERE OrderCount IS NULL;
```

`WHERE ... IS NOT NULL` excludes missing values; `GROUP BY` groups equal values, `COUNT(*)` measures frequency, `ORDER BY ... DESC` ranks the most frequent first, and `LIMIT 1` chooses the mode. If modes tie, add a secondary sort for reproducibility. `SET` saves the scalar result in a session variable. `UPDATE ... WHERE ... IS NULL` fills only missing cells and preserves existing values. This is the assignment’s requested imputation method.

**Result:** 258 missing values replaced with 2; remaining NULL values: 0.

## 1.9 Remove warehouse distance outliers

```sql
SELECT * FROM customer_churn WHERE WarehouseToHome > 100;
DELETE FROM customer_churn WHERE WarehouseToHome > 100;
```

`SELECT` previews matching rows. `DELETE` permanently removes only rows exceeding 100 km, as required by the assignment. **Result:** 2 rows removed; 5,628 remain.

## 1.10 Standardize Phone to Mobile Phone

```sql
UPDATE customer_churn SET PreferredLoginDevice = 'Mobile Phone'
WHERE PreferredLoginDevice = 'Phone';
```

`WHERE` selects the inconsistent label and `UPDATE` replaces it without changing other categories. This prevents separate groups for equivalent labels. **Result:** 1231 rows standardized. The uploaded script combines the two device/category replacements with CASE expressions; the separate equivalent statements here make each effect clear.

## 1.11 Standardize Mobile to Mobile Phone

```sql
UPDATE customer_churn SET PreferedOrderCat = 'Mobile Phone'
WHERE PreferedOrderCat = 'Mobile';
```

`WHERE` selects the inconsistent label and `UPDATE` replaces it without changing other categories. This prevents separate groups for equivalent labels. **Result:** 808 rows standardized. The uploaded script combines the two device/category replacements with CASE expressions; the separate equivalent statements here make each effect clear.

## 1.12 Standardize CC to Credit Card

```sql
UPDATE customer_churn SET PreferredPaymentMode = 'Credit Card'
WHERE PreferredPaymentMode = 'CC';
```

`WHERE` selects the inconsistent label and `UPDATE` replaces it without changing other categories. This prevents separate groups for equivalent labels. **Result:** 273 rows standardized.

## 1.13 Standardize COD to Cash on Delivery

```sql
UPDATE customer_churn SET PreferredPaymentMode = 'Cash on Delivery'
WHERE PreferredPaymentMode = 'COD';
```

`WHERE` selects the inconsistent label and `UPDATE` replaces it without changing other categories. This prevents separate groups for equivalent labels. **Result:** 365 rows standardized.

## 1.14 Validate cleaning

```sql
SELECT COUNT(*) AS TotalCustomers,
    SUM(WarehouseToHome IS NULL) AS Missing_WarehouseToHome,
    SUM(HourSpendOnApp IS NULL) AS Missing_HourSpendOnApp,
    SUM(OrderAmountHikeFromlastYear IS NULL) AS Missing_OrderAmountHikeFromlastYear,
    SUM(DaySinceLastOrder IS NULL) AS Missing_DaySinceLastOrder,
    SUM(Tenure IS NULL) AS Missing_Tenure,
    SUM(CouponUsed IS NULL) AS Missing_CouponUsed,
    SUM(OrderCount IS NULL) AS Missing_OrderCount
FROM customer_churn;
SELECT DISTINCT PreferredPaymentMode FROM customer_churn;
SELECT COUNT(*) AS Outliers FROM customer_churn WHERE WarehouseToHome > 100;
SET SQL_SAFE_UPDATES = 1;
```

These additional checks are recommended rather than present in the original script. `IS NULL` produces a boolean and `SUM` counts true values in MySQL. Expected: zero missing values in the seven columns, zero distance outliers and no COD or CC labels. Restore safe updates after finishing the transformation updates if your client requires them.

# 2. Data transformation

Transformation changes the structure and readability of the cleaned data without removing customer records.

## 2.1 Rename PreferedOrderCat

```sql
ALTER TABLE customer_churn RENAME COLUMN PreferedOrderCat TO PreferredOrderCat;
```

`ALTER TABLE ... RENAME COLUMN` changes the column name to `PreferredOrderCat` without changing stored values. **Result:** the new name is available for exploration queries.

## 2.2 Rename HourSpendOnApp

```sql
ALTER TABLE customer_churn RENAME COLUMN HourSpendOnApp TO HoursSpentOnApp;
```

`ALTER TABLE ... RENAME COLUMN` changes the column name to `HoursSpentOnApp` without changing stored values. **Result:** the new name is available for exploration queries.

## 2.3 Create ComplaintReceived

```sql
ALTER TABLE customer_churn ADD COLUMN ComplaintReceived ENUM('Yes','No');
UPDATE customer_churn SET ComplaintReceived = CASE WHEN Complain = 1 THEN 'Yes' ELSE 'No' END;
```

`ADD COLUMN` adds a new field. `CASE WHEN` maps binary 1 to Yes and every other value to No; `UPDATE` writes this mapping to every row. The labels make the later filters readable. **Result:**

| ComplaintReceived | Customers |
| --- | --- |
| No | 4024 |
| Yes | 1604 |

## 2.4 Create ChurnStatus

```sql
ALTER TABLE customer_churn ADD COLUMN ChurnStatus VARCHAR(30);
UPDATE customer_churn SET ChurnStatus = CASE WHEN Churn = 1 THEN 'Churned' ELSE 'Active' END;
```

`ADD COLUMN` adds a new field. `CASE WHEN` maps binary 1 to Churned and every other value to Active; `UPDATE` writes this mapping to every row. The labels make the later filters readable. **Result:**

| ChurnStatus | Customers |
| --- | --- |
| Active | 4680 |
| Churned | 948 |

## 2.5 Drop the original binary columns

```sql
SELECT Churn, ChurnStatus, Complain, ComplaintReceived FROM customer_churn;
ALTER TABLE customer_churn DROP COLUMN Complain, DROP COLUMN Churn;
```

First verify the mapping with SELECT (an expanded check compared with the original). `DROP COLUMN` removes the two redundant original fields permanently. **Result:** 20 columns remain; customer count is unchanged.

# 3. Data exploration and analysis

Each SELECT below reads the transformed table without changing stored records. SQL clauses are explained in logical processing order, not necessarily physical execution order.

## Q1. Count churned and active customers

```sql
SELECT
	COUNT(CASE WHEN ChurnStatus ='Churned' THEN 1 END) AS ChurnedCustomer,
    COUNT(CASE WHEN ChurnStatus = 'Active' THEN 1 END ) AS ActiveCustomer
    FROM customer_churn;
```

**How it works and why these commands are used:** CASE returns 1 only when the specified status matches; otherwise it returns NULL. COUNT ignores NULL, so each conditional count measures one status. Both counts appear in a single row. The underlying customer table is unchanged.

**Answer:**

| Churned | Active |
| --- | --- |
| 948 | 4680 |

## Q2. Average tenure and total cashback of churned customers

```sql
SELECT AVG(Tenure) AS AverageTenure,SUM(CashbackAmount) AS Total_Cashback_Amount FROM customer_churn WHERE ChurnStatus='Churned';
```

**How it works and why these commands are used:** WHERE restricts records to churned customers. AVG computes their mean tenure and SUM adds their cashback amounts. These measure customer lifetime and recorded cashback for the churned segment. The underlying customer table is unchanged.

**Answer:**

| Average tenure (months) | Total cashback |
| --- | --- |
| 3.1762 | 152030 |

## Q3. Percentage of churned customers who complained

**Minor improvement:** The submitted query rounds the integer complaint count instead of the final percentage (and misspells the alias). The following equivalent calculation rounds the result to two decimals.

```sql
SELECT ROUND(COUNT(CASE WHEN ComplaintReceived = 'Yes' THEN 1 END) * 100.0 / COUNT(*), 2) AS Percentage_of_complaint
FROM customer_churn WHERE ChurnStatus = 'Churned';
```

**How it works and why these commands are used:** WHERE defines the denominator as churned customers only. Conditional COUNT counts those who complained; COUNT(*) counts the whole filtered group. Multiplying by 100.0 converts the fraction into a percentage. ROUND on the final expression provides two decimal places. The underlying customer table is unchanged.

**Answer:**

| Complaint percentage |
| --- |
| 53.59 |

## Q4. City tier with the most churned Laptop & Accessory customers

```sql
SELECT CityTier, COUNT(*) AS ChurnedCustomers
FROM customer_churn
WHERE ChurnStatus = 'Churned'
    AND PreferredOrderCat = 'Laptop & Accessory'
GROUP BY CityTier
ORDER BY ChurnedCustomers DESC
LIMIT 1;
```

**How it works and why these commands are used:** WHERE applies both conditions using AND. GROUP BY CityTier forms one group per tier. COUNT(*) measures each group; ORDER BY DESC ranks largest first and LIMIT 1 returns the top tier. The underlying customer table is unchanged.

**Answer:**

| City tier | Churned customers |
| --- | --- |
| 3 | 150 |

## Q5. Most preferred payment mode among active customers

```sql
SELECT PreferredPaymentMode,COUNT(PreferredPaymentMode) FROM customer_churn WHERE ChurnStatus='Active' GROUP BY PreferredPaymentMode ORDER BY COUNT(PreferredPaymentMode) DESC LIMIT 1;
```

**How it works and why these commands are used:** WHERE keeps active customers; GROUP BY creates payment-mode groups. COUNT counts the non-null payment labels, ORDER BY DESC ranks the frequencies, and LIMIT 1 selects the most common mode. The underlying customer table is unchanged.

**Answer:**

| Payment mode | Customers |
| --- | --- |
| Debit Card | 1956 |

## Q6. Total order amount hike for single customers preferring mobile phones

```sql
SELECT SUM(OrderAmountHikeFromLastYear) AS TotalOrderAmountHike
FROM customer_churn
WHERE MaritalStatus = 'Single'
AND PreferredOrderCat = 'Mobile Phone';
```

**How it works and why these commands are used:** WHERE requires both Single marital status and Mobile Phone order category. SUM adds the recorded hike values for those customers. This follows the assignment; a sum of individual percentage hikes is not an overall revenue growth rate. The underlying customer table is unchanged.

**Answer:**

| Total recorded hike |
| --- |
| 12177 |

## Q7. Average registered devices among UPI customers

```sql
SELECT AVG(NumberOfDeviceRegistered) FROM customer_churn WHERE PreferredPaymentMode='UPI';
```

**How it works and why these commands are used:** WHERE selects UPI customers, and AVG calculates the arithmetic mean of their registered device counts. The underlying customer table is unchanged.

**Answer:**

| Average devices |
| --- |
| 3.7174 |

## Q8. City tier with the highest number of customers

```sql
SELECT COUNT(CustomerID) AS Number_of_customers,CityTier AS CityTier FROM customer_churn GROUP BY CityTier ORDER BY COUNT(CustomerID) DESC LIMIT 1;
```

**How it works and why these commands are used:** GROUP BY partitions customers by city tier. COUNT(CustomerID) counts unique customer records because the ID is a primary key. ORDER BY DESC and LIMIT 1 select the largest tier. The underlying customer table is unchanged.

**Answer:**

| Customers | City tier |
| --- | --- |
| 3666 | 1 |

## Q9. Gender with the highest coupon usage

```sql
SELECT Gender,SUM(CouponUsed) AS TotalCoupons FROM customer_churn GROUP BY Gender ORDER BY TotalCoupons DESC LIMIT 1;
```

**How it works and why these commands are used:** GROUP BY forms gender groups; SUM adds coupons used rather than counting customers. ORDER BY DESC and LIMIT 1 identify the group with the highest total usage. The underlying customer table is unchanged.

**Answer:**

| Gender | Total coupons |
| --- | --- |
| Male | 5629 |

## Q10. Customer count and maximum app hours by order category

```sql
SELECT PreferredOrderCat,COUNT(CustomerID) AS number_of_customers,MAX(HoursSpentOnApp) FROM customer_churn GROUP BY PreferredOrderCat;
```

**How it works and why these commands are used:** GROUP BY forms order-category groups. COUNT counts customers and MAX returns the greatest recorded hours within each group. MAX does not calculate average usage. The underlying customer table is unchanged.

**Answer:**

| Order category | Customers | Maximum hours |
| --- | --- | --- |
| Fashion | 826 | 5 |
| Grocery | 410 | 4 |
| Laptop & Accessory | 2050 | 5 |
| Mobile Phone | 2078 | 5 |
| Others | 264 | 4 |

## Q11. Total orders for credit card customers with maximum satisfaction

```sql
SELECT SUM(OrderCount) AS Total_order_count
FROM customer_churn
WHERE PreferredPaymentMode = 'Credit Card'
AND SatisfactionScore = (
    SELECT MAX(SatisfactionScore)
    FROM customer_churn
);
```

**How it works and why these commands are used:** The scalar subquery SELECT MAX(SatisfactionScore) determines the highest satisfaction score across the dataset. WHERE retains credit card customers with that score. SUM adds their order counts. The underlying customer table is unchanged.

**Answer:**

| Total orders |
| --- |
| 1122 |

## Q12. Average satisfaction of customers who complained

```sql
SELECT AVG(SatisfactionScore) AS AVERAGE_SATISFACTION_SCORE FROM customer_churn WHERE ComplaintReceived='Yes';
```

**How it works and why these commands are used:** WHERE restricts customers to ComplaintReceived = Yes. AVG calculates the mean satisfaction score for this subset. The underlying customer table is unchanged.

**Answer:**

| Average satisfaction |
| --- |
| 2.9988 |

## Q13. Order categories among customers using more than five coupons

```sql
SELECT DISTINCT PreferredOrderCat FROM customer_churn WHERE CouponUsed>5;
```

**How it works and why these commands are used:** WHERE CouponUsed > 5 filters individual customers; DISTINCT eliminates duplicate category labels. The answer is a list of categories, not a count. The underlying customer table is unchanged.

**Answer:**

| Order category |
| --- |
| Others |
| Laptop & Accessory |
| Fashion |
| Mobile Phone |
| Grocery |

## Q14. Top three order categories by average cashback

```sql
SELECT PreferredOrderCat,AVG(CashbackAmount) AS Average_Cashback FROM customer_churn GROUP BY PreferredOrderCat ORDER BY Average_Cashback DESC LIMIT 3;
```

**How it works and why these commands are used:** GROUP BY creates category groups, AVG computes cashback per group, ORDER BY DESC ranks them, and LIMIT 3 returns the three highest averages. The underlying customer table is unchanged.

**Answer:**

| Order category | Average cashback |
| --- | --- |
| Others | 304.4545 |
| Grocery | 266.2366 |
| Fashion | 210.4031 |

## Q15. Payment modes with average tenure of 10 months and more than 500 orders

```sql
SELECT PreferredPaymentMode,
       AVG(Tenure) AS AverageTenure,
       SUM(OrderCount) AS TotalOrders
FROM customer_churn
GROUP BY PreferredPaymentMode
HAVING AVG(Tenure) = 10
AND SUM(OrderCount) > 500;
```

**How it works and why these commands are used:** GROUP BY groups payment modes. AVG and SUM calculate group-level measures. HAVING filters the aggregated groups (unlike WHERE, which filters individual rows). Exact equality follows the literal assignment; rounding changes the interpretation. The underlying customer table is unchanged.

**Answer:** No rows satisfy the exact condition.

**Optional interpretation:** If tenure means rounded to the nearest whole month, use the following instead. This is not equivalent to exact equality.

```sql
SELECT PreferredPaymentMode,
       AVG(Tenure) AS AverageTenure,
       SUM(OrderCount) AS TotalOrders
FROM customer_churn
GROUP BY PreferredPaymentMode
HAVING ROUND(AVG(Tenure)) = 10
AND SUM(OrderCount) > 500;
```

| Payment mode | Average tenure | Total orders |
| --- | --- | --- |
| Credit Card | 9.7785 | 5409 |
| Debit Card | 9.9481 | 6802 |
| E wallet | 10.1954 | 1849 |

## Q16. Distance categories and churn-status breakdown

**Required correction:** The submitted query groups only by DistanceCategory, omitting the requested churn breakdown. Add ChurnStatus to SELECT and GROUP BY.

```sql
SELECT 
	CASE
		WHEN WarehouseToHome<=5 THEN 'Very close distance'
        WHEN WarehouseToHome<=10 THEN 'Close distance'
        WHEN WarehouseToHome<=15 THEN 'Moderate distance'
        ELSE 'Far distance'
        END AS DistanceCategory,
		ChurnStatus,
        COUNT(*) AS TotalCustomers
        FROM customer_churn
        GROUP BY DistanceCategory, ChurnStatus;
```

**How it works and why these commands are used:** CASE checks thresholds in ascending order and returns the first matching label. GROUP BY both the distance category and ChurnStatus separates active and churned customers within each band. COUNT(*) counts each combination. The underlying customer table is unchanged.

**Answer:**

| Distance category | Churn status | Customers |
| --- | --- | --- |
| Close distance | Active | 1696 |
| Close distance | Churned | 265 |
| Far distance | Active | 1871 |
| Far distance | Churned | 498 |
| Moderate distance | Active | 1106 |
| Moderate distance | Churned | 184 |
| Very close distance | Active | 7 |
| Very close distance | Churned | 1 |

## Q17. Married Tier-1 customers with above-average orders

```sql
SELECT CustomerID,
       MaritalStatus,
       CityTier,
       PreferredOrderCat,
       OrderCount
FROM customer_churn
WHERE MaritalStatus = 'Married'
AND CityTier = 1
AND OrderCount > (
    SELECT AVG(OrderCount)
    FROM customer_churn
);
```

**How it works and why these commands are used:** The scalar subquery AVG(OrderCount) computes the overall average before the outer filters. WHERE requires married status, tier 1 and an order count strictly greater than that average. SELECT projects the requested customer and order fields. The underlying customer table is unchanged.

**Answer:** 576 qualifying customers; overall average orders = 2.9623. First 10 rows shown below (original query has no ORDER BY, so row order is not guaranteed).

| Customer ID | Marital status | City tier | Order category | Orders |
| --- | --- | --- | --- | --- |
| 50049 | Married | 1 | Laptop & Accessory | 6 |
| 50119 | Married | 1 | Laptop & Accessory | 4 |
| 50132 | Married | 1 | Mobile Phone | 7 |
| 50133 | Married | 1 | Others | 3 |
| 50152 | Married | 1 | Fashion | 6 |
| 50180 | Married | 1 | Fashion | 3 |
| 50187 | Married | 1 | Fashion | 9 |
| 50229 | Married | 1 | Laptop & Accessory | 6 |
| 50262 | Married | 1 | Mobile Phone | 12 |
| 50308 | Married | 1 | Mobile Phone | 5 |

## Q18(a). Create and populate the customer returns table

```sql
CREATE TABLE customer_returns(ReturnID INT PRIMARY KEY,CustomerID INT,FOREIGN KEY(CustomerID) REFERENCES customer_churn(CustomerID),ReturnDate DATE,RefundAmount NUMERIC(8,2));
INSERT INTO customer_returns(ReturnID,CustomerID,ReturnDate,RefundAmount)VALUES(1001,50022,'2023-01-01',2130),(1002,50316,'2023-01-23',2000),(1003,51099,'2023-02-14',2290);
INSERT INTO customer_returns(ReturnID,CustomerID,ReturnDate,RefundAmount)VALUES(1004,52321,'2023-03-08',2510),(1005,52928,'2023-03-20',3000),(1006,53749,'2023-04-17',1740);
INSERT INTO customer_returns(ReturnID,CustomerID,ReturnDate,RefundAmount)VALUES(1007,54206,'2023-04-21',3250),(1008,54838,'2023-04-30',1990);
```

`CREATE TABLE` defines a return ID primary key, customer ID foreign key, return date and fixed-precision refund amount (`NUMERIC(8,2)`). The foreign key links each return to an existing customer. `INSERT INTO ... VALUES` adds eight assignment records; unlike the exploration SELECT queries, these commands change the database. `SELECT * FROM customer_returns` verifies the inserted records. **Result:**

| Return ID | Customer ID | Date | Refund amount |
| --- | --- | --- | --- |
| 1001 | 50022 | 2023-01-01 | 2130 |
| 1002 | 50316 | 2023-01-23 | 2000 |
| 1003 | 51099 | 2023-02-14 | 2290 |
| 1004 | 52321 | 2023-03-08 | 2510 |
| 1005 | 52928 | 2023-03-20 | 3000 |
| 1006 | 53749 | 2023-04-17 | 1740 |
| 1007 | 54206 | 2023-04-21 | 3250 |
| 1008 | 54838 | 2023-04-30 | 1990 |

## Q18(b). Return details for churned customers who complained

**Required correction:** The submitted INNER JOIN and filters are correct, but its SELECT list omits ReturnDate and RefundAmount. The expanded projection below returns all customer fields as well as the complete return details.

```sql
SELECT r.ReturnID, r.ReturnDate, r.RefundAmount, c.*
FROM customer_returns r INNER JOIN customer_churn c
ON r.CustomerID = c.CustomerID
WHERE c.ChurnStatus = 'Churned' AND c.ComplaintReceived = 'Yes';
```

`INNER JOIN` matches records with the same CustomerID in both tables. Aliases r and c distinguish the tables. WHERE applies both status conditions, and SELECT returns the return details and customer attributes. No rows are changed. **Answer (key fields shown):**

| Return ID | Customer ID | Return date | Refund amount | Churn status | Complaint |
| --- | --- | --- | --- | --- | --- |
| 1002 | 50316 | 2023-01-23 | 2000 | Churned | Yes |
| 1004 | 52321 | 2023-03-08 | 2510 | Churned | Yes |
| 1006 | 53749 | 2023-04-17 | 1740 | Churned | Yes |

# 4. Business insights and limitations

- The cleaned dataset has 5,628 customers: 4,680 active and 948 churned (16.84% churn rate).
- Complaint analysis can help identify service issues for further investigation. The share of churned customers who complained is not proof that complaints caused churn; compare churn rates among complaining and non-complaining customers before drawing conclusions.
- Payment preferences, order categories and distance segments provide useful starting points for targeted retention analysis. Compare rates rather than only raw counts when group sizes differ.
- Mean/mode imputation may alter distributions. The assignment requires these methods, but production analysis should document missingness and test sensitivity.
- The supplied schema stores cashback as INT. If the original dataset contains decimal cashback values, they cannot be recovered from these INSERT records; DECIMAL is preferable for monetary amounts.
- Ranking queries using LIMIT may return only one of tied groups. Add a deterministic secondary sort or use DENSE_RANK if ties must be preserved.

## Final execution checklist
1. Replace the mismatched warehouse variable and the prematurely renamed app-hours column in the cleaning script; remove duplicate warehouse imputation.
2. Keep the COD and CC standardization statements already present in the latest cleaning file.
3. Keep the transformation logic; ensure safe updates are disabled for its unrestricted UPDATE statements if necessary.
4. Apply the Q16 and Q18(b) corrections and optionally improve Q3 rounding. Keep Q15 exact unless the rounded interpretation is intended.
5. Run the three scripts in sequence on a fresh database and verify the output against this README. Re-enable safe updates after modifications.

## Source materials
Assignment: `Module End Assignment 2_MySQL _ E-Commerce Customer Churn Analysis.pdf` (5 marks cleaning, 3 transformation, 17 exploration). Queries and embedded records: the three uploaded SQL scripts named above. The corrected examples and calculated outputs in this README are documentation, not a claim that the submitted scripts already contain these changes.
