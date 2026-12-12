/*
========================================================================
 Project    : Azure SQL Engineering Labs
 Lab        : 01 - Azure SQL Database Deployment
 Script     : 09-transaction-log-usage.sql
 Author     : Zahra Bahagir

 Purpose:
     Investigate transaction log utilization, allocated space
     and factors affecting transaction log reuse.

 Platform:
     Azure SQL Database

 Impact:
     Read-only metadata and DMV queries.
========================================================================
*/

SET NOCOUNT ON;

-- 1. Transaction log space utilization

SELECT
    DB_NAME() AS DatabaseName,

    CAST(
        total_log_size_in_bytes / 1048576.0
        AS DECIMAL(18,2)
    ) AS TotalLogSizeMB,

    CAST(
        used_log_space_in_bytes / 1048576.0
        AS DECIMAL(18,2)
    ) AS UsedLogSpaceMB,

    CAST(
        (total_log_size_in_bytes - used_log_space_in_bytes)
        / 1048576.0
        AS DECIMAL(18,2)
    ) AS AvailableLogSpaceMB,

    CAST(
        used_log_space_in_percent
        AS DECIMAL(10,2)
    ) AS UsedLogPercent,

    CAST(
        log_space_in_bytes_since_last_backup / 1048576.0
        AS DECIMAL(18,2)
    ) AS LogSinceLastBackupMB

FROM sys.dm_db_log_space_usage;


-- 2. Transaction log reuse status

SELECT
    name AS DatabaseName,
    recovery_model_desc AS RecoveryModel,
    log_reuse_wait_desc AS LogReuseWait

FROM sys.databases
WHERE database_id = DB_ID();


-- 3. Transaction log file metadata

SELECT
    name AS LogicalFileName,

    CAST(
        size / 128.0
        AS DECIMAL(18,2)
    ) AS AllocatedSizeMB,

    CASE
        WHEN max_size = -1 THEN NULL
        ELSE CAST(
            max_size / 128.0
            AS DECIMAL(18,2)
        )
    END AS MetadataMaxSizeMB

FROM sys.database_files
WHERE type_desc = 'LOG';

/*
 Distinguish between allocated log space, used log space,
 file metadata limits and Azure service-level limits.
*/