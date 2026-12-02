select
    ticket_id,
    account_id,
    cast(opened_at as date) as opened_on,
    opened_at,
    closed_at,
    ticket_priority,
    ticket_category,
    ticket_status,
    resolution_hours,
    1 as ticket_count
from {{ ref('int_ticket_lifecycle') }}
