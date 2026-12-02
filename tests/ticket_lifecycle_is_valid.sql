-- Open tickets must have no close time. Closed and resolved tickets need
-- a close time at or after opening. Violations distort backlog and time-to-close KPIs.
select ticket_id, ticket_status, opened_at, closed_at
from {{ ref('fct_tickets') }}
where (ticket_status = 'open' and closed_at is not null)
    or (ticket_status in ('closed', 'resolved') and closed_at is null)
    or closed_at < opened_at
