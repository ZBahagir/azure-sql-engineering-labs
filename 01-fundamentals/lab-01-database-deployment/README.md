# Lab 01 — Deploying Azure SQL Database

**Category:** Fundamentals

**Status:** Deployment and SSMS validation complete · Resume tests recorded · Checkout passed · Pilot rollback passed

**Platform:** Microsoft Azure SQL Database

**Subscription:** Azure for Students

## 1. Business Scenario

A growing e-commerce company based in the Netherlands requires
a cloud-hosted relational database for its online ordering platform.

The company wants to minimize infrastructure management while
maintaining secure connectivity, reliable backups and the ability
to scale as business requirements evolve.

## 2. Business Requirements

- Managed relational database
- Secure database connectivity
- Minimal administrative overhead
- Automated database backups
- Cost-efficient infrastructure
- Future scalability
- Compatibility with existing SQL Server tools

## 3. Learning Objectives

- Understand Azure SQL logical server architecture.
- Deploy an Azure SQL Database.
- Configure authentication and network access.
- Connect using SQL Server Management Studio.
- Explore database configuration and resource limits.
- Validate database connectivity and functionality.
- Understand differences from traditional SQL Server.

## 4. Deployment decisions

West Europe rejected the initial server request. I kept the existing resource group
and deployed the logical server and database in France Central. [Section 8](#8-troubleshooting)
records the checks and the remaining uncertainty about the original error.

## 5. Architecture

```mermaid
flowchart TD
    A["SSMS on Windows 11 VM"] -->|TCP 1433| B["Azure SQL public endpoint"]
    C["Client IP firewall rule"] -.-> B
    B --> D["E-commerce database"]
    E["Logical server in France Central"] -->|Hosts| D
    F["Resource group in West Europe"] -->|Contains| E
```

The resource group location applies to its metadata. The database runs in France Central.

## 6. Deployment

### 6.1 Cost monitoring

I created a monthly USD 5 budget at billing account scope. Actual cost alerts
were configured at 50%, 80% and 100%, plus a forecast alert at 100%.
The budget covers the billing account, so other services can also trigger alerts.

### 6.2 Resource organization

I created `rg-azsql-lab-dev-weu-001` and tagged the lab resources with
`Environment=Development` and `Project=AzureSQLEngineeringLabs`.
The database overview shows both tags.

### 6.3 Client access

I selected a public endpoint and added the current client IP to the server firewall.
I left the option allowing access from all Azure services disabled.
I connected from SSMS on a Windows 11 VM using SQL authentication.
For a repeat deployment, choose a unique server name and use the public IP
of the client running SSMS.

### 6.4 Azure SQL Logical Server Deployment

An Azure SQL logical server was deployed in France Central
following regional provisioning restrictions encountered
in West Europe.

| Property | Value |
|---|---|
| Logical Server | sql-zbhgr-lab-frc-001 |
| Region | France Central |
| Deployment Method | Azure Portal |
| Connectivity | Public Endpoint |
| Connection Policy | Default |
| Minimum TLS Version | 1.2 |

### 6.5 Azure SQL Database Configuration

A General Purpose Serverless database was selected to support
intermittent development workloads while minimizing operational
costs.

| Property | Value |
|---|---|
| Database | sqldb-ecommerce-dev-001 |
| Service Tier | General Purpose |
| Compute Tier | Serverless |
| SKU | GP_S_Gen5_2 |
| Minimum vCores | 0.5 |
| Maximum vCores | 2 |
| Minimum Memory | 2.05 GB |
| Maximum Memory | 6 GB |
| Maximum Data Size | 32 GB |
| Log storage in portal cost estimate | 9.6 GB |
| Backup Storage Redundancy | LRS |
| Zone Redundancy | Disabled |
| Overage Billing | Disabled |

### 6.6 Deployment Results

The deployment completed successfully.

The following resources and configurations were provisioned:

- Azure SQL logical server
- Azure SQL Database
- Client IP firewall rule
- Default connection policy

The database was verified as Online through the Azure Portal.

![Deployment Success](screenshots/05-deployment-success.png)

*Figure 1. Azure reports that deployment succeeded.*

![Database Overview](screenshots/06-database-overview.png)

*Figure 2. The database overview confirms the resource is online.*

## 7. Testing and Validation

[Browse the investigations in order](results/README.md)

### 7.1 Post-Deployment Database Validation

Database engine properties, resource governance, storage,
isolation settings and Query Store configuration were
investigated using T-SQL.

[View detailed database baseline](results/01-database-baseline/README.md)

### 7.2 Reproduce the checks

Open the target database in SSMS and follow the [diagnostic script catalog](scripts/README.md).
Run scripts 01–04 to confirm the engine, tier, file sizes and database settings.
Use 05–08 to compare workload limits, usage and Query Store settings.
Finish with 09–10 for log usage and In-Memory OLTP support.

| Check | Observed result |
|---|---|
| Database context | `sqldb-ecommerce-dev-001`, engine edition 5 |
| Service objective | `GP_S_Gen5_2`, no elastic pool |
| Compatibility level | 170 |
| Query Store | READ_WRITE, wait statistics enabled |
| Parallelism | Database MAXDOP 8, workload group MAX_DOP 1 |

The baseline records the original queries. The expanded scripts still need a full rerun.
The MAXDOP settings alone do not measure the degree of parallelism of a particular query.

### 7.3 Serverless Auto-Pause and Resume Investigation

An experiment was conducted to investigate Azure SQL Serverless
auto-pause behavior and connection latency following inactivity.

The investigation included:

- Verification of the paused database state
- Free compute allowance consumption
- PowerShell connection latency measurements
- Connection pooling considerations
- Azure Activity Log analysis
- Comparison of initial and subsequent connections

| Metric | Observed Result |
|---|---:|
| Initial response time | 523 ms |
| Median warm response time | 256 ms |
| Additional response latency | 267 ms |
| Failed connection attempts | 0 |
| Overnight pause-to-resume event interval | 9h 02m 02s |

The table above summarizes run 1. In [run 2](results/02-serverless-resume/run-02-connection-latency.csv), the client received the first result after 46.618 seconds and three attempts. The fourth request returned in 249 ms.

[Read the complete step-by-step experiment](results/02-serverless-resume/README.md)

### 7.4 Checkout integrity

[Create ten tables and test a checkout](results/03-checkout-integrity/README.md). The walkthrough checks historical prices, payment totals, stock and rollback before bulk loading.

### 7.5 Pilot data load

[Review the 2,000-order rollback experiment](results/04-pilot-load-rollback/README.md) before generating the full workload.

### 7.6 Transaction size benchmark

[All nine trials passed](results/05-transaction-batch-size/performance-comparison.md). In rounds 2 and 3, with stable file sizes, 20 commits averaged 1.710 s, compared with 1.786 s for one commit and 1.801 s for 200 commits.

## 8. Troubleshooting

### 8.1 Regional Provisioning Restriction

#### Issue

During the creation of an Azure SQL logical server, the initial
deployment region (West Europe) returned the following validation
error:

> Your subscription does not have access to create a server
> in the selected region.

#### Investigation

The following troubleshooting steps were performed:

- Reviewed subscription-level Azure Policy assignments.
- Identified an assigned policy named
  "Allowed resource deployment regions" with a Deny effect.
- Tested alternative European deployment regions.
- Verified that France Central passed initial server validation.

#### Findings

Azure SQL resource provisioning may be restricted by subscription
policies, regional service availability or capacity limitations.

The exact cause of the West Europe restriction was not independently
confirmed.

#### Workaround

France Central was selected as the alternative deployment region.

The existing resource group was retained in West Europe.

| Component | Region |
|---|---|
| Resource Group | West Europe |
| Azure SQL Logical Server | France Central |
| Azure SQL Database | France Central |

#### Lessons Learned

- Validate regional availability before finalizing cloud architecture.
- Review subscription-level policies during deployment troubleshooting.
- Resource groups and their contained resources can have different locations.
- Successful initial validation does not guarantee successful provisioning.

## 9. Cost analysis

The portal estimated USD 0 for the selected free offer and showed overage billing disabled.
The monthly allowance includes 100,000 vCore-seconds, 32 GB of data and 32 GB of backup storage.
At the free limit, the database pauses until the next calendar month.
The budget sends alerts. The database setting controls paid overages.

The portal showed 41.6 GB in the storage estimate, including 9.6 GB for the log
(30% of 32 GB). SSMS reported an allocated log file of 8 MB with about 0.586 MB used.
Those figures answer different questions. The estimate describes pricing and the SQL
measurements describe the file at the time of sampling.

[Explore the cost of keeping an order database online](../../docs/oltp/README.md) and the benchmark planned for Lab 04.

## 10. Resource cleanup and reuse

The database is retained for follow-up tests. To test idle pause, close query windows,
disconnect Object Explorer and other clients, then check the portal after at least
15 minutes of inactivity. Record the observed state before reconnecting.
At the end of the series, review dependencies and preserve any required data before
removing dedicated lab resources. No deletion has been performed as part of this report.

## 11. Lessons learned

- Validate the intended region with the actual subscription before committing to a design.
- Compare the portal configuration with SQL metadata and measured usage separately.
- Capture an idle baseline before loading data so that later comparisons have a reference point.

## References

- [Azure SQL free tier](https://learn.microsoft.com/en-us/azure/azure-sql/database/free-tier)
- [Storage pricing in the vCore model](https://learn.microsoft.com/en-us/azure/azure-sql/database/service-tiers-sql-database-vcore)
- [Azure SQL capacity troubleshooting](https://learn.microsoft.com/en-us/azure/azure-sql/capacity-errors-troubleshoot)
