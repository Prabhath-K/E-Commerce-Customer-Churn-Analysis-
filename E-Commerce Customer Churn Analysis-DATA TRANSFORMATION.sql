# Rename the column "PreferedOrderCat" to "PreferredOrderCat". 
# Rename the column "HourSpendOnApp" to "HoursSpentOnApp".
ALTER TABLE customer_churn RENAME COLUMN PreferedOrderCat TO PreferredOrderCat;
# DATA TRANSFORMATION
ALTER TABLE customer_churn RENAME COLUMN HourSpendOnApp TO HoursSpentOnApp;
SELECT * FROM customer_churn;

#Create a new column named ‘ComplaintReceived’ with values "Yes" if the corresponding value in the ‘Complain’ is 1, and "No" otherwise. 
ALTER TABLE customer_churn ADD COLUMN ComplaintReceived ENUM('Yes','No');
UPDATE customer_churn SET ComplaintReceived=CASE
WHEN Complain = 1 THEN 'Yes'
ELSE 'No'
END;
# Create a new column named 'ChurnStatus'. Set its value to “Churned” if the corresponding value in the 'Churn' column is 1, else assign “Active”.
ALTER TABLE customer_churn ADD COLUMN ChurnStatus VARCHAR(30);
UPDATE customer_churn SET ChurnStatus = CASE
WHEN Churn=1 THEN 'Churned'
ELSE 'Active'
END;
SELECT Churn,ChurnStatus FROM customer_churn;
# Drop the columns "Churn" and "Complain" from the table. 
ALTER TABLE customer_churn
DROP COLUMN Complain,
DROP COLUMN Churn;