# 01 · Azure SQL Database — Post-Deployment Baseline

[All results](../README.md) · [Next · Serverless resume latency](../02-serverless-resume/README.md)

[Lab 01](../../README.md) · [Diagnostic scripts](../../scripts/README.md)

Captured on 12 December 2026 before application data loading.

## Objective

Validate the deployed Azure SQL Database configuration and
establish a resource utilization baseline before introducing
application workloads.

## 1. Database Engine

| Property | Result |
|---|---|
| Engine Edition | Azure SQL Database (5) |
| Product Version | 12.0.2000.8 |
| Compatibility Level | 170 |
| Service Objective | GP_S_Gen5_2 |
| Elastic Pool | None |
| Recovery Model | FULL |
| Page Verification | CHECKSUM |

## 2. Database Configuration

| Configuration | Value |
|---|---|
| Read Committed Snapshot | ON |
| Snapshot Isolation | ON |
| Auto Create Statistics | ON |
| Auto Update Statistics | ON |
| Query Store | ON |
| In-Memory OLTP Support | No |

## 3. Storage Baseline

| Metric | Value |
|---|---|
| Allocated Data File | 32 MB |
| Maximum Data Size | 32 GB |
| Allocated Log File | 8 MB |
| Used Log Space | 0.586 MB |
| Log Utilization | 7.33% |
| Data File Growth | 16 MB |
| Log File Growth | 16 MB |

## 4. Resource Governance

| Metric | Observed Value |
|---|---|
| Maximum vCores | 2 |
| Database MAXDOP | 8 |
| Workload Group MAX_DOP | 1 |
| Maximum Sessions | 30,000 |
| User Workload Group Workers | 150 |
| User Workload Group Max Log Rate | 9 MiB/sec |

## 5. Query Store

| Configuration | Value |
|---|---|
| Operational State | READ_WRITE |
| Maximum Storage | 100 MB |
| Statistics Interval | 60 minutes |
| Retention | 30 days |
| Capture Mode | AUTO |
| Wait Statistics Capture | ON |

## 6. Initial Resource Utilization

Highest displayed values across 18 samples from 22:21:23 to 22:25:38 UTC. CPU and IO values are interval averages.

| Metric | Value |
|---|---|
| Peak interval-average CPU | 0.13% |
| Average Data IO | 0.00% |
| Average Log Write | 0.00% |
| Maximum Worker Usage | 0.66% |

## 7. Key Findings

- Azure SQL Database engine versioning differs from SQL Server
  product versioning.

- Database-scoped MAXDOP and workload group MAX_DOP
  reported different values.

- Transaction log billing calculations, allocated file size
  and internal metadata limits represent different measurements.

- The presence of XTP file metadata does not establish
  In-Memory OLTP feature availability.

- Row-versioning-based isolation was enabled before
  application workload deployment.

- Query Store was operational immediately after deployment.

### What the log measurements mean

| Source | Observation | Interpretation |
|---|---:|---|
| Portal | 9.6 GB | Log component of the storage estimate |
| sys.database_files | 8 MB | Allocated log file size |
| sys.dm_db_log_space_usage | 7.992 MB total, 0.586 MB used | Space reported by the log usage view |
| sys.database_files.max_size | 180 GB | File metadata maximum |
| sys.dm_user_db_resource_governance.log_size_in_mb | 256,000 MB | Internal default for a new log file |

The last two values do not establish usable capacity. The reason for the difference
remains open. See [resource governance column definitions](https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-objects/sys-dm-user-db-resource-governor-azure-sql-database).

## 8. Further Investigation

- Validate effective query parallelism using execution plans.
- Monitor transaction log throughput during data loading.
- Compare resource consumption before and after workload execution.
- Investigate serverless scaling and auto-pause behavior.

## Notes

These observations reflect a specific Azure SQL Serverless
database at the time of testing. Internal resource governance
values may vary across configurations and over time.
