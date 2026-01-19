with raw_loans as (
select
  loan_id,
  user_id,
  date(disbursed_date) as disbursed_date,
  date(limit_month) as limit_month,
  term,
  interestrate,
  original_schedule,
   requested_amount,
  founded_amount,
  cogs_total_cost,
  charge_off,
  capital_balance,
  delinquency_status,
  ------se completa campo delinquency_status cuando aparece con valor null para poner el valor inmediato anterior
case 
	-----creditos con un solo registro
when l.delinquency_status ='null' and date_trunc('month',l.disbursed_date )=limit_month then 'Current'
-----completar delinquency de creditos Sold o que salen de la cartera
when l.delinquency_status ='null' then lag(delinquency_status) over (partition by loan_id order by limit_month asc)
----casos en donde se conserva el valor original
when l.delinquency_status  is not null and l.delinquency_status<>'null' then  l.delinquency_status
end delinquency_status_complete,
case
    when delinquency_status_complete = 'Current' then 0
    when delinquency_status_complete like 'Past due (1-29%' then 30
    when delinquency_status_complete like 'Past due (30-59%' then 60
    when delinquency_status_complete like 'Past due (60-89%' then 90
    when delinquency_status_complete like 'Past due (90%' then 120
    when delinquency_status_complete like 'Past due (180%' then 210
    else null
  end as dpd_bucket,
rank() over (partition by loan_id, delinquency_status order by limit_month asc) rn
from {{ ref('AE_challenge_loans') }} as l)

select r.*,
---------se crea campo de mora con buckets consecutivos y no agrupados
case when rn=1 then dpd_bucket
when rn>=2 then dpd_bucket +((rn-1)*30) end as late_days
from raw_loans r
