-- Each subscription in the current extract needs exactly one current snapshot version.
-- Duplicate current versions can double-count MRR in historical reporting.
select subscriptions.subscription_id
from {{ ref('stg_subscriptions') }} as subscriptions
left join {{ ref('subscription_history') }} as history
    on subscriptions.subscription_id = history.subscription_id
    and history.dbt_valid_to is null
group by subscriptions.subscription_id
having count(history.subscription_id) <> 1
