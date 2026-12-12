/*
========================================================================
 Project    : Azure SQL Engineering Labs
 Lab        : 01 - Azure SQL Database Deployment
 Script     : 10-in-memory-oltp-support.sql
 Author     : Zahra Bahagir

 Purpose:
     Determine In-Memory OLTP support and investigate
     database filegroups and XTP-related metadata.

 Platform:
     Azure SQL Database

 Impact:
     Read-only metadata queries.
========================================================================
*/

SET NOCOUNT ON;

-- 1. Check In-Memory OLTP support

SELECT
    DB_NAME() AS DatabaseName,

    DATABASEPROPERTYEX(
        DB_NAME(),
        'IsXTPSupported'
    ) AS IsXTPSupported;


-- 2. Review database filegroups

SELECT
    data_space_id AS DataSpaceID,
    name AS FilegroupName,
    type_desc AS FilegroupType,
    is_default AS IsDefault,
    is_read_only AS IsReadOnly

FROM sys.filegroups
ORDER BY data_space_id;


-- 3. Investigate FILESTREAM metadata

SELECT
    file_id AS FileID,
    name AS LogicalFileName,
    type_desc AS FileType,
    state_desc AS FileState,
    data_space_id AS DataSpaceID

FROM sys.database_files
WHERE type_desc = 'FILESTREAM';

/*
 IsXTPSupported reference:

 0 = Not supported
 1 = Supported

 Internal XTP metadata alone is insufficient to determine
 whether In-Memory OLTP is available.
*/