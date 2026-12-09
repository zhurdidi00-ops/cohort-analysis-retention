--- Q1 ---

   




--- Q2 ---
SELECT * FROM cohort_users_raw 
LIMIT 10; 





--- Q3 ---
SELECT * FROM cohort_events_raw 
LIMIT 10; 


--- Q4 ---
WITH  users AS (
 SELECT  
       user_id,
       full_name,
       email,
       country,
       signup_datetime,
       
       CASE 
       	WHEN length(split_part(replace(split_part(trim(signup_datetime),' ',1),'.','-'),
       	'-',
       	1
       )
     ) = 4
        THEN  to_date(replace(split_part(trim(signup_datetime),' ',1),'.','-'),
        'YYYY-MM-DD'
        )
        
        ELSE to_date(replace(split_part(trim(signup_datetime),' ',1),'.','-'),
            'DD-MM-YY'
        )
        END AS signup_timestamp
        FROM cohort_users_raw
        )
        SELECT *
        FROM users;
        



--- Q5 ---
      WITH events AS (
    SELECT
        event_id,
        user_id,
        event_datetime,
        event_type,
        revenue,

        CASE
            WHEN length(
                split_part(
                    replace(split_part(trim(event_datetime), ' ', 1), '.', '-'),
                    '-',
                    1
                )
            ) = 4

            THEN to_date(
                replace(split_part(trim(event_datetime), ' ', 1), '.', '-'),
                'YYYY-MM-DD'
            )

            ELSE to_date(
                replace(split_part(trim(event_datetime), ' ', 1), '.', '-'),
                'DD-MM-YY'
            )

        END AS event_timestamp

    FROM cohort_events_raw
)

SELECT *
FROM events;



--- Q6 ---

WITH users AS (
      SELECT  
       user_id,
       full_name,
       email,
       country,
       signup_datetime,
       promo_signup_flag,
       CASE 
       	WHEN length(split_part(replace(split_part(trim(signup_datetime),' ',1),'.','-'),
       	'-',
       	1
       )
     ) = 4
        THEN  to_date(replace(split_part(trim(signup_datetime),' ',1),'.','-'),
        'YYYY-MM-DD'
        )
        
        ELSE to_date(
            replace(split_part(trim(signup_datetime),' ',1),'.','-'),
            'DD-MM-YY'
            )
           
           END AS signup_timestamp
 
        FROM cohort_users_raw
),

events AS (
        SELECT
        event_id,
        user_id,
        event_datetime,
        event_type,
        revenue,

        CASE
            WHEN length(
                split_part(
                    replace(split_part(trim(event_datetime), ' ', 1), '.', '-'),
                    '-',
                    1
                )
            ) = 4

            THEN to_date(
                replace(split_part(trim(event_datetime), ' ', 1), '.', '-'),
                'YYYY-MM-DD'
            )

            ELSE to_date(
                replace(split_part(trim(event_datetime), ' ', 1), '.', '-'),
                'DD-MM-YY'
            )

         END AS event_timestamp

    FROM cohort_events_raw
)
SELECT
    u.user_id,
    u.full_name,
    u.email,
    u.country,
    u.promo_signup_flag,

    TO_CHAR(u.signup_timestamp, 'YYYY-MM') AS cohort_month,

    TO_CHAR(e.event_timestamp, 'YYYY-MM') AS event_month,

    (
        EXTRACT(YEAR FROM age(e.event_timestamp, u.signup_timestamp)) * 12
        +
        EXTRACT(MONTH FROM age(e.event_timestamp, u.signup_timestamp))
    ) AS month_offset,

    e.event_id,
    e.event_type,
    e.revenue

FROM users u
JOIN events e
    ON u.user_id = e.user_id

WHERE u.signup_timestamp IS NOT NULL
  AND e.event_timestamp IS NOT NULL
  AND e.event_type IS NOT NULL
  AND e.event_type <> 'test_event';
 




--- Q7---

 WITH users AS (
      SELECT  
       user_id,
       full_name,
       email,
       country,
       signup_datetime,
       promo_signup_flag,
       CASE 
       	WHEN length(split_part(replace(split_part(trim(signup_datetime),' ',1),'.','-'),
       	'-',
       	1
       )
     ) = 4
        THEN  to_date(replace(split_part(trim(signup_datetime),' ',1),'.','-'),
        'YYYY-MM-DD'
        )
        
        ELSE to_date(
            replace(split_part(trim(signup_datetime),' ',1),'.','-'),
            'DD-MM-YY'
            )
           
           END AS signup_timestamp
 
        FROM cohort_users_raw
),

events AS (
        SELECT
        event_id,
        user_id,
        event_datetime,
        event_type,
        revenue,

        CASE
            WHEN length(
                split_part(
                    replace(split_part(trim(event_datetime), ' ', 1), '.', '-'),
                    '-',
                    1
                )
            ) = 4

            THEN to_date(
                replace(split_part(trim(event_datetime), ' ', 1), '.', '-'),
                'YYYY-MM-DD'
            )

            ELSE to_date(
                replace(split_part(trim(event_datetime), ' ', 1), '.', '-'),
                'DD-MM-YY'
            )

         END AS event_timestamp

    FROM cohort_events_raw
)
SELECT
    u.promo_signup_flag,

    TO_CHAR(u.signup_timestamp, 'YYYY-MM') AS cohort_month,

  (
    EXTRACT(YEAR FROM AGE(
        DATE_TRUNC('month', e.event_timestamp),
        DATE_TRUNC('month', u.signup_timestamp)
    )) * 12
    +
    EXTRACT(MONTH FROM AGE(
        DATE_TRUNC('month', e.event_timestamp),
        DATE_TRUNC('month', u.signup_timestamp)
    ))
) AS month_offset,

    COUNT(DISTINCT u.user_id) AS users_total

FROM users u

JOIN events e
    ON u.user_id = e.user_id

WHERE u.signup_timestamp IS NOT NULL
  AND e.event_timestamp IS NOT NULL
  AND e.event_type IS NOT NULL
  AND e.event_type <> 'test_event'
  AND e.event_timestamp >= DATE '2025-01-01'
  AND e.event_timestamp < DATE'2025-07-01'
GROUP BY
    u.promo_signup_flag,
   TO_CHAR (u.signup_timestamp, 'YYYY-MM'),
   
    (
    EXTRACT(YEAR FROM AGE(
        DATE_TRUNC('month', e.event_timestamp),
        DATE_TRUNC('month', u.signup_timestamp)
    )) * 12
    +
    EXTRACT(MONTH FROM AGE(
        DATE_TRUNC('month', e.event_timestamp),
        DATE_TRUNC('month', u.signup_timestamp)
    ))
) 

ORDER BY
    u.promo_signup_flag,
    cohort_month,
    month_offset;
   
  

  






