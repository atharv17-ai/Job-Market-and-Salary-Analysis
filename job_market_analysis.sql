-- Create a database for the Job Market Analysis project
CREATE DATABASE job_market_analysis;

-- Select the database to work with
USE job_market_analysis;


-- Create a table to store Data Analyst job postings
CREATE TABLE jobs (
    job_title VARCHAR(255),
    company VARCHAR(255),
    experience VARCHAR(100),
    min_exp DECIMAL(4,1),
    max_exp DECIMAL(4,1),
    salary VARCHAR(100),
    base_salary BIGINT,
    max_salary BIGINT,
    location VARCHAR(255),
    job_listed VARCHAR(100),
    posted_in VARCHAR(100),
    rating DECIMAL(2,1),
    reviews_count INT,
    details TEXT,
    salary_data_provider VARCHAR(100),
    salary_range BIGINT,
    experience_level VARCHAR(50)
);

-- Check whether the table was created
DESCRIBE jobs;


-- Create a temporary table where all columns accept text
CREATE TABLE jobs_staging (
    job_title TEXT,
    company TEXT,
    experience TEXT,
    min_exp TEXT,
    max_exp TEXT,
    salary TEXT,
    base_salary TEXT,
    max_salary TEXT,
    location TEXT,
    job_listed TEXT,
    posted_in TEXT,
    rating TEXT,
    reviews_count TEXT,
    details LONGTEXT,
    salary_data_provider TEXT,
    salary_range TEXT,
    experience_level TEXT
);


-- Clear the main table before inserting data
TRUNCATE TABLE jobs;

-- Transfer data from staging table to main table
-- Convert empty numeric values into NULL

INSERT INTO jobs (
    job_title, company, experience, min_exp, max_exp,
    salary, base_salary, max_salary, location,
    job_listed, posted_in, rating, reviews_count,
    details, salary_data_provider, salary_range,
    experience_level
)
SELECT
    job_title,
    company,
    experience,
    CAST(NULLIF(TRIM(min_exp), '') AS DECIMAL(4,1)),
    CAST(NULLIF(TRIM(max_exp), '') AS DECIMAL(4,1)),
    salary,
    CAST(NULLIF(TRIM(base_salary), '') AS SIGNED),
    CAST(NULLIF(TRIM(max_salary), '') AS SIGNED),
    location,
    job_listed,
    posted_in,
    CAST(NULLIF(TRIM(rating), '') AS DECIMAL(2,1)),
    CAST(NULLIF(TRIM(reviews_count), '') AS SIGNED),
    details,
    salary_data_provider,
    CAST(NULLIF(TRIM(salary_range), '') AS SIGNED),
    experience_level
FROM jobs_staging;



-- Allow decimal-formatted values in numeric columns
ALTER TABLE jobs
MODIFY base_salary DECIMAL(20,2),
MODIFY max_salary DECIMAL(20,2),
MODIFY salary_range DECIMAL(20,2),
MODIFY reviews_count DECIMAL(20,2);
-- Transfer data from staging table to main table
-- Convert blank values into NULL
-- Convert decimal-formatted numbers into whole numbers

INSERT INTO jobs (
    job_title, company, experience, min_exp, max_exp,
    salary, base_salary, max_salary, location,
    job_listed, posted_in, rating, reviews_count,
    details, salary_data_provider, salary_range,
    experience_level
)
SELECT
    job_title,
    company,
    experience,
    CAST(NULLIF(TRIM(min_exp), '') AS DECIMAL(4,1)),
    CAST(NULLIF(TRIM(max_exp), '') AS DECIMAL(4,1)),
    salary,
    CAST(NULLIF(TRIM(base_salary), '') AS DECIMAL(20,0)),
    CAST(NULLIF(TRIM(max_salary), '') AS DECIMAL(20,0)),
    location,
    job_listed,
    posted_in,
    CAST(NULLIF(TRIM(rating), '') AS DECIMAL(2,1)),
    CAST(NULLIF(TRIM(reviews_count), '') AS DECIMAL(20,0)),
    details,
    salary_data_provider,
    CAST(NULLIF(TRIM(salary_range), '') AS DECIMAL(20,0)),
    experience_level
FROM jobs_staging;


SELECT COUNT(*) AS staging_records
FROM jobs_staging;

SELECT base_salary, max_salary, salary_range
FROM jobs_staging
LIMIT 10;

SELECT COUNT(*) AS main_records
FROM jobs;



SELECT COUNT(*) AS total_records FROM jobs;

-- Check total records and missing salary values
SELECT
    COUNT(*) AS total_jobs,
    SUM(base_salary IS NULL) AS missing_base_salary,
    SUM(max_salary IS NULL) AS missing_max_salary
FROM jobs;


-- Count job postings for each job title
SELECT
    job_title,
    COUNT(*) AS total_jobs
FROM jobs
GROUP BY job_title
ORDER BY total_jobs DESC
LIMIT 10;


-- Find the companies with the most job postings
SELECT
    company,
    COUNT(*) AS total_jobs
FROM jobs
GROUP BY company
ORDER BY total_jobs DESC
LIMIT 10;


-- Find the top 10 locations by job posting count
SELECT
    location,
    COUNT(*) AS total_jobs
FROM jobs
GROUP BY location
ORDER BY total_jobs DESC
LIMIT 10;


-- Count job postings by experience level
SELECT
    experience_level,
    COUNT(*) AS total_jobs
FROM jobs
WHERE experience_level IS NOT NULL
GROUP BY experience_level
ORDER BY total_jobs DESC;



-- Calculate average salary by experience level
SELECT
    experience_level,
    ROUND(AVG((base_salary + max_salary) / 2), 0) AS average_salary,
    COUNT(*) AS total_jobs
FROM jobs
WHERE base_salary IS NOT NULL
  AND max_salary IS NOT NULL
  AND experience_level IS NOT NULL
GROUP BY experience_level
ORDER BY average_salary DESC;


-- Check experience-level values, including blank and NULL records
SELECT
    COALESCE(NULLIF(TRIM(experience_level), ''), 'Missing') AS experience_level,
    COUNT(*) AS total_salary_records
FROM jobs
WHERE base_salary IS NOT NULL
  AND max_salary IS NOT NULL
GROUP BY COALESCE(NULLIF(TRIM(experience_level), ''), 'Missing')
ORDER BY total_salary_records DESC;

-- Find salary records where base salary is greater than maximum salary
SELECT
    company,
    base_salary,
    max_salary
FROM jobs
WHERE base_salary > max_salary;



-- Calculate average salary using only valid salary ranges
SELECT
    COALESCE(NULLIF(TRIM(experience_level), ''), 'Missing') AS experience_level,

    ROUND(AVG((base_salary + max_salary) / 2), 0) AS average_salary,

    COUNT(*) AS total_jobs

FROM jobs

WHERE base_salary IS NOT NULL
  AND max_salary IS NOT NULL
  AND base_salary <= max_salary

GROUP BY COALESCE(NULLIF(TRIM(experience_level), ''), 'Missing')

ORDER BY average_salary DESC;


-- Calculate average salary for each job title
SELECT
    job_title,
    ROUND(AVG((base_salary + max_salary) / 2), 0) AS average_salary,
    COUNT(*) AS total_jobs
FROM jobs
WHERE base_salary IS NOT NULL
  AND max_salary IS NOT NULL
  AND base_salary <= max_salary
GROUP BY job_title
HAVING COUNT(*) >= 3
ORDER BY average_salary DESC
LIMIT 10;


-- Compare salary ranges by their data provider
SELECT
    salary_data_provider,
    COUNT(*) AS total_jobs,
    ROUND(AVG((base_salary + max_salary) / 2), 0) AS average_salary
FROM jobs
WHERE base_salary IS NOT NULL
  AND max_salary IS NOT NULL
  AND base_salary <= max_salary
GROUP BY salary_data_provider
ORDER BY average_salary DESC;


-- Check the different job listing age values
SELECT
    job_listed,
    COUNT(*) AS total_jobs
FROM jobs
GROUP BY job_listed
ORDER BY total_jobs DESC
LIMIT 15;


-- Categorize job postings based on listing age
SELECT
    CASE
        WHEN CAST(job_listed AS DECIMAL(10,1)) <= 7
            THEN 'Within 7 Days'
        WHEN CAST(job_listed AS DECIMAL(10,1)) <= 30
            THEN '8-30 Days'
        WHEN CAST(job_listed AS DECIMAL(10,1)) <= 90
            THEN '31-90 Days'
        ELSE 'More Than 90 Days'
    END AS listing_period,

    COUNT(*) AS total_jobs

FROM jobs
WHERE job_listed IS NOT NULL
GROUP BY listing_period
ORDER BY total_jobs DESC;


-- Find highly rated companies with sufficient reviews
SELECT
    company,
    ROUND(AVG(rating), 2) AS average_rating,
    SUM(reviews_count) AS total_reviews
FROM jobs
WHERE rating IS NOT NULL
GROUP BY company
HAVING AVG(rating) >= 4.5
   AND SUM(reviews_count) >= 20
ORDER BY average_rating DESC, total_reviews DESC
LIMIT 10;


-- Count jobs according to minimum experience required
SELECT
    min_exp,
    COUNT(*) AS total_jobs
FROM jobs
WHERE min_exp IS NOT NULL
GROUP BY min_exp
ORDER BY min_exp;


-- Find how many jobs do not disclose salary
SELECT
    COUNT(*) AS jobs_without_salary
FROM jobs
WHERE base_salary IS NULL
   OR max_salary IS NULL;
   
   
   -- Find companies with the highest average salary midpoint
SELECT
    company,
    ROUND(AVG((base_salary + max_salary) / 2), 0) AS average_salary,
    COUNT(*) AS total_jobs
FROM jobs
WHERE base_salary IS NOT NULL
  AND max_salary IS NOT NULL
  AND base_salary <= max_salary
GROUP BY company
HAVING COUNT(*) >= 2
ORDER BY average_salary DESC
LIMIT 10;

-- Compare average salaries across locations
SELECT
    location,
    ROUND(AVG((base_salary + max_salary) / 2), 0) AS average_salary,
    COUNT(*) AS total_jobs
FROM jobs
WHERE base_salary IS NOT NULL
  AND max_salary IS NOT NULL
  AND base_salary <= max_salary
GROUP BY location
HAVING COUNT(*) >= 5
ORDER BY average_salary DESC
LIMIT 10;



-- Find average company ratings for each location
SELECT
    location,
    ROUND(AVG(rating), 2) AS average_rating,
    COUNT(*) AS total_jobs
FROM jobs
WHERE rating IS NOT NULL
GROUP BY location
HAVING COUNT(*) >= 5
ORDER BY average_rating DESC
LIMIT 10;


-- Find companies with the highest number of reviews
SELECT
    company,
    SUM(reviews_count) AS total_reviews
FROM jobs
WHERE reviews_count IS NOT NULL
GROUP BY company
ORDER BY total_reviews DESC
LIMIT 10;


-- Categorize jobs based on their average salary midpoint
SELECT
    CASE
        WHEN (base_salary + max_salary) / 2 < 500000
            THEN 'Below 5 LPA'
        WHEN (base_salary + max_salary) / 2 < 1000000
            THEN '5-10 LPA'
        WHEN (base_salary + max_salary) / 2 < 1500000
            THEN '10-15 LPA'
        WHEN (base_salary + max_salary) / 2 < 2000000
            THEN '15-20 LPA'
        ELSE 'Above 20 LPA'
    END AS salary_category,
    COUNT(*) AS total_jobs
FROM jobs
WHERE base_salary IS NOT NULL
  AND max_salary IS NOT NULL
  AND base_salary <= max_salary
GROUP BY salary_category
ORDER BY total_jobs DESC;



-- Generate an overall summary of the job dataset
SELECT
    COUNT(*) AS total_jobs,
    COUNT(DISTINCT company) AS total_companies,
    COUNT(DISTINCT location) AS total_locations,
    ROUND(AVG(rating), 2) AS average_rating,
    SUM(base_salary IS NOT NULL) AS jobs_with_salary,
    SUM(base_salary IS NULL) AS jobs_without_salary
FROM jobs;


-- Check salary records by experience level
-- Exclude missing salaries and invalid salary ranges

SELECT
    COALESCE(
        NULLIF(TRIM(experience_level), ''),
        'Missing'
    ) AS experience_level,

    COUNT(*) AS total_records,

    ROUND(
        AVG((base_salary + max_salary) / 2),
        0
    ) AS average_salary

FROM jobs

WHERE base_salary IS NOT NULL
  AND max_salary IS NOT NULL
  AND base_salary <= max_salary

GROUP BY experience_level
ORDER BY average_salary DESC;


