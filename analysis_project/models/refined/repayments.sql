select
  loan_id,
  user_id,
  date(event_date) as payment_date,
  amount_trans as payment_amount,
  principalamount_trans as principal_paid,
  interestamount_trans as interest_paid,
  feesamount_trans as fees_paid,
  penaltyamount_trans as penalty_paid,
  taxoninterestamount_trans,
   taxonfeesamount_trans,
   taxonpenaltyamount_trans,
 repayment_transaction_id
from {{ ref('AE_challenge_repayments') }}
