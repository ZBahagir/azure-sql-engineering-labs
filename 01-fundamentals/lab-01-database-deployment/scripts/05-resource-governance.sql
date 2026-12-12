/*
========================================================================
 Project    : Azure SQL Engineering Labs
 Lab        : 01 - Azure SQL Database Deployment
 Script     : 05-resource-governance.sql
 Author     : Zahra Bahagir

 Purpose:
     Investigate resource governance settings, workload limits,
     worker allocation and transaction log throughput.

 Platform:
     Azure SQL Database

 Impact:
     Read-only dynamic management view queries.

 Notes:
     Some resource governance values are intended for internal
     use and may change across service configurations.
========================================================================
*/

SET NOCOUNT ON;

-- 1. CPU and parallelism configuration

SELECT
    database_name AS DatabaseName,
    slo_name AS InternalServiceObjective,
    dtu_limit AS DTULimit,
    cpu_limit AS CPULimit,
    min_cpu AS MinCPU,
    max_cpu AS MaxCPU,
    cap_cpu AS CPUCap,
    max_dop AS WorkloadGroupMaxDOP

FROM sys.dm_user_db_resource_governance
WHERE database_id = DB_ID();


-- 2. Session and worker limits

SELECT
    database_name AS DatabaseName,
    max_sessions AS MaxSessions,
    primary_group_max_workers AS WorkloadGroupMaxWorkers,
    primary_pool_max_workers AS ResourcePoolMaxWorkers,
    instance_max_worker_threads AS InstanceMaxWorkerThreads

FROM sys.dm_user_db_resource_governance
WHERE database_id = DB_ID();


-- 3. Transaction log throughput limits

SELECT
    database_name AS DatabaseName,

    CAST(
        primary_min_log_rate / 1048576.0
        AS DECIMAL(18,2)
    ) AS MinLogRateMiBPerSec,

    CAST(
        primary_max_log_rate / 1048576.0
        AS DECIMAL(18,2)
    ) AS MaxLogRateMiBPerSec,

    CAST(
        pool_max_log_rate / 1048576.0
        AS DECIMAL(18,2)
    ) AS PoolMaxLogRateMiBPerSec,

    CAST(
        instance_max_log_rate / 1048576.0
        AS DECIMAL(18,2)
    ) AS InstanceMaxLogRateMiBPerSec

FROM sys.dm_user_db_resource_governance
WHERE database_id = DB_ID();


-- 4. Database and workload group MAXDOP comparison

SELECT
    DB_NAME() AS DatabaseName,
    CAST(dsc.value AS INT) AS DatabaseMaxDOP,
    rg.max_dop AS WorkloadGroupMaxDOP,
    rg.cpu_limit AS CPULimit

FROM sys.dm_user_db_resource_governance AS rg
CROSS JOIN sys.database_scoped_configurations AS dsc

WHERE rg.database_id = DB_ID()
    AND dsc.name = 'MAXDOP';

/*
 Further investigation:

 Compare database-level MAXDOP with workload group MAX_DOP.
 Validate actual query parallelism using execution plans.
*/