=========================================================
PROJECT: Hospital Patient Analytics & Billing Insights
AUTHOR: Subiksha
TOOLS USED: SQL, Excel, Power BI
DATA SIZE: ~55,000 Records
========================================================= 


=========================================================
COLUMN MAPPING
=========================================================

c1  - Patient Name
c2  - Age
c3  - Gender
c4  - Blood Type
c5  - Medical Condition
c6  - Admission Date
c7  - Hospital Name
c8  - Billing Amount
c9  - Room Number
c10 - Admission Type
c11 - Discharge Date
c12 - Test Results
c13 - Length of Stay
c14 - Age Group

========================================================= 


=========================================================
PHASE 1 – DATA VALIDATION
=========================================================

1. Total record count
SELECT COUNT(*) AS total_records
FROM hospital_data;

2. Check unique admission types
SELECT DISTINCT c10 AS admission_type
FROM hospital_data
WHERE c10 != 'Admission Type';


=========================================================
PHASE 2 – DATA CLEANING & STANDARDIZATION
========================================================= 

1.  Clean billing amount (remove currency symbols)
SELECT 
    CAST(REPLACE(REPLACE(c8,'?',''),',','') AS REAL) AS billing_amount_cleaned
FROM hospital_data
WHERE c8 != 'Billing Amount';

2. Validate length of stay
SELECT 
    MIN(c13) AS min_stay,
    MAX(c13) AS max_stay,
    ROUND(AVG(c13),2) AS avg_stay
FROM hospital_data;


=========================================================
PHASE 3 – BUSINESS LOGIC
=========================================================

1. Categorize stay duration
SELECT 
    c13 AS length_of_stay,
    CASE
        WHEN c13 < 7 THEN 'Short Stay'
        WHEN c13 BETWEEN 7 AND 14 THEN 'Medium Stay'
        ELSE 'Long Stay'
    END AS stay_category
FROM hospital_data
WHERE c13 IS NOT NULL;

2. Age group distribution validation
SELECT 
    c14 AS age_group,
    COUNT(*) AS patient_count
FROM hospital_data
GROUP BY c14;


=========================================================
PHASE 4 – CORE ANALYTICAL INSIGHTS
========================================================= 

1.  Average stay by admission type
SELECT 
    c10 AS admission_type,
    ROUND(AVG(c13),2) AS avg_stay
FROM hospital_data
WHERE c10 != 'Admission Type'
GROUP BY c10;


2.  Patient count by medical condition
SELECT 
    c5 AS medical_condition,
    COUNT(*) AS patient_count
FROM hospital_data
GROUP BY c5
ORDER BY patient_count DESC;


3.  Total billing by admission type
SELECT 
    c10 AS admission_type,
    ROUND(
        SUM(CAST(REPLACE(REPLACE(c8,'?',''),',','') AS REAL)),2
    ) AS total_billing
FROM hospital_data
WHERE c8 != 'Billing Amount'
GROUP BY c10;


=========================================================
PHASE 5 – EXTENDED BUSINESS ANALYSIS
====================================================================

1.  Average billing by age group
SELECT 
    c14 AS age_group,
    ROUND(AVG(CAST(REPLACE(REPLACE(c8,'?',''),',','') AS REAL)),2) AS avg_billing
FROM hospital_data
WHERE c8 != 'Billing Amount'
GROUP BY c14;


2.  Patient distribution by gender
SELECT 
    c3 AS gender,
    COUNT(*) AS patient_count
FROM hospital_data
GROUP BY c3;


3.  Admission type vs patient volume
SELECT 
    c10 AS admission_type,
    COUNT(*) AS patient_count
FROM hospital_data
GROUP BY c10;


4.  Medical condition vs average stay duration
SELECT 
    c5 AS medical_condition,
    ROUND(AVG(c13),2) AS avg_stay
FROM hospital_data
GROUP BY c5
ORDER BY avg_stay DESC;


=========================================================
PHASE 6 – HOSPITAL PERFORMANCE ANALYSIS
====================================================================

1.  Top 5 hospitals by revenue
SELECT 
    c7 AS hospital_name,
    ROUND(
        SUM(CAST(REPLACE(REPLACE(c8,'?',''),',','') AS REAL)),2
    ) AS total_revenue
FROM hospital_data
WHERE c8 != 'Billing Amount'
GROUP BY c7
ORDER BY total_revenue DESC
LIMIT 5;


2.  Top 5 hospitals by patient volume
SELECT 
    c7 AS hospital_name,
    COUNT(*) AS patient_count
FROM hospital_data
GROUP BY c7
ORDER BY patient_count DESC
LIMIT 5;


=========================================================
PHASE 7 – ADVANCED SQL (SUBQUERIES)
====================================================================

1. Patients with above-average billing
SELECT *
FROM hospital_data
WHERE CAST(REPLACE(REPLACE(c8,'?',''),',','') AS REAL) >
(
    SELECT AVG(CAST(REPLACE(REPLACE(c8,'?',''),',','') AS REAL))
    FROM hospital_data
    WHERE c8 != 'Billing Amount'
);


2.  Hospitals with above-average patient load
SELECT 
    c7 AS hospital_name,
    COUNT(*) AS patient_count
FROM hospital_data
GROUP BY c7
HAVING COUNT(*) >
(
    SELECT AVG(patient_total)
    FROM (
        SELECT COUNT(*) AS patient_total
        FROM hospital_data
        GROUP BY c7
    )
);


=========================================================
PHASE 8 – STAY CATEGORY DISTRIBUTION
====================================================================

1.  Stay category distribution
SELECT 
    CASE
        WHEN c13 < 7 THEN 'Short Stay'
        WHEN c13 BETWEEN 7 AND 14 THEN 'Medium Stay'
        ELSE 'Long Stay'
    END AS stay_category,
    COUNT(*) AS patient_count
FROM hospital_data
GROUP BY stay_category;


=========================================================
BUSINESS INSIGHTS SUMMARY
=========================================================

• Emergency admissions drive higher patient inflow
• Long-stay patients significantly increase hospital resource usage
• Certain hospitals dominate patient and billing volume
• Adult and senior patients form majority admission groups
• Billing cost varies strongly by admission type and medical condition

=======================================================================
