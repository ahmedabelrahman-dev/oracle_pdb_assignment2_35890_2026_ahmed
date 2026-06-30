-- TASK 1 — Main PDB Creation and User Configuration

-- Create the PDB
CREATE PLUGGABLE DATABASE ah_pdb_35890_2026
ADMIN USER pdbadmin IDENTIFIED BY admin123
FILE_NAME_CONVERT = ('C:\AHMEDORACLE21C\ORADATA\MYDATABASE\PDBSEED\',
                      'C:\AHMEDORACLE21C\ORADATA\MYDATABASE\AH_PDB_35890_2026\');

-- Open the PDB
ALTER PLUGGABLE DATABASE ah_pdb_35890_2026 OPEN;

-- Save state so it auto-opens on future restarts
ALTER PLUGGABLE DATABASE ah_pdb_35890_2026 SAVE STATE;

-- Verify it's open
SELECT name, open_mode FROM v$pdbs;

-- Switch session into the PDB
ALTER SESSION SET CONTAINER = ah_pdb_35890_2026;

-- Create the user inside the PDB
CREATE USER ahmed_plsqlauca_35890_2026 IDENTIFIED BY admin123;

-- Grant privileges
GRANT CONNECT, RESOURCE, DBA TO ahmed_plsqlauca_35890_2026;
GRANT UNLIMITED TABLESPACE TO ahmed_plsqlauca_35890_2026;

-- Check listener and port
-- (run in Windows CMD, not SQL*Plus)
-- lsnrctl status

-- Verify login as the new user (Easy Connect syntax, listener on port 1522)
CONNECT ahmed_plsqlauca_35890_2026/admin123@localhost:1522/ah_pdb_35890_2026

-- Confirm identity
SHOW USER;

-- TASK 2 — Temporary PDB Creation and Deletion

-- Reconnect as sysdba
CONNECT sys/admin123 AS SYSDBA

-- Create temporary PDB
CREATE PLUGGABLE DATABASE ah_to_delete_pdb_35890_2026
ADMIN USER ahmed IDENTIFIED BY admin123
FILE_NAME_CONVERT = ('C:\AHMEDORACLE21C\ORADATA\MYDATABASE\PDBSEED\',
                      'C:\AHMEDORACLE21C\ORADATA\MYDATABASE\AH_TO_DELETE_PDB_35890_2026\');

-- Verify it exists
SELECT name, open_mode FROM v$pdbs;

-- Open it
ALTER PLUGGABLE DATABASE ah_to_delete_pdb_35890_2026 OPEN;

-- Close it (required before drop)
ALTER PLUGGABLE DATABASE ah_to_delete_pdb_35890_2026 CLOSE IMMEDIATE;

-- Drop it completely, including datafiles
DROP PLUGGABLE DATABASE ah_to_delete_pdb_35890_2026 INCLUDING DATAFILES;

-- Confirm it's gone
SELECT name FROM v$pdbs;

-- TASK 3 — OEM Express (diagnostic commands run so far)

-- Switch into PDB
ALTER SESSION SET CONTAINER = ah_pdb_35890_2026;

-- Check EM Express HTTPS port (PDB level — returned 0)
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT FROM DUAL;

-- Check EM Express HTTPS port at CDB root level (returned 5501)
CONNECT sys/admin123 AS SYSDBA
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT FROM DUAL;

-- Verify XDB component status
SELECT COMP_NAME, STATUS FROM DBA_REGISTRY WHERE COMP_ID = 'XDB';

-- Reset/reinitialize the EM Express HTTPS listener
EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(0);
EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5501);

-- Check account lock status (PDB user)
ALTER SESSION SET CONTAINER = ah_pdb_35890_2026;
SELECT username, account_status FROM dba_users WHERE username = 'AHMED_PLSQLAUCA_35890_2026';

-- Unlock and reset password
ALTER USER ahmed_plsqlauca_35890_2026 ACCOUNT UNLOCK;
ALTER USER ahmed_plsqlauca_35890_2026 IDENTIFIED BY admin123;

-- Check SYS account status
SELECT username, account_status FROM dba_users WHERE username = 'SYS';

-- Windows CMD commands used alongside
lsnrctl status
lsnrctl start
netstat -ano | findstr 5501