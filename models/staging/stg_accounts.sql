select
    cast(account_id as integer) as account_id,
    nullif(trim(company_name), '') as company_name,
    nullif(trim(industry), '') as industry,
    upper(trim(region)) as region_code,
    cast(signup_date as date) as signed_up_on,
    cast(updated_at as timestamp) as updated_at
from {{ source('clouddesk_raw', 'accounts') }}
