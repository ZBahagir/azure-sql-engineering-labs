/*
========================================================================
 Project    : Azure SQL Engineering Labs
 Lab        : 01 - Azure SQL Database Deployment
 Script     : 06-resource-utilization.sql
 Author     : Zahra Bahagir

 Purpose:
     Monitor recent CPU, memory, data IO, transaction log IO,
     worker and session utilization.

 Platform:
     Azure SQL Database

 Impact:
     Read-only dynamic management view queries.
========================================================================
*/

SET NOCOUNT ON;

-- 1. Recent resource utilization samples

SELECT TOP (20)
    end_time AS SampleTimeUTC,
    avg_cpu_percent AS CPUPercent,
    avg_data_io_percent AS DataIOPercent,
    avg_log_write_percent AS LogWritePercent,
    avg_memory_usage_percent AS MemoryUsagePercent,
    max_worker_percent AS WorkerPercent,
    max_session_percent AS SessionPercent

FROM sys.dm_db_resource_stats
ORDER BY end_time DESC;


-- 2. Resource utilization summary

SELECT
    DB_NAME() AS DatabaseName,

    MIN(end_time) AS FirstSampleUTC,
    MAX(end_time) AS LastSampleUTC,
    COUNT(*) AS SampleCount,

    CAST(
        AVG(avg_cpu_percent)
        AS DECIMAL(10,2)
    ) AS AverageCPUPercent,

    MAX(avg_cpu_percent) AS PeakCPUPercent,
    MAX(avg_data_io_percent) AS PeakDataIOPercent,
    MAX(avg_log_write_percent) AS PeakLogWritePercent,
    MAX(avg_memory_usage_percent) AS PeakMemoryPercent,
    MAX(max_worker_percent) AS PeakWorkerPercent,
    MAX(max_session_percent) AS PeakSessionPercent

FROM sys.dm_db_resource_stats;

/*
 Capture these metrics before and after workload execution
 to compare resource consumption.

 Resource percentages are relative to applicable resource
 limits and should be interpreted in that context.
*/