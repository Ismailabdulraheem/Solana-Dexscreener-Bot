-- 1. How many snapshots does each pool have?
SELECT CASE
         WHEN n = 1 THEN '1'
         WHEN n = 2 THEN '2'
         WHEN n BETWEEN 3 AND 5 THEN '3-5'
         WHEN n BETWEEN 6 AND 20 THEN '6-20'
         WHEN n BETWEEN 21 AND 100 THEN '21-100'
         ELSE '100+' END AS bucket,
       COUNT(*) AS pools
FROM (SELECT pair_address, COUNT(*) AS n
      FROM pool_snapshots GROUP BY pair_address)
GROUP BY bucket;



WITH last AS (
  SELECT pair_address, 
  MAX(snapshot_at) AS last_seen
  FROM pool_snapshots GROUP BY pair_address
)
SELECT COUNT(*) AS null_pools,
       SUM(prev_liq < 1000)  AS prev_liq_low,
       SUM(prev_liq >= 1000) AS prev_liq_ok
FROM (
  SELECT l.pair_address,
    (SELECT liquidity_usd FROM pool_snapshots p
      WHERE p.pair_address = l.pair_address AND p.snapshot_at = l.last_seen) AS last_liq,
    (SELECT liquidity_usd FROM pool_snapshots p
      WHERE p.pair_address = l.pair_address AND p.liquidity_usd IS NOT NULL
      ORDER BY snapshot_at DESC LIMIT 1) AS prev_liq
  FROM last l
)
WHERE last_liq IS NULL;