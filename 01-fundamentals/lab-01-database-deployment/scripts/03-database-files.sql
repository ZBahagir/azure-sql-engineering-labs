/*
========================================================================
 Project    : Azure SQL Engineering Labs
 Lab        : 01 - Azure SQL Database Deployment
 Script     : 03-database-files.sql
 Author     : Zahra Bahagir

 Purpose:
     Examine database file allocation, maximum file sizes,
     file growth settings and file status.

 Platform:
     Azure SQL Database

 Impact:
     Read-only metadata query.
========================================================================
*/

SET NOCOUNT ON;

SELECT
    DB_NAME() AS DatabaseName,
    file_id AS FileID,
    name AS LogicalFileName,
    type_desc AS FileType,

    CAST(
        size / 128.0
        AS DECIMAL(18,2)
    ) AS CurrentSizeMB,

    CASE
        WHEN max_size = -1 THEN NULL
        ELSE CAST(
            max_size / 128.0
            AS DECIMAL(18,2)
        )
    END AS MaxSizeMB,

    CASE
        WHEN growth = 0 THEN 'Disabled'

        WHEN is_percent_growth = 1 THEN
            CONCAT(growth, '%')

        ELSE
            CONCAT(
                CAST(growth / 128.0 AS DECIMAL(18,2)),
                ' MB'
            )
    END AS FileGrowth,

    state_desc AS FileState

FROM sys.database_files
ORDER BY file_id;

/*
 SQL Server stores file sizes in 8 KB pages.

 128 pages = 1 MB

 The file metadata maximum may differ from the effective
 storage limits enforced by Azure SQL Database.

| LogicalFileName | FileType   | CurrentSizeMB | MaxSizeMB | FileGrowth |
|-----------------|------------|---------------|-----------|------------|
| data_0          | ROWS       | 32.00         | 32768.00  | 16.00 MB   |
| log             | LOG        | 8.00          | 184320.00 | 16.00 MB   |
| XTP             | FILESTREAM | 0.00          | NULL      | Disabled   |
*/