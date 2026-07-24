select
    attname as name
  , atttypid::int4 as oid
  , case when atttypid = 1700
    then case when (atttypmod - 4) >> 16 = -1
    then 10 else (atttypmod - 4) >> 16 end
    else 0 end as precision
  , case when atttypid = 1700
    then case when (atttypmod - 4) >> 16 = -1
    then 0 else (atttypmod - 4) & 65535 end
    else 0 end as scale
  , attndims as nested
from pg_attribute
where attrelid = '{}'::regclass
and attnum > 0 and not attisdropped
order by attnum;
