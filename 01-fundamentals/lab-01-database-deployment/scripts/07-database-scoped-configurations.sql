/*
========================================================================
 Project    : Azure SQL Engineering Labs
 Lab        : 01 - Azure SQL Database Deployment
 Script     : 07-database-scoped-configurations.sql
 Author     : Zahra Bahagir

 Purpose:
     Review database-scoped configurations and identify
     query optimization features available to the database.

 Platform:
     Azure SQL Database

 Impact:
     Read-only metadata queries.
========================================================================
*/

SET NOCOUNT ON;

-- 1. All database-scoped configurations

SELECT
    configuration_id AS ConfigurationID,
    name AS ConfigurationName,
    value AS CurrentValue,
    value_for_secondary AS SecondaryValue,
    is_value_default AS IsDefaultValue

FROM sys.database_scoped_configurations
ORDER BY configuration_id;


-- 2. Selected query processing configurations

SELECT
    name AS ConfigurationName,
    value AS CurrentValue,
    is_value_default AS IsDefaultValue

FROM sys.database_scoped_configurations

WHERE name IN
(
    'MAXDOP',
    'LEGACY_CARDINALITY_ESTIMATION',
    'PARAMETER_SNIFFING',
    'QUERY_OPTIMIZER_HOTFIXES',
    'IDENTITY_CACHE',
    'INTERLEAVED_EXECUTION_TVF',
    'BATCH_MODE_MEMORY_GRANT_FEEDBACK',
    'ROW_MODE_MEMORY_GRANT_FEEDBACK',
    'BATCH_MODE_ADAPTIVE_JOINS',
    'TSQL_SCALAR_UDF_INLINING',
    'BATCH_MODE_ON_ROWSTORE',
    'DEFERRED_COMPILATION_TV',
    'OPTIMIZE_FOR_AD_HOC_WORKLOADS',
    'PARAMETER_SENSITIVE_PLAN_OPTIMIZATION',
    'LAST_QUERY_PLAN_STATS'
)

ORDER BY name;

/*
 An enabled optimization feature does not guarantee that
 it will be applied to every query.

 Validate feature usage through execution plan analysis.
*/