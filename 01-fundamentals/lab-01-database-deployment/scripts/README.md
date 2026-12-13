# Azure SQL Database Diagnostic Scripts

This directory contains reusable T-SQL scripts developed during
the deployment and validation of an Azure SQL Serverless database.

The scripts support post-deployment verification, resource
governance analysis and database configuration assessment.

## Script Catalog

| Script | Description |
|---|---|
| [01 - Engine Identification](01-engine-identification.sql) | Engine version and authentication context |
| [02 - Service Objective](02-service-objective.sql) | Service tier and compute configuration |
| [03 - Database Files](03-database-files.sql) | File allocation and growth settings |
| [04 - Database Properties](04-database-properties.sql) | Compatibility, isolation and database settings |
| [05 - Resource Governance](05-resource-governance.sql) | CPU, workers, parallelism and log throughput |
| [06 - Resource Utilization](06-resource-utilization.sql) | Recent resource consumption |
| [07 - Database Scoped Configurations](07-database-scoped-configurations.sql) | Query processing and optimizer configuration |
| [08 - Query Store](08-query-store-configuration.sql) | Query Store operational configuration |
| [09 - Transaction Log](09-transaction-log-usage.sql) | Log usage and reuse status |
| [10 - In-Memory OLTP](10-in-memory-oltp-support.sql) | Feature availability and filegroup metadata |
| [11 - Serverless monitoring](11-serverless-monitoring.sql) | Sample usage after resume |
| [12 - Connection latency](12-connection-latency.ps1) | Time fresh PowerShell connections |
| [13 - Shop schema](13-create-shop.sql) | Create ten persistent lab tables |
| [14 - Checkout validation](14-validate-shop.sql) | Write temporary rows and roll back |
| [15 - Pilot load](15-pilot.sql) | Synthetic orders and integrity checks. Rolls back by default. |
| [16 - Pilot window](16-pilot-window.sql) | Read-only UTC sample comparison for script 15 |
| [17 - Transaction size](17-transaction-batch-size.sql) | Commits synthetic rows to a dedicated scratch table and drops it on success |

## Environment

| Component | Configuration |
|---|---|
| Platform | Azure SQL Database |
| Service Tier | General Purpose |
| Compute Model | Serverless |
| Service Objective | GP_S_Gen5_2 |
| Compatibility Level | 170 |
| Client | SQL Server Management Studio |

## Usage

1. Connect to the target Azure SQL Database.
2. Select the appropriate user database.
3. Open the required SQL script.
4. Execute the script.
5. Review the returned metadata and metrics.

## Permissions

Required permissions vary by query and service tier.

Some dynamic management views require additional database
performance or state visibility permissions.

Execute using an appropriately authorized account.

## Operational Considerations

- Scripts 01–11 read metadata and metrics. Run script 12 in Windows PowerShell.
- Script 13 creates permanent objects and needs schema and table creation permissions.
- Script 14 needs metadata, read and write access. Use a fresh lab session.
- Connections can wake the database and consume free compute.

## Author

Zahra Bahagir

[Back to Lab 01](../README.md)
