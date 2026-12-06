-- Size of each database (data and log) in GB, largest first
-- Run on Azure SQL Managed Instance
SELECT
    DB_NAME(database_id)                                                   AS database_name,
    CAST(SUM(CASE WHEN type_desc = 'ROWS' THEN size END) * 8.0 / 1048576 AS decimal(12,2)) AS data_gb,
    CAST(SUM(CASE WHEN type_desc = 'LOG'  THEN size END) * 8.0 / 1048576 AS decimal(12,2)) AS log_gb,
    CAST(SUM(size) * 8.0 / 1048576 AS decimal(12,2))                       AS total_gb
FROM sys.master_files
WHERE database_id > 4
GROUP BY database_id
ORDER BY total_gb DESC;
