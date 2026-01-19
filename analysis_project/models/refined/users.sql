select
  user_id,
  date(acquisition_date) as acquisition_date,
  acquisition_cost as cac,
  channel,
  risk_band_production,
  case when risk_band_production in ('null','missing_score') then null
  else cast(risk_band_production as float) end as risk_band_production_float,
  CASE
        WHEN risk_band_production_float <= 2 THEN '1. Low'
        WHEN risk_band_production_float > 2 AND risk_band_production_float <= 4 THEN '2. Medium'
        WHEN risk_band_production_float > 4 THEN '3. High'
        ELSE '4. Missing score'
    END AS risk_segment,
  state,
  city
from {{ ref('AE_challenge_customer') }}