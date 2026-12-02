select
    cast(ticket_id as integer) as ticket_id,
    cast(account_id as integer) as account_id,
    cast(opened_at as timestamp) as opened_at,
    cast(nullif(trim(cast(closed_at as varchar)), '') as timestamp) as closed_at,
    lower(trim(priority)) as ticket_priority,
    lower(trim(category)) as ticket_category,
    lower(trim(status)) as ticket_status,
    cast(updated_at as timestamp) as updated_at
from {{ source('clouddesk_raw', 'tickets') }}
