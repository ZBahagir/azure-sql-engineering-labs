-- Run AFTER the PowerShell test. Connecting can resume a paused database.
SELECT SYSUTCDATETIME() AS captured_utc, DB_NAME() AS database_name,
       edition, service_objective
FROM sys.database_service_objectives WHERE database_id = DB_ID();

SELECT TOP (20) end_time AS sample_end_utc, avg_cpu_percent,
       avg_data_io_percent, avg_log_write_percent, max_worker_percent
FROM sys.dm_db_resource_stats ORDER BY end_time DESC;
-- Sampling may lag after resume. These percentages do not measure billed vCore seconds.
