# Data Exploration and Analysis
 
# Retrieve the count of churned and active customers from the dataset. 
SELECT
	COUNT(CASE WHEN ChurnStatus ='Churned' THEN 1 END) AS ChurnedCustomer,
    COUNT(CASE WHEN ChurnStatus = 'Active' THEN 1 END ) AS ActiveCustomer
    FROM customer_churn;
#Display the average tenure and total cashback amount of customers who churned.
SELECT AVG(Tenure) AS AverageTenure,SUM(CashbackAmount) AS Total_Cashback_Amount FROM customer_churn WHERE ChurnStatus='Churned';
 # Determine the percentage of churned customers who complained
SELECT 
    ROUND(COUNT(CASE WHEN ComplaintReceived = 'Yes' THEN 1 END))
    * 100.0 / COUNT(*) AS Pecentage_of_complaint
FROM customer_churn
WHERE ChurnStatus = 'Churned';
# Identify the city tier with the highest number of churned customers whose preferred order category is Laptop & Accessory. 
SELECT CityTier, COUNT(*) AS ChurnedCustomers
FROM customer_churn
WHERE ChurnStatus = 'Churned'
    AND PreferredOrderCat = 'Laptop & Accessory'
GROUP BY CityTier
ORDER BY ChurnedCustomers DESC
LIMIT 1;
# Identify the most preferred payment mode among active customers
SELECT PreferredPaymentMode,COUNT(PreferredPaymentMode) FROM customer_churn WHERE ChurnStatus='Active' GROUP BY PreferredPaymentMode ORDER BY COUNT(PreferredPaymentMode) DESC LIMIT 1;
#Calculate the total order amount hike from last year for customers who are single and prefer mobile phones for ordering.  
SELECT SUM(OrderAmountHikeFromLastYear) AS TotalOrderAmountHike
FROM customer_churn
WHERE MaritalStatus = 'Single'
AND PreferredOrderCat = 'Mobile Phone';

# Find the average number of devices registered among customers who used UPI as their preferred payment mode. 
SELECT AVG(NumberOfDeviceRegistered) FROM customer_churn WHERE PreferredPaymentMode='UPI';
# Determine the city tier with the highest number of customers. 
SELECT COUNT(CustomerID) AS Number_of_customers,CityTier AS CityTier FROM customer_churn GROUP BY CityTier ORDER BY COUNT(CustomerID) DESC LIMIT 1;
 #Identify the gender that utilized the highest number of coupons.
 SELECT Gender,SUM(CouponUsed) AS TotalCoupons FROM customer_churn GROUP BY Gender ORDER BY TotalCoupons DESC LIMIT 1;
# List the number of customers and the maximum hours spent on the app in each preferred order category.
SELECT PreferredOrderCat,COUNT(CustomerID) AS number_of_customers,MAX(HoursSpentOnApp) FROM customer_churn GROUP BY PreferredOrderCat;
# Calculate the total order count for customers who prefer using credit cards and have the maximum satisfaction score. 
SELECT SUM(OrderCount) AS Total_order_count
FROM customer_churn
WHERE PreferredPaymentMode = 'Credit Card'
AND SatisfactionScore = (
    SELECT MAX(SatisfactionScore)
    FROM customer_churn
);
#What is the average satisfaction score of customers who have complained?
SELECT AVG(SatisfactionScore) AS AVERAGE_SATISFACTION_SCORE FROM customer_churn WHERE ComplaintReceived='Yes';
# List the preferred order category among customers who used more than 5 coupons. 
SELECT DISTINCT PreferredOrderCat FROM customer_churn WHERE CouponUsed>5;
# List the top 3 preferred order categories with the highest average cashback amount.
SELECT PreferredOrderCat,AVG(CashbackAmount) AS Average_Cashback FROM customer_churn GROUP BY PreferredOrderCat ORDER BY Average_Cashback DESC LIMIT 3;
# Find the preferred payment modes of customers whose average tenure is 10 months and have placed more than 500 orders. 
SELECT PreferredPaymentMode,
       AVG(Tenure) AS AverageTenure,
       SUM(OrderCount) AS TotalOrders
FROM customer_churn
GROUP BY PreferredPaymentMode
HAVING AVG(Tenure) = 10
AND SUM(OrderCount) > 500;

# Categorize customers based on their distance from the warehouse to home such as 'Very Close Distance' for distances <=5km, 'Close Distance' for <=10km, 'Moderate Distance' for <=15km, and 'Far Distance' for >15km. Then, display the churn status breakdown for each distance category. 
SELECT 
    CASE
        WHEN WarehouseToHome <= 5 THEN 'Very Close Distance'
        WHEN WarehouseToHome <= 10 THEN 'Close Distance'
        WHEN WarehouseToHome <= 15 THEN 'Moderate Distance'
        ELSE 'Far Distance'
    END AS DistanceCategory,
    ChurnStatus,
    COUNT(*) AS TotalCustomers
FROM customer_churn
GROUP BY DistanceCategory, ChurnStatus;
        
#List the customer’s order details who are married, live in City Tier-1, and their 
#order counts are more than the average number of orders placed by all 
#customers. 
SELECT MaritalStatus FROM customer_churn;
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

CREATE TABLE customer_returns(ReturnID INT PRIMARY KEY,CustomerID INT,FOREIGN KEY(CustomerID) REFERENCES customer_churn(CustomerID),ReturnDate DATE,RefundAmount NUMERIC(8,2));
INSERT INTO customer_returns(ReturnID,CustomerID,ReturnDate,RefundAmount)VALUES(1001,50022,'2023-01-01',2130),(1002,50316,'2023-01-23',2000),(1003,51099,'2023-02-14',2290);
INSERT INTO customer_returns(ReturnID,CustomerID,ReturnDate,RefundAmount)VALUES(1004,52321,'2023-03-08',2510),(1005,52928,'2023-03-20',3000),(1006,53749,'2023-04-17',1740);
INSERT INTO customer_returns(ReturnID,CustomerID,ReturnDate,RefundAmount)VALUES(1007,54206,'2023-04-21',3250),(1008,54838,'2023-04-30',1990);
SELECT * FROM customer_returns;
# Display the return details along with the customer details of those who have churned and have made complaints.
SELECT r.ReturnID ,c.CustomerID,c.ChurnStatus,c.ComplaintReceived  FROM customer_returns r INNER JOIN customer_churn c ON r.CustomerID=c.CustomerID WHERE ChurnStatus='Churned' AND ComplaintReceived='Yes';
