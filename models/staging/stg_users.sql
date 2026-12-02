select
    cast(user_id as integer) as user_id,
    cast(account_id as integer) as account_id,
    nullif(trim(email), '') as email,
    lower(trim(role)) as user_role,
    cast(created_at as date) as created_on,
    cast(nullif(trim(cast(last_login as varchar)), '') as date) as last_login_on,
    cast(updated_at as timestamp) as updated_at
from {{ source('clouddesk_raw', 'users') }}
