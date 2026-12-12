/*
========================================================================
 Project    : Azure SQL Engineering Labs
 Lab        : 01 - Azure SQL Database Deployment
 Script     : 08-query-store-configuration.sql
 Author     : Zahra Bahagir

 Purpose:
     Validate Query Store configuration, storage consumption,
     retention settings and wait statistics collection.

 Platform:
     Azure SQL Database

 Impact:
     Read-only metadata query.
========================================================================
*/

SET NOCOUNT ON;

SELECT
    DB_NAME() AS DatabaseName,

    actual_state_desc AS ActualState,
    desired_state_desc AS DesiredState,

    current_storage_size_mb AS CurrentStorageMB,
    max_storage_size_mb AS MaximumStorageMB,

    CAST(
        current_storage_size_mb * 100.0
        / NULLIF(max_storage_size_mb, 0)
        AS DECIMAL(10,2)
    ) AS StorageUsagePercent,

    interval_length_minutes AS StatisticsIntervalMinutes,
    stale_query_threshold_days AS RetentionDays,
    query_capture_mode_desc AS CaptureMode,
    size_based_cleanup_mode_desc AS CleanupMode,
    wait_stats_capture_mode_desc AS WaitStatisticsCapture,
    readonly_reason AS ReadOnlyReason

FROM sys.database_query_store_options;

/*
 Recommended validation points:

 - Actual state matches desired state.
 - Query Store is operating in READ_WRITE mode.
 - Storage consumption is within configured limits.
 - Wait statistics collection is enabled when required.
*/