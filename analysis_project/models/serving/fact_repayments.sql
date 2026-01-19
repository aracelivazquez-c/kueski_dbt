select
  loan_id,
  date_trunc('month', payment_date) as payment_month,
  sum(payment_amount) as total_paid,
  sum(principal_paid) as principal_paid,
  sum(interest_paid + fees_paid + penalty_paid) as revenue
from {{ ref('repayments') }}
group by loan_id, date_trunc('month', payment_date)
