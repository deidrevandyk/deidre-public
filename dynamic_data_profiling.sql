
-- ==========================================
-- BIGQUERY: DYNAMIC DATA PROFILING
-- ==========================================

DECLARE project_id STRING DEFAULT 'vula-medical-interview';
DECLARE dataset_id STRING DEFAULT 'Sandbox';
DECLARE table_id STRING DEFAULT 'user';

DECLARE profiling_query STRING;

-- Generate profiling SQL for every column
SET profiling_query = (
  SELECT STRING_AGG(
    CASE
      -- Numeric columns
      WHEN data_type IN (
        'INT64', 'FLOAT64', 'NUMERIC', 'BIGNUMERIC'
      ) THEN FORMAT("""
        SELECT
          '%s' AS column_name,
          '%s' AS data_type,
          COUNT(*) AS total_rows,
          COUNTIF(`%s` IS NULL) AS null_count,
          COUNT(DISTINCT `%s`) AS distinct_count,
          CAST(MIN(`%s`) AS STRING) AS min_value,
          CAST(MAX(`%s`) AS STRING) AS max_value,
          CAST(AVG(`%s`) AS STRING) AS mean_value,
          CAST(APPROX_QUANTILES(`%s`, 100)[OFFSET(50)] AS STRING) AS median,
          CAST(STDDEV(`%s`) AS STRING) AS std_dev
        FROM `%s.%s.%s`
      """,
        column_name, data_type,
        column_name, column_name,
        column_name, column_name,
        column_name, column_name, column_name,
        project_id, dataset_id, table_id
      )

      -- Other column types
      ELSE FORMAT("""
        SELECT
          '%s' AS column_name,
          '%s' AS data_type,
          COUNT(*) AS total_rows,
          COUNTIF(`%s` IS NULL) AS null_count,
          COUNT(DISTINCT `%s`) AS distinct_count,
          CAST(NULL AS STRING) AS min_value,
          CAST(NULL AS STRING) AS max_value,
          CAST(NULL AS STRING) AS mean_value,
          CAST(NULL AS STRING) AS median,
          CAST(NULL AS STRING) AS std_dev
        FROM `%s.%s.%s`
      """,
        column_name, data_type,
        column_name, column_name,
        project_id, dataset_id, table_id
      )
    END,
    ' UNION ALL '
  )
  FROM `vula-medical-interview.Sandbox.INFORMATION_SCHEMA.COLUMNS`
  WHERE table_name = table_id
);

-- Execute generated profiling query
EXECUTE IMMEDIATE profiling_query;
