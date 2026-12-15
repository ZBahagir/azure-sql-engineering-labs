# Azure SQL Engineering Labs

![Azure](https://img.shields.io/badge/Microsoft-Azure-0078D4)
![SQL](https://img.shields.io/badge/Azure-SQL%20Database-0078D4)
![TSQL](https://img.shields.io/badge/Language-T--SQL-CC2927)
![PowerShell](https://img.shields.io/badge/Automation-PowerShell-5391FE)
![Status](https://img.shields.io/badge/Status-In%20Progress-orange)

## Overview

This repository is a collection of hands-on Azure SQL engineering
labs exploring database administration, architecture, reliability,
performance and automation in Microsoft Azure.

Drawing on my professional experience managing business-critical
SQL Server environments, I use these labs to explore how traditional
database administration responsibilities evolve in cloud-managed
database platforms.

Each lab is designed around a practical business scenario and
documents the implementation, technical decisions, validation
procedures and lessons learned.

## Objectives

- Design and deploy Azure SQL database solutions.
- Implement secure database connectivity and authentication.
- Develop and validate backup and recovery strategies.
- Design highly available and disaster-resilient architectures.
- Investigate and resolve database performance issues.
- Automate administrative and deployment tasks.
- Evaluate database scalability and operational costs.
- Compare traditional SQL Server and Azure SQL administration.

## Lab Categories

| Module | Topics | Status |
|---|---|---|
| 01. Fundamentals | Deployment, architecture, DTU, vCore, Serverless | In progress |
| 02. Security and Networking | Entra ID, Private Endpoints, TDE, Auditing | Planned |
| 03. Backup and Recovery | PITR, LTR, Geo-Restore | In progress |
| 04. High Availability and DR | Geo-Replication, Failover Groups | Planned |
| 05. Performance Tuning | Query Store, DMVs, Resource utilization | Planned |
| 06. Monitoring and Automation | Azure Monitor, PowerShell, Terraform | Planned |
| 07. Migration | Assessment, BACPAC, Migration strategies | Planned |
| 08. Enterprise Architecture | Multi-region database solutions | Planned |

## Lab Index

| Lab | Title | Status |
|---|---|---|
| 01 | [Deploying Azure SQL Database](01-fundamentals/lab-01-database-deployment/README.md) | In progress |
| 14 | [Automated backup investigation](03-backup-and-recovery/lab-14-automated-backups/README.md) | Observations complete |
| 15 | [Selective recovery with PITR](03-backup-and-recovery/lab-15-point-in-time-recovery/README.md) | Passed |
| 16 | [Deleted database recovery](03-backup-and-recovery/lab-16-deleted-database-recovery/README.md) | Passed |
| 17 | [Long-term retention eligibility](03-backup-and-recovery/lab-17-long-term-retention/README.md) | In progress |

### Lab 01 findings

I deployed an Azure SQL serverless database in France Central and connected from SSMS.
The database reported MAXDOP 8 while the workload group reported 1. An execution plan test is still open.

[Run the 10 diagnostic scripts](01-fundamentals/lab-01-database-deployment/scripts/README.md) · [Browse Lab 01 results](01-fundamentals/lab-01-database-deployment/results/README.md)

## Technologies and Tools

### Database Platforms

- Azure SQL Database
- Azure SQL Managed Instance
- SQL Server on Azure Virtual Machines
- Microsoft SQL Server

### Administration and Development

- SQL Server Management Studio (SSMS)
- Visual Studio Code
- Azure Portal
- Azure CLI
- Git and GitHub

### Languages and Automation

- T-SQL
- PowerShell
- Kusto Query Language (KQL)
- Terraform

## Lab Methodology

Each lab follows a structured engineering approach.

1. Business requirements
2. Architecture and design decisions
3. Prerequisites
4. Implementation
5. Configuration
6. Testing and validation
7. Troubleshooting
8. Cost considerations
9. Resource cleanup
10. Lessons learned

## Learning Roadmap

The complete learning roadmap is available
[here](docs/roadmap.md).

## Disclaimer

All scenarios are designed for educational and demonstration
purposes using isolated lab environments and synthetic data.

Scripts and configurations should be reviewed and tested before
being used in production environments.

## Author

**Zahra Bahagir**

Database Administrator | Database Engineer | Technical Lead

Specializing in SQL Server, MongoDB, High Availability,
Disaster Recovery, Performance Tuning and Database Automation.

[GitHub Profile](https://github.com/ZBahagir)
