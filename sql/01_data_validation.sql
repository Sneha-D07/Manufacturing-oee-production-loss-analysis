CREATE DATABASE manufacturing_oee;

USE manufacturing_oee;

-- =========================================
-- 1. DATASET OVERVIEW
-- =========================================

SELECT
    (SELECT COUNT(*) FROM machines) AS machines,
    (SELECT COUNT(*) FROM production_weeks) AS weeks,
    (SELECT COUNT(*) FROM production_days) AS days,
    (SELECT COUNT(*) FROM shifts) AS shifts,
    (SELECT COUNT(*) FROM shift_runs) AS production_runs;
    
-- =========================================
-- 2. CALCULATION VALIDATION
-- =========================================

SELECT COUNT(*) AS mismatched_records
FROM shift_runs
WHERE run_minutes <> (planned_minutes - downtime_minutes);

SELECT COUNT(*) AS mismatched_records
FROM shift_runs
WHERE good_parts <> (total_parts - scrap_parts);


SELECT COUNT(*) AS mismatched_records
FROM shift_runs
WHERE ROUND(scrap_rate, 3) <>
      ROUND(scrap_parts / total_parts, 3);

-- Checks selected key columns in shift_runs for NULL values.
-- =========================================
-- 3. MISSING VALUE VALIDATION
-- =========================================      
      
SELECT
    COUNT(*) AS total_records,
    SUM(machine_id IS NULL) AS missing_machine_id,
    SUM(shift_id IS NULL) AS missing_shift_id,
    SUM(downtime_minutes IS NULL) AS missing_downtime,
    SUM(total_parts IS NULL) AS missing_total_parts,
    SUM(scrap_parts IS NULL) AS missing_scrap_parts,
    SUM(good_parts IS NULL) AS missing_good_parts
FROM shift_runs;

-- =========================================
-- 4. DUPLICATE VALIDATION
-- =========================================

SELECT
    machine_id,
    shift_id,
    COUNT(*) AS record_count
FROM shift_runs
GROUP BY machine_id, shift_id
HAVING COUNT(*) > 1;

SELECT
    id,
    COUNT(*) AS record_count
FROM machines
GROUP BY id
HAVING COUNT(*) > 1;

SELECT
    id,
    COUNT(*) AS record_count
FROM production_weeks
GROUP BY id
HAVING COUNT(*) > 1;

SELECT
    id,
    COUNT(*) AS record_count
FROM production_days
GROUP BY id
HAVING COUNT(*) > 1;

SELECT
    id,
    COUNT(*) AS record_count
FROM shifts
GROUP BY id
HAVING COUNT(*) > 1;

-- =========================================
-- 5. FOREIGN KEY VALIDATION
-- =========================================

SELECT sr.machine_id
FROM shift_runs sr
LEFT JOIN machines m
    ON sr.machine_id = m.id
WHERE m.id IS NULL;

SELECT sr.shift_id
FROM shift_runs sr
LEFT JOIN shifts s
    ON sr.shift_id = s.id
WHERE s.id IS NULL;

SELECT s.day_id
FROM shifts s
LEFT JOIN production_days pd
    ON s.day_id = pd.id
WHERE pd.id IS NULL;

SELECT pd.week_id
FROM production_days pd
LEFT JOIN production_weeks pw
    ON pd.week_id = pw.id
WHERE pw.id IS NULL;

-- =========================================
-- 6. BUSINESS RULE VALIDATION
-- =========================================

SELECT COUNT(*) AS invalid_downtime
FROM shift_runs
WHERE downtime_minutes < 0
   OR downtime_minutes > planned_minutes;
   
SELECT COUNT(*) AS invalid_scrap
FROM shift_runs
WHERE scrap_parts < 0
   OR scrap_parts > total_parts;
   
SELECT COUNT(*) AS invalid_production
FROM shift_runs
WHERE total_parts < 0
   OR good_parts < 0
   OR scrap_parts < 0;
   
SELECT COUNT(*) AS invalid_efficiency
FROM shifts
WHERE shift_efficiency <= 0
   OR shift_efficiency > 1;
   
SELECT COUNT(*) AS invalid_machine_rate
FROM machines
WHERE ideal_rate_per_min <= 0;

SELECT COUNT(*) AS missing_shift_time
FROM shifts
WHERE starts_at IS NULL;






















