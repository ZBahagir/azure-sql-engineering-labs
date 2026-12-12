/*
========================================================================
 Project    : Azure SQL Engineering Labs
 Lab        : 01 - Azure SQL Database Deployment
 Script     : 04-database-properties.sql
 Author     : Zahra Bahagir

 Purpose:
     Validate database configuration, compatibility level,
     recovery model, isolation settings and statistics options.

 Platform:
     Azure SQL Database

 Impact:
     Read-only metadata query.
========================================================================
*/

SET NOCOUNT ON;

SELECT
    name AS DatabaseName,
    compatibility_level AS CompatibilityLevel,
    collation_name AS CollationName,
    recovery_model_desc AS RecoveryModel,
    containment_desc AS Containment,
    page_verify_option_desc AS PageVerification,

    is_auto_create_stats_on AS AutoCreateStatistics,
    is_auto_update_stats_on AS AutoUpdateStatistics,
    is_auto_update_stats_async_on AS AsyncUpdateStatistics,

    is_read_committed_snapshot_on AS ReadCommittedSnapshot,
    snapshot_isolation_state_desc AS SnapshotIsolation,

    is_query_store_on AS QueryStoreEnabled,
    state_desc AS DatabaseState,
    user_access_desc AS UserAccess,
    is_read_only AS IsReadOnly

FROM sys.databases
WHERE database_id = DB_ID();

/*
 Configuration flags:

 1 = Enabled
 0 = Disabled

 Review the compatibility level independently of the
 database engine product version.
*/