-- Instance CPU and storage usage over the last 24 hours
-- Run in the master database on Azure SQL Managed Instance
-- Source: sys.server_resource_stats (15-minute samples)
SELECT
    MAX(virtual_core_count)                    AS vcores,
    MAX(reserved_storage_mb) / 1024.0          AS reserved_storage_gb,
    MAX(storage_space_used_mb) / 1024.0        AS used_storage_gb,
    CAST(AVG(avg_cpu_percent) AS decimal(5,1)) AS avg_cpu_percent,
    CAST(MAX(avg_cpu_percent) AS decimal(5,1)) AS peak_cpu_percent,
    MIN(start_time)                            AS window_start,
    MAX(end_time)                              AS window_end
FROM sys.server_resource_stats
WHERE start_time > DATEADD(HOUR, -24, GETUTCDATE());
