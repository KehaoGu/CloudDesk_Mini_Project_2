with users_by_account as (
    select
        account_id,
        count(*) as user_count
    from {{ ref('stg_users') }}
    group by account_id
),

active_subscriptions_by_account as (
    select
        account_id,
        count(*) as active_subscription_count,
        sum(monthly_recurring_revenue) as active_mrr
    from {{ ref('stg_subscriptions') }}
    where subscription_status = 'active'
    group by account_id
)

select
    accounts.account_id,
    accounts.company_name,
    accounts.industry,
    accounts.region_code,
    accounts.signed_up_on,
    coalesce(users.user_count, 0) as user_count,
    coalesce(subscriptions.active_subscription_count, 0) as active_subscription_count,
    coalesce(subscriptions.active_mrr, 0) as active_mrr
from {{ ref('stg_accounts') }} as accounts
left join users_by_account as users using (account_id)
left join active_subscriptions_by_account as subscriptions using (account_id)
