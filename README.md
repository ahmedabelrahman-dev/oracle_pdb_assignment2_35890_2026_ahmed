# Individual Assignment II: Oracle Pluggable Database (PDB) Administration

## 1. Assignment Overview
The objective of this assignment is to demonstrate practical competency in Oracle Multitenant Architecture by creating, managing, and configuring Pluggable Databases (PDBs), creating localized user schemas within a specific container context, and setting up Oracle Enterprise Manager (OEM) Database Express for administrative monitoring.

## 2. Oracle Environment
* **Oracle Database Version:** Oracle Database 21c
* **Operating System:** Microsoft Windows
* **Container Database (CDB):** MYDATABASE
* **Tools Used:** SQL*Plus, Windows Services Management Console, Oracle Enterprise Manager (EM Express), GitHub

## 3. Task Documentation

### Task 1: PDB Creation and User Configuration
* **PDB Creation:** The pluggable database `ah_pdb_35890_2026` was successfully created from the seed database using `CREATE PLUGGABLE DATABASE` with a `FILE_NAME_CONVERT` clause mapping the PDB seed directory to a new datafile directory under `C:\AHMEDORACLE21C\ORADATA\MYDATABASE\`.
* **Open and Save State:** The PDB was opened using `ALTER PLUGGABLE DATABASE ah_pdb_35890_2026 OPEN;` and persisted across restarts using `SAVE STATE`.
* **Session Alteration:** The session context was switched from the root container (`CDB$ROOT`) to the new pluggable database using `ALTER SESSION SET CONTAINER = ah_pdb_35890_2026;`.
* **User Provisioning:** The local database user `ahmed_plsqlauca_35890_2026` was created inside the PDB and granted `CONNECT`, `RESOURCE`, `DBA`, and `UNLIMITED TABLESPACE` privileges.
* **Login Verification:** Successfully connected as the new user via SQL*Plus using Oracle Easy Connect syntax (`username/password@host:port/service_name`) and confirmed identity using `SHOW USER;`.

### Task 2: Temporary PDB Creation and Deletion
* **Instantiation:** Created a temporary pluggable database named `ah_to_delete_pdb_35890_2026` from the root container, following the same `FILE_NAME_CONVERT` pattern used in Task 1.
* **Verification of Existence:** Confirmed the PDB was registered using `SELECT name, open_mode FROM v$pdbs;`.
* **Open:** Opened the PDB using `ALTER PLUGGABLE DATABASE ah_to_delete_pdb_35890_2026 OPEN;`.
* **Removal Cycle:** Closed the PDB with `ALTER PLUGGABLE DATABASE ... CLOSE IMMEDIATE;`, then permanently removed it along with its datafiles using `DROP PLUGGABLE DATABASE ah_to_delete_pdb_35890_2026 INCLUDING DATAFILES;`.
* **Confirmation:** Re-queried `v$pdbs` to confirm the temporary PDB no longer existed in the container database.

### Task 3: Oracle Enterprise Manager (OEM) Configuration
* Queried `DBMS_XDB_CONFIG.GETHTTPSPORT` to identify the active EM Express HTTPS port for the CDB, which was found to be **5501** (not the Oracle default of 5500, which was already bound by another listener service).
* Verified the `XDB` component status as `VALID` via `DBA_REGISTRY`.
* Confirmed the Oracle Net Listener was running on a non-default port (**1522**) using `lsnrctl status`, and confirmed the PDB service `ah_pdb_35890_2026` was properly registered with the listener.
* Reset and reinitialized the EM Express HTTPS listener (`SETHTTPSPORT(0)` then `SETHTTPSPORT(5501)`) to rule out a stale listener state.
* Attempted to access `https://localhost:5501/em` and `https://127.0.0.1:5501/em` using the PDB-specific Container Name login (`ah_pdb_35890_2026`), with verified-correct credentials for the provisioned user.
* **Status:** OEM Database Express login is still being troubleshot. The login form correctly accepts the username, password, and Container Name, but a separate browser-native HTTP authentication popup repeatedly intercepts the session before the OEM dashboard loads, regardless of browser (tested in Brave, Edge, and Incognito/InPrivate sessions). Ruled out: account lockout (confirmed `OPEN` status for both the PDB user and SYS), saved Windows Credential Manager entries (none present), and DNS/listener misconfiguration. Currently investigating antivirus HTTPS interception and Windows proxy settings as the likely cause.

## 4. Challenges and Solutions
* **Challenge 1 (ORA-65005 / Path Pattern Mismatch):** Attempting directory translation using UNIX-style forward-slashes (`/`) on a native Windows OS environment resulted in PDB creation failures.
  * *Solution:* Queried `v$datafile` to identify the exact existing datafile path structure, then adjusted `FILE_NAME_CONVERT` syntax to use Windows-compliant backslash (`\`) directory paths matching the live environment.

* **Challenge 2 (ORA-65096 / Context Errors):** Attempting to run `CREATE USER` while still connected to the `CDB$ROOT` container threw a common-user naming validation exception.
  * *Solution:* Explicitly switched context into the target PDB using `ALTER SESSION SET CONTAINER = ah_pdb_35890_2026;` before creating the local user.

* **Challenge 3 (ORA-12154 / Invalid Connect Identifier):** Initial attempts to log in as the newly created PDB user using a `database_name/pdb_name` style connect string failed, since this is not valid Oracle Net syntax.
  * *Solution:* Switched to Oracle Easy Connect format (`host:port/service_name`), and used `lsnrctl status` to identify the correct listener port. Discovered the listener was running on a non-standard port (**1522** instead of the default 1521), which was the actual root cause of the failed connection.

* **Challenge 4 (ORA-12542 / EM Express Port Conflict):** Attempting to set the EM Express HTTPS port to the Oracle default (5500) at the PDB level failed with "address already in use."
  * *Solution:* Determined that EM Express in a multitenant environment uses a single shared HTTPS port at the CDB level (not per-PDB), and that port was already bound to 5501. Queried `DBMS_XDB_CONFIG.GETHTTPSPORT` from the CDB root to confirm the active port and used that instead.

* **Challenge 5 (Browser Authentication Loop on OEM Login — Unresolved):** When navigating to the EM Express login page, a native browser "Sign in" dialog repeatedly appears and loops back regardless of credentials entered, blocking access to the dashboard. This occurs consistently across multiple browsers (Brave, Edge) and in private/incognito sessions, ruling out cached browser data as the cause.
  * *Investigation so far:* Confirmed both the SYS account and the PDB user account are `OPEN` (not locked); confirmed no stale credentials exist in Windows Credential Manager; confirmed the listener and XDB HTTPS service are active and correctly bound to a single process on port 5501.
  * *Status:* Actively troubleshooting — next steps include testing with antivirus HTTPS/SSL scanning temporarily disabled and checking for a configured system proxy in Windows network settings.

## 5. Lessons Learned
* Gained hands-on understanding of Oracle Multitenant Architecture, including the relationship between a CDB, its seed PDB, and pluggable databases created from it.
* Learned to correctly translate datafile paths between the PDB seed and new pluggable databases on a Windows file system using `FILE_NAME_CONVERT`.
* Understood the importance of session container context (`ALTER SESSION SET CONTAINER`) when performing user and privilege management inside a specific PDB versus the CDB root.
* Learned Oracle Net Easy Connect syntax and how to diagnose listener configuration using `lsnrctl status`, including identifying non-default ports.
* Learned that EM Express HTTPS configuration is managed at the CDB level via `DBMS_XDB_CONFIG`, and gained experience using systematic, layered troubleshooting (database-level checks, account status checks, listener checks, then browser/network-level checks) to isolate the root cause of a connectivity issue.

## 6. Integrity Statement
I confirm that this assignment represents my own practical work, screenshots, and documentation. All external resources consulted have been properly acknowledged.