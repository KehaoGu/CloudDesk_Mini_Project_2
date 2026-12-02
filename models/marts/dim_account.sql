select
    account_id,
    company_name,
    industry,
    region_code,
    signed_up_on,
    user_count,
    active_subscription_count,
    active_mrr
from {{ ref('int_account_activity') }}
