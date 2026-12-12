/*
========================================================================
 Project    : Azure SQL Engineering Labs
 Lab        : 01 - Azure SQL Database Deployment
 Script     : 02-service-objective.sql
 Author     : Zahra Bahagir

 Purpose:
     Identify the current database service tier, service objective
     and elastic pool membership.

 Platform:
     Azure SQL Database

 Impact:
     Read-only metadata query.
========================================================================
*/

SET NOCOUNT ON;

SELECT
    DB_NAME() AS DatabaseName,
    dso.edition AS ServiceTier,
    dso.service_objective AS ServiceObjective,
    dso.elastic_pool_name AS ElasticPoolName,
    CASE
        WHEN dso.elastic_pool_name IS NULL
            THEN 'Single Database'
        ELSE 'Elastic Pool'
    END AS DeploymentModel
FROM sys.database_service_objectives AS dso
WHERE dso.database_id = DB_ID();

/*
 Example service objective:

 GP_S_Gen5_2

 GP   = General Purpose
 S    = Serverless
 Gen5 = Standard-series hardware
 2    = Maximum vCores
*/