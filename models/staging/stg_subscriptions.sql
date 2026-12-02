select
    cast(subscription_id as integer) as subscription_id,
    cast(account_id as integer) as account_id,
    lower(trim(plan)) as plan_name,
    cast(seats as integer) as seat_count,
    cast(mrr as decimal(12, 2)) as monthly_recurring_revenue,
    lower(trim(status)) as subscription_status,
    cast(started_at as date) as started_on,
    cast(updated_at as timestamp) as updated_at
from {{ source('clouddesk_raw', 'subscriptions') }}
