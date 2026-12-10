
/*
Project: Weekly Business Intelligence Dashboard
Purpose: Create the project database
Author: AYAXLNT
*/

-- Check whether the database already exists
IF DB_ID('WeeklyBusinessIntelligence') IS NULL
BEGIN
    CREATE DATABASE WeeklyBusinessIntelligence;
    PRINT 'Database created successfully.';
END
ELSE
BEGIN
    PRINT 'Database already exists.';
END;
GO
