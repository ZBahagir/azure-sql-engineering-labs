/*
========================================================================
 Project    : Azure SQL Engineering Labs
 Lab        : 01 - Azure SQL Database Deployment
 Script     : 01-engine-identification.sql
 Author     : Zahra Bahagir

 Purpose:
     Identify the database engine, product version, current database
     and authentication context.

 Platform:
     Azure SQL Database

 Impact:
     Read-only metadata query.
========================================================================
*/

SET NOCOUNT ON;

SELECT
    @@VERSION AS SQLVersion,
    @@SERVERNAME AS ServerName,
    DB_NAME() AS DatabaseName,
    SUSER_SNAME() AS LoginName,
    USER_NAME() AS DatabaseUser,
    SERVERPROPERTY('Edition') AS Edition,
    SERVERPROPERTY('EngineEdition') AS EngineEdition,
    SERVERPROPERTY('ProductVersion') AS ProductVersion,
    SERVERPROPERTY('ProductLevel') AS ProductLevel;

/*
 EngineEdition reference:

 5 = Azure SQL Database
 8 = Azure SQL Managed Instance

 Azure SQL Database product version numbers should not be
 directly compared with traditional SQL Server versions.
*/