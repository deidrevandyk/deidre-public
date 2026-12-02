-- practice is used multiple times in the data model, it makes sense to join all practice details once and then reuse later
WITH
  practice_details AS (
    SELECT
      p.id,
      p.name AS practice_name,
      p.private AS practice_private,
      f.name AS facility_name,
      f.city AS facility_city,
      CASE
        WHEN f.district IS NULL THEN 'Unknown'
        ELSE f.district
        END AS facility_district,
      ft.name AS facility_type,
      pr.code AS province_code,
      pr.name AS province,
      c.code AS country_code,
      c.name AS country,
      s.name AS specialisation_name,
      s.is_specialist_type AS is_specialist_type
    FROM `Sandbox.practice` AS p
    LEFT JOIN `Sandbox.facility` AS f
      ON p.facility_id = f.id
    LEFT JOIN `Sandbox.facility_type` AS ft
      ON f.facility_type_id = ft.id
    LEFT JOIN `Sandbox.province` AS pr
      ON f.province_id = pr.id
    LEFT JOIN `Sandbox.country` AS c
      ON pr.country_id = c.id
    LEFT JOIN `Sandbox.specialisation` AS s
      ON p.specialisation_id = s.id
  ),
  specialist_response AS (
    /*Query to get first specialist response*/
    SELECT *
    FROM
      (
        SELECT
          dm.discussion_id,
          dm.creation_date AS first_specialist_response,  -- In UTC
          s.is_specialist_type,
          s.name AS specialist_name,
          row_number()
            OVER (PARTITION BY dm.discussion_id ORDER BY dm.creation_date)
            AS response_number  -- Get the order of responses, 1 is the first response
        FROM `Sandbox.discussion_message` AS dm
        LEFT JOIN `Sandbox.user` AS u
          ON dm.sender_id = u.id
        LEFT JOIN `Sandbox.specialisation` AS s
          ON u.specialisation_id = s.id
        WHERE sender_id IS NOT NULL AND is_specialist_type = TRUE
      )
    WHERE response_number = 1  -- Keep only the first response from a specialist
  )

-- Main query starts here
SELECT
  r.* EXCEPT (reason),  -- exclude reason as it might contain sensitive data
  DATE(DATETIME(r.creation_date, 'Africa/Johannesburg'))  -- convert to SAST
    AS referral_creation_date_sast,
  DATETIME(r.creation_date, 'Africa/Johannesburg') AS creation_datetime_sast,
  /*Get details of the from_practice*/
  fp.practice_name AS from_practice_name,
  fp.practice_private AS from_practice_private,
  fp.facility_name AS from_facility_name,
  fp.facility_city AS from_facility_city,
  fp.facility_district AS from_facility_district,
  fp.facility_type AS from_facility_type,
  fp.province_code AS from_province_code,
  fp.province AS from_province,
  fp.country_code AS from_country_code,
  fp.country AS from_country,
  fp.specialisation_name AS from_specialisation_name,
  fp.is_specialist_type AS from_is_specialist_type,

  /*Get details of the to_practice*/
  tp.practice_name AS to_practice_name,
  tp.practice_private AS to_practice_private,
  tp.facility_name AS to_facility_name,
  tp.facility_city AS to_facility_city,
  tp.facility_district AS to_facility_district,
  tp.facility_type AS to_facility_type,
  tp.province_code AS to_province_code,
  tp.province AS to_province,
  tp.country_code AS to_country_code,
  tp.country AS to_country,
  tp.specialisation_name AS to_specialisation_name,
  tp.is_specialist_type AS to_is_specialist_type,

  /*Get details on the discussion thread, and when the discussion was created*/
  d.id AS discussion_id,
  d.creation_date AS discussion_creation_date,
  
  /*Join on the first specialist response from the CTE above. Calculate the time difference between the timestamp of the first specialist response and the timestamp that the discussion was started. Time difference is in hours*/
  sr.first_specialist_response,
  TIMESTAMP_DIFF(sr.first_specialist_response, d.creation_date, HOUR)
    AS hours_to_first_specialist_response
FROM `Sandbox.referral` AS r
LEFT JOIN practice_details AS fp
  ON r.from_practice_id = fp.id
LEFT JOIN practice_details AS tp
  ON r.to_practice_id = tp.id
LEFT JOIN `Sandbox.discussion` AS d
  ON r.id = d.referral_id
LEFT JOIN specialist_response AS sr
  ON d.id = sr.discussion_id
