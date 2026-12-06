# Azure SQL Managed Instance admin scripts

Read-only scripts for day-to-day checks on Azure SQL Managed Instance. Nothing here changes or deletes data. All names are placeholders.

## Contents

| File | What it does |
|---|---|
| [sql/instance-resource-usage.sql](sql/instance-resource-usage.sql) | CPU and storage use over the last 24 hours |
| [sql/database-sizes.sql](sql/database-sizes.sql) | Data and log size of each database, largest first |
| [sql/blocking-sessions.sql](sql/blocking-sessions.sql) | Blocked requests, who blocks them and the blocked statement |
| [scripts/Get-SqlMiBackupRetention.ps1](scripts/Get-SqlMiBackupRetention.ps1) | Instances, databases and short-term backup retention days |

## Usage

T-SQL: connect to the managed instance with SSMS or Azure Data Studio and run the file. `instance-resource-usage.sql` must run in the `master` database. The blocking query needs the VIEW SERVER STATE permission.

PowerShell:

    Install-Module Az.Accounts, Az.Sql -Scope CurrentUser
    .\scripts\Get-SqlMiBackupRetention.ps1 -ResourceGroupName "<resource-group>"

## Notes

- Never commit query results. They contain real database and server names, and `.gitignore` blocks common export formats
- Run against a non-production instance first
- Automated backups on Managed Instance are not listed in `msdb`, so retention is read through the Azure API instead

## Status

These scripts have not yet been run against a managed instance. Test them in a non-production environment before relying on them.
