/*Calculate the unique users that created at least one referral per month*/
/*The date is based on SAST*/

SELECT
  DATE_TRUNC(referral_creation_date_sast, MONTH) AS month,
  COUNT(DISTINCT from_user_id) AS unique_users
FROM `Sandbox.referral_details`
GROUP BY month
ORDER BY month