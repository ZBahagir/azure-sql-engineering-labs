# Lab 01 — Deploying Azure SQL Database

**Category:** Fundamentals

**Status:** In progress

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

## 4. Proposed Resource Configuration

| Resource | Proposed Value |
|---|---|
| Resource Group | rg-azsql-lab-dev-weu-001 |
| Logical Server | sql-zbahagir-lab-weu-001 |
| Database | sqldb-ecommerce-dev-001 |
| Region | West Europe |
| Environment | Development |
| Compute | Serverless, subject to availability |

## 5. Architecture

Pending implementation.

## 6. Deployment

Pending implementation.

## 7. Testing and Validation

Pending implementation.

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

## 9. Cost Analysis

Pending implementation.

## 10. Resource Cleanup

Pending implementation.

## 11. Lessons Learned

Pending implementation.