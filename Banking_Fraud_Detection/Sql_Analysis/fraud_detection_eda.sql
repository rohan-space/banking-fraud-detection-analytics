#total number of transactions
use fraud_detection;
select count(*) from transactions_cleaned;

#name and properties of columns
DESCRIBE transactions_cleaned;

#displaying first 10 records
select * from transactions_cleaned limit 10;

#displaying total number of fraud transactions
select
isFraud,
count(*) as transaction_count
from transactions_cleaned
group by isFraud;



#1. What is the overall fraud situation in the bank's transaction dataset?
SELECT
    COUNT(*) AS total_transactions,
    SUM(isFraud) AS total_fraud_transactions,
    COUNT(*) - SUM(isFraud) AS legitimate_transactions,
    ROUND(SUM(isFraud) * 100.0 / COUNT(*), 4) AS fraud_percentage,
    ROUND(SUM(amount), 2) AS total_transaction_amount,
    ROUND(SUM(CASE WHEN isFraud = 1 THEN amount ELSE 0 END), 2) AS total_fraud_amount
FROM transactions_cleaned;



#2. which transaction types have the highest fraud?

select
type, 
count(*) as total_transactions,
SUM(isFraud) as Fraud_transactions,
round(SUM(isFraud)*100.0/count(*),2) as fraud_percentage,
ROUND(SUM(amount), 2) AS total_transaction_amount,
ROUND(SUM(CASE WHEN isFraud = 1 THEN amount ELSE 0 END), 2) AS total_fraud_amount
 from transactions_cleaned
 group by type
 order by Fraud_transactions  desc;


#3. How much money is involved in fraudulent transactions?

SELECT
    COUNT(*) AS total_fraud_transactions,
    ROUND(SUM(amount), 2) AS total_fraud_amount,
    ROUND(AVG(amount), 2) AS average_fraud_amount,
    ROUND(MIN(amount), 2) AS minimum_fraud_amount,
    ROUND(MAX(amount), 2) AS maximum_fraud_amount
FROM transactions_cleaned
WHERE isFraud = 1;


#5. Which accounts are involved in fraudulent transactions?

select
step,
nameOrig as sender_account,
nameDest as receiver_account,
type as transaction_type,
amount as fraud_amount
from transactions_cleaned
where isFraud=1
order by amount desc
limit 20;


#6. Which sender accounts are repeatedly involved in fraud?

select nameOrig as sender_account,
count(*) as fraud_count,
round(sum(amount),2) as total_fraud_amount,
round(avg(amount),2) as average_fraud_amount,
max(amount) as highest_fraud_amount
from transactions_cleaned
where isFraud=1
group by nameOrig
order by fraud_count desc, total_fraud_amount desc;


#7. Which receiver accounts receive fraudulent money repeatedly?

select
nameDest as receiver_account,
count(*) as fraud_count,
round(sum(amount),2) as total_fraud_amount_received,
round(avg(amount),2) as average_fraud_amount_received,
max(amount) as highest_fraud_amount_received
from transactions_cleaned
where isFraud=1
group by nameDest
order by fraud_count desc, total_fraud_amount_received desc;

##C410033330 received 2 fraudulent amounts##


#8. During which hours of the simulation are fraudulent transactions occuring?

select
step,
count(*) as fraud_count,
round(sum(amount),2) as total_fraud_hourly,
round(avg(amount),2) as average_fraud_hourly,
max(amount) as highest_fraud_hourly
from transactions_cleaned
where isFraud=1
group by step
order by fraud_count desc, total_fraud_hourly desc;


#9. Are fraudulent transactions mostly small,medium 
#   or hgh-value transactions(range idea of transactions)?

SELECT
    CASE
        WHEN amount < 100000 THEN 'Low'
        WHEN amount BETWEEN 100000 AND 500000 THEN 'Medium'
        ELSE 'High'
    END AS amount_category,
    COUNT(*) AS fraud_transactions,
    ROUND(SUM(amount), 2) AS total_fraud_amount,
    ROUND(AVG(amount), 2) AS average_fraud_amount
FROM transactions_cleaned
WHERE isFraud = 1
GROUP BY amount_category
ORDER BY fraud_transactions DESC;


#10. Do fraudulent transactions show unusual diff b/w sender's old balance,
#    new balance and transaction amount?

SELECT
    type,
    COUNT(*) AS fraud_transactions,
    ROUND(SUM(amount), 2) AS total_fraud_amount,
    ROUND(SUM(oldbalanceOrg - newbalanceOrig), 2) AS total_sender_balance_change,
    ROUND(SUM(amount - (oldbalanceOrg - newbalanceOrig)), 2) AS total_balance_difference,
    ROUND(AVG(amount - (oldbalanceOrg - newbalanceOrig)), 2) AS average_balance_difference
FROM transactions_cleaned
WHERE isFraud = 1
GROUP BY type
ORDER BY average_balance_difference DESC;


#11. How do receiver balances change when fraudulent transactions occur?

SELECT
    type,
    COUNT(*) AS fraud_transactions,
    ROUND(SUM(amount), 2) AS total_fraud_amount,
    ROUND(SUM(newbalanceDest - oldbalanceDest), 2) AS total_receiver_balance_change,
    ROUND(SUM((newbalanceDest - oldbalanceDest) - amount), 2) AS total_balance_difference,
    ROUND(AVG((newbalanceDest - oldbalanceDest) - amount), 2) AS average_balance_difference
FROM transactions_cleaned
WHERE isFraud = 1
GROUP BY type
ORDER BY average_balance_difference DESC;

#checking balance difference for fraud 'TRANSFER' type payment

SELECT
    nameOrig,
    nameDest,
    amount,
    oldbalanceDest,
    newbalanceDest,
    (newbalanceDest - oldbalanceDest) AS receiver_balance_change,
    ((newbalanceDest - oldbalanceDest) - amount) AS balance_difference
FROM transactions_cleaned
WHERE isFraud = 1
AND type = 'TRANSFER'
ORDER BY balance_difference ASC;

SELECT
    nameOrig,
    nameDest,
    amount,
    oldbalanceDest,
    newbalanceDest,
    (newbalanceDest - oldbalanceDest) AS receiver_balance_change,
    ((newbalanceDest - oldbalanceDest) - amount) AS balance_difference
FROM transactions_cleaned
WHERE isFraud = 1
AND type = 'CASH_OUT'
ORDER BY balance_difference ASC;


#checking total number/count of negative and positive balance differences

SELECT
    CASE
        WHEN (newbalanceDest - oldbalanceDest) - amount < 0
            THEN 'Negative Difference'
        WHEN (newbalanceDest - oldbalanceDest) - amount > 0
            THEN 'Positive Difference'
        ELSE 'Zero Difference'
    END AS balance_difference_type,
    COUNT(*) AS transaction_count,
    ROUND(AVG((newbalanceDest - oldbalanceDest) - amount), 2) AS average_difference
FROM transactions_cleaned
WHERE isFraud = 1
AND type = 'TRANSFER'
GROUP BY balance_difference_type;


SELECT
    CASE
        WHEN (newbalanceDest - oldbalanceDest) - amount < 0
            THEN 'Negative Difference'
        WHEN (newbalanceDest - oldbalanceDest) - amount > 0
            THEN 'Positive Difference'
        ELSE 'Zero Difference'
    END AS balance_difference_type,
    COUNT(*) AS transaction_count,
    ROUND(AVG((newbalanceDest - oldbalanceDest) - amount), 2) AS average_difference
FROM transactions_cleaned
WHERE isFraud = 1
AND type = 'CASH_OUT'
GROUP BY balance_difference_type;