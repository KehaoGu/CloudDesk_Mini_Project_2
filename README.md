# CloudDesk support analytics

Mini Project 2 builds a dbt pipeline for CloudDesk, a B2B SaaS company. The marts support ticket volume, open backlog and time to close by account and region. The account dimension also shows user counts and current active monthly recurring revenue (MRR).

## Run locally

Use Python 3.12 and run these commands from the repository root.

```sh
python -m venv .venv
```

Activate with `source .venv/bin/activate` on macOS or Linux, or `.\.venv\Scripts\Activate.ps1` on Windows PowerShell. Then run:

```sh
python -m pip install -r requirements.txt
dbt seed --profiles-dir .
dbt run --profiles-dir .
dbt snapshot --profiles-dir .
dbt test --profiles-dir .
dbt docs generate --profiles-dir .
dbt docs serve --profiles-dir .
```

The included profile creates a local DuckDB database. The four CSV seeds land in the raw schema and are declared as dbt sources. Use the lineage graph button in dbt Docs to view the DAG. The snapshot must run before the first full test suite because two tests query its history table.

## Models and business definitions

| Layer | Models | Grain and logic |
| --- | --- | --- |
| Staging | `stg_accounts`, `stg_subscriptions`, `stg_users`, `stg_tickets` | One row per source entity. Stage IDs and dates with explicit types, standardize categorical casing, and preserve missing industry, last login and closure dates as null. |
| Intermediate | `int_account_activity` | One row per account. Aggregate users and active subscriptions independently before joining them to accounts, so multiple users and subscriptions cannot multiply MRR. |
| Intermediate | `int_ticket_lifecycle` | One row per ticket. Compute elapsed hours from ticket opening to closure. Open tickets have null resolution hours. |
| Mart | `dim_account` | One row per account, including region, all users in the extract, active subscription count and active MRR. |
| Mart | `fct_tickets` | One row per ticket. Join to `dim_account` on `account_id`. Sum `ticket_count` for volume, filter `ticket_status = 'open'` for backlog and average `resolution_hours` for completed tickets. Account MRR remains an account-level measure. |
| Snapshot | `subscription_history` | One row per observed subscription version. |

## Subscription history

The timestamp strategy uses `subscription_id` as the business key and `updated_at` as the change signal. If a later extract advances the timestamp for a subscription, dbt expires the old version and inserts the new plan, seats, MRR and status. `dbt_valid_to` is null for the current version. This pipeline builds history as successive extracts arrive. The supplied CSV is a single extract. The source must advance `updated_at` when a tracked record changes.

## Test annotations

Every generic test has a dataset-specific explanation under `config.meta.annotation` in the layer's schema YAML or the snapshot YAML. Both custom SQL tests explain their business rule and reporting consequence in their header comments.

| Test type | Example | Reporting consequence if it fails |
| --- | --- | --- |
| Unique | `dim_account.account_id` | Joining tickets to duplicate account rows inflates ticket volume by region. |
| Not null | `fct_tickets.opened_at` | Affected tickets cannot be assigned to a reporting date or measured for time to close. |
| Accepted values | `stg_subscriptions.subscription_status` | Unknown status codes can silently understate the active MRR rollup. |
| Relationships | `fct_tickets.account_id` → `dim_account.account_id` | Tickets without matching accounts disappear from an inner join or lack regional attribution. |
| Custom SQL | `ticket_lifecycle_is_valid` | Open tickets with close times and completed tickets with missing or impossible close times undermine backlog and time-to-close reporting. |
| Custom SQL | `subscription_has_one_current_version` | Multiple current versions can double-count MRR. Missing current versions leave subscriptions out of the historical reporting view. |

## Screencast walkthrough

Use the first three minutes to tour the folders, then trace two paths in the dbt Docs DAG. Follow tickets → staging → lifecycle → fact to show how open tickets remain in the fact with null resolution hours. Follow accounts, users and subscriptions → staging → account activity → dimension to explain why the two aggregates happen before the joins. Open the subscription snapshot YAML, explain which field triggers a new version, and show the successful run and test summaries.

Reserve the final two minutes for the live prompt released at submission time. Open and read it on camera, implement it live, explain the change and run the relevant dbt command to verify it.
