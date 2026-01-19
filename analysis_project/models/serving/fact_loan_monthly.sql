select
  l.loan_id,
  l.user_id,
  l.limit_month,
  l.disbursed_date,
  date_trunc('month', l.disbursed_date) as vintage,
  strftime(date_trunc('month', l.disbursed_date), '%Y-%m') as vintage_text,
    datediff('month', vintage, limit_month) as mob,

  -- Dimensiones de usuario
  u.risk_band_production,
  u.risk_segment,
  u.channel,
  u.state,

  l.founded_amount,
  l.capital_balance,
  l.charge_off,
  l.cogs_total_cost,

  -- Revenue
  coalesce(r.revenue, 0) as revenue_monthly,

  -- Revenue acumulado
  sum(coalesce(r.revenue, 0)) over (
    partition by l.loan_id
    order by l.limit_month
    rows between unbounded preceding and current row
  ) as revenue_cumulative,

  -- Márgenes mensuales
  coalesce(r.revenue, 0)
    - coalesce(l.charge_off, 0)
    as financial_margin_monthly,

  coalesce(r.revenue, 0)
    - coalesce(l.charge_off, 0)
    - coalesce(l.cogs_total_cost, 0)
    as contribution_margin_monthly,

  -- Margen acumulado 
  sum(
    coalesce(r.revenue, 0)
    - coalesce(l.charge_off, 0)
    - coalesce(l.cogs_total_cost, 0)
  ) over (
    partition by l.loan_id
    order by l.limit_month
    rows between unbounded preceding and current row
  ) as contribution_margin_cumulative,
  -- Delinquency buckets clean
  l.dpd_bucket,
  l.late_days

from {{ ref('loans') }} l
left join {{ ref('fact_repayments') }} r
  on l.loan_id = r.loan_id
  and l.limit_month = r.payment_month
left join {{ ref('users') }} u
  on l.user_id = u.user_id
