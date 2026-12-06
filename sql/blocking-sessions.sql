-- Blocked requests and what is blocking them
-- Run on Azure SQL Managed Instance. Needs VIEW SERVER STATE
SELECT
    r.session_id         AS blocked_session,
    r.blocking_session_id AS blocking_session,
    DB_NAME(r.database_id) AS database_name,
    r.wait_type,
    r.wait_time / 1000    AS wait_seconds,
    s.login_name,
    s.host_name,
    s.program_name,
    SUBSTRING(t.text, (r.statement_start_offset / 2) + 1,
        ((CASE r.statement_end_offset WHEN -1 THEN DATALENGTH(t.text)
          ELSE r.statement_end_offset END - r.statement_start_offset) / 2) + 1) AS blocked_statement
FROM sys.dm_exec_requests AS r
JOIN sys.dm_exec_sessions AS s ON s.session_id = r.session_id
CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) AS t
WHERE r.blocking_session_id <> 0
ORDER BY r.wait_time DESC;
