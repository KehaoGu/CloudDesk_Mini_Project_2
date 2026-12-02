select
    ticket_id,
    account_id,
    opened_at,
    closed_at,
    ticket_priority,
    ticket_category,
    ticket_status,
    epoch(closed_at - opened_at) / 3600.0 as resolution_hours
from {{ ref('stg_tickets') }}
