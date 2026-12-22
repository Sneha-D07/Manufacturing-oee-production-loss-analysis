-- =====================================================
-- MANUFACTURING OEE & PRODUCTION LOSS ANALYSIS
-- Database: manufacturing_oee
-- Purpose: Analyze production performance and identify
--          production losses across machines and shifts.
-- =====================================================

USE manufacturing_oee;


-- =====================================================
-- 1. OVERALL PRODUCTION PERFORMANCE
-- Business Question:
-- How many total parts were produced, how many were
-- good parts, and how many were rejected as scrap?
-- =====================================================

SELECT
    SUM(total_parts) AS total_production,
    SUM(good_parts) AS total_good_parts,
    SUM(scrap_parts) AS total_scrap_parts
FROM shift_runs;

-- =====================================================
-- 2. PRODUCTION QUALITY ANALYSIS
-- Business Question:
-- What percentage of total production was rejected
-- as scrap?
-- Purpose:
-- Measure the factory's production quality.
-- =====================================================

SELECT
    SUM(total_parts) AS total_production,
    SUM(scrap_parts) AS total_scrap,
    ROUND(
        SUM(scrap_parts) * 100.0 / SUM(total_parts), 2
    ) AS scrap_rate_percentage
FROM shift_runs;

-- =====================================================
-- 3. PRODUCTION TIME & DOWNTIME ANALYSIS
-- Business Question:
-- How much planned production time was lost due
-- to downtime, and how much time was spent running?
-- Purpose:
-- Understand overall production time utilization.
-- =====================================================

SELECT
    SUM(planned_minutes) AS total_planned_minutes,
    SUM(downtime_minutes) AS total_downtime_minutes,
    SUM(run_minutes) AS total_run_minutes
FROM shift_runs;

-- =====================================================
-- 4. PRODUCTION LOSS BREAKDOWN
-- Business Question:
-- How much production time is lost due to equipment
-- problems versus production flow interruptions?
-- Purpose:
-- Identify the major categories of downtime.
-- =====================================================

SELECT
    SUM(equipment_loss_minutes) AS equipment_loss,
    SUM(flow_loss_minutes) AS flow_loss,
    SUM(downtime_minutes) AS total_downtime
FROM shift_runs;

-- =====================================================
-- 5. DETAILED DOWNTIME ANALYSIS
-- Business Question:
-- Which specific downtime causes contribute most
-- to total production losses?
-- Purpose:
-- Identify the main sources of lost production time.
-- =====================================================

SELECT
    SUM(breakdown_minutes) AS breakdown_loss,
    SUM(changeover_minutes) AS changeover_loss,
    SUM(material_wait_minutes) AS material_wait_loss,
    SUM(minor_stop_minutes) AS minor_stop_loss,
    SUM(downtime_minutes) AS total_downtime
FROM shift_runs;

-- =====================================================
-- 6. MACHINE-WISE PERFORMANCE ANALYSIS
-- Business Question:
-- How does production and downtime vary across
-- individual machines?
-- Purpose:
-- Identify machines with high production and
-- machines contributing significantly to downtime.
-- =====================================================

SELECT
    m.machine_code,
    m.line_name,
    SUM(sr.total_parts) AS total_production,
    SUM(sr.good_parts) AS good_parts,
    SUM(sr.scrap_parts) AS scrap_parts,
    SUM(sr.downtime_minutes) AS total_downtime
FROM shift_runs sr
JOIN machines m
    ON sr.machine_id = m.id
GROUP BY
    m.machine_code,
    m.line_name
ORDER BY total_downtime DESC;

-- =====================================================
-- 7. MACHINE-WISE QUALITY ANALYSIS
-- Business Question:
-- Which machines have the highest scrap rate?
-- Purpose:
-- Compare quality performance fairly across machines.
-- =====================================================

SELECT
    m.machine_code,
    SUM(sr.total_parts) AS total_production,
    SUM(sr.scrap_parts) AS total_scrap,
    ROUND(
        SUM(sr.scrap_parts) * 100.0 / SUM(sr.total_parts), 2
    ) AS scrap_rate_percentage
FROM shift_runs sr
JOIN machines m
    ON sr.machine_id = m.id
GROUP BY
    m.machine_code
ORDER BY scrap_rate_percentage DESC;

-- =====================================================
-- 8. SHIFT-WISE PERFORMANCE ANALYSIS
-- Business Question:
-- How does production and downtime vary across
-- Morning, Afternoon and Night shifts?
-- Purpose:
-- Compare production performance across shifts.
-- =====================================================

SELECT
    s.shift_name,
    SUM(sr.total_parts) AS total_production,
    SUM(sr.good_parts) AS good_parts,
    SUM(sr.scrap_parts) AS scrap_parts,
    SUM(sr.downtime_minutes) AS total_downtime
FROM shift_runs sr
JOIN shifts s
    ON sr.shift_id = s.id
GROUP BY
    s.shift_name
ORDER BY total_production DESC;

-- =====================================================
-- 9. SHIFT-WISE QUALITY ANALYSIS
-- Business Question:
-- Which shift has the highest percentage of scrap?
-- Purpose:
-- Compare quality performance fairly across shifts.
-- =====================================================

SELECT
    s.shift_name,
    SUM(sr.total_parts) AS total_production,
    SUM(sr.scrap_parts) AS total_scrap,
    ROUND(
        SUM(sr.scrap_parts) * 100.0 / SUM(sr.total_parts), 2
    ) AS scrap_rate_percentage
FROM shift_runs sr
JOIN shifts s
    ON sr.shift_id = s.id
GROUP BY
    s.shift_name
ORDER BY scrap_rate_percentage DESC;

-- =====================================================
-- 10. WEEKLY PRODUCTION TREND
-- Business Question:
-- How does production and downtime change week by week?
-- Purpose:
-- Identify changes in production performance over time.
-- =====================================================

SELECT
    pw.week_starts_at,
    SUM(sr.total_parts) AS total_production,
    SUM(sr.good_parts) AS good_parts,
    SUM(sr.scrap_parts) AS scrap_parts,
    SUM(sr.downtime_minutes) AS total_downtime
FROM shift_runs sr
JOIN shifts s
    ON sr.shift_id = s.id
JOIN production_days pd
    ON s.day_id = pd.id
JOIN production_weeks pw
    ON pd.week_id = pw.id
GROUP BY
    pw.week_starts_at
ORDER BY
    pw.week_starts_at;
    
 -- =====================================================
-- 11. WEEKLY QUALITY ANALYSIS
-- Business Question:
-- Which production week had the highest scrap rate?
-- Purpose:
-- Compare quality performance across production weeks.
-- =====================================================

SELECT
    pw.week_starts_at,
    SUM(sr.total_parts) AS total_production,
    SUM(sr.scrap_parts) AS total_scrap,
    ROUND(
        SUM(sr.scrap_parts) * 100.0 / SUM(sr.total_parts), 2
    ) AS scrap_rate_percentage
FROM shift_runs sr
JOIN shifts s
    ON sr.shift_id = s.id
JOIN production_days pd
    ON s.day_id = pd.id
JOIN production_weeks pw
    ON pd.week_id = pw.id
GROUP BY
    pw.week_starts_at
ORDER BY
    pw.week_starts_at;   
    
-- =====================================================
-- 12. DAILY PRODUCTION TREND
-- Business Question:
-- How does production and downtime vary by day?
-- Purpose:
-- Identify days with unusual production losses.
-- =====================================================

SELECT
    DATE(pd.day_starts_at) AS production_date,
    SUM(sr.total_parts) AS total_production,
    SUM(sr.good_parts) AS good_parts,
    SUM(sr.scrap_parts) AS scrap_parts,
    SUM(sr.downtime_minutes) AS total_downtime
FROM shift_runs sr
JOIN shifts s
    ON sr.shift_id = s.id
JOIN production_days pd
    ON s.day_id = pd.id
GROUP BY
    DATE(pd.day_starts_at)
ORDER BY
    production_date;    
    
-- =====================================================
-- 13. DAILY QUALITY ANALYSIS
-- Business Question:
-- Which production days experienced the highest
-- percentage of rejected parts?
-- Purpose:
-- Identify unusual daily quality performance.
-- =====================================================

SELECT
    DATE(pd.day_starts_at) AS production_date,
    SUM(sr.total_parts) AS total_production,
    SUM(sr.scrap_parts) AS total_scrap,
    ROUND(
        SUM(sr.scrap_parts) * 100.0 / SUM(sr.total_parts), 2
    ) AS scrap_rate_percentage
FROM shift_runs sr
JOIN shifts s
    ON sr.shift_id = s.id
JOIN production_days pd
    ON s.day_id = pd.id
GROUP BY
    DATE(pd.day_starts_at)
ORDER BY
    scrap_rate_percentage DESC;
    
-- =====================================================
-- 14. OVERALL OEE COMPONENTS
-- Business Question:
-- How efficiently did the factory use its planned
-- production time, production capacity and output quality?
-- Purpose:
-- Calculate the three components required for OEE.
-- =====================================================

SELECT
    ROUND(
        SUM(run_minutes) * 100.0 / SUM(planned_minutes), 2
    ) AS availability_percentage,

    ROUND(
        SUM(total_parts) * 100.0 / SUM(ideal_parts), 2
    ) AS performance_percentage,

    ROUND(
        SUM(good_parts) * 100.0 / SUM(total_parts), 2
    ) AS quality_percentage
FROM shift_runs;

-- =====================================================
-- 15. OVERALL EQUIPMENT EFFECTIVENESS (OEE)
-- Business Question:
-- What is the overall equipment effectiveness of
-- the manufacturing facility?
-- Purpose:
-- Combine availability, performance and quality
-- into one overall efficiency KPI.
-- =====================================================

SELECT
    ROUND(
        (
            SUM(run_minutes) / SUM(planned_minutes)
        ) *
        (
            SUM(total_parts) / SUM(ideal_parts)
        ) *
        (
            SUM(good_parts) / SUM(total_parts)
        ) * 100,
        2
    ) AS overall_oee_percentage
FROM shift_runs;

-- =====================================================
-- 16. MACHINE-WISE OEE ANALYSIS
-- Business Question:
-- Which machines have the highest and lowest OEE?
-- Purpose:
-- Compare overall equipment effectiveness by machine.
-- =====================================================

SELECT
    m.machine_code,

    ROUND(
        SUM(sr.run_minutes) * 100.0 /
        SUM(sr.planned_minutes), 2
    ) AS availability_percentage,

    ROUND(
        SUM(sr.total_parts) * 100.0 /
        SUM(sr.ideal_parts), 2
    ) AS performance_percentage,

    ROUND(
        SUM(sr.good_parts) * 100.0 /
        SUM(sr.total_parts), 2
    ) AS quality_percentage,

    ROUND(
        (
            SUM(sr.run_minutes) / SUM(sr.planned_minutes)
        ) *
        (
            SUM(sr.total_parts) / SUM(sr.ideal_parts)
        ) *
        (
            SUM(sr.good_parts) / SUM(sr.total_parts)
        ) * 100,
        2
    ) AS oee_percentage

FROM shift_runs sr
JOIN machines m
    ON sr.machine_id = m.id

GROUP BY m.machine_code
ORDER BY oee_percentage DESC;

-- =====================================================
-- 17. SHIFT-WISE OEE ANALYSIS
-- Business Question:
-- Which production shift has the highest and lowest OEE?
-- Purpose:
-- Compare availability, performance and quality
-- across all production shifts.
-- =====================================================

SELECT
    s.shift_name,

    ROUND(
        SUM(sr.run_minutes) * 100.0 /
        SUM(sr.planned_minutes), 2
    ) AS availability_percentage,

    ROUND(
        SUM(sr.total_parts) * 100.0 /
        SUM(sr.ideal_parts), 2
    ) AS performance_percentage,

    ROUND(
        SUM(sr.good_parts) * 100.0 /
        SUM(sr.total_parts), 2
    ) AS quality_percentage,

    ROUND(
        (
            SUM(sr.run_minutes) / SUM(sr.planned_minutes)
        ) *
        (
            SUM(sr.total_parts) / SUM(sr.ideal_parts)
        ) *
        (
            SUM(sr.good_parts) / SUM(sr.total_parts)
        ) * 100,
        2
    ) AS oee_percentage

FROM shift_runs sr
JOIN shifts s
    ON sr.shift_id = s.id

GROUP BY s.shift_name
ORDER BY oee_percentage DESC;

-- =====================================================
-- 18. MACHINE-WISE DOWNTIME CAUSE ANALYSIS
-- Business Question:
-- Which machines experience the highest breakdown,
-- changeover, material waiting and minor stop losses?
-- Purpose:
-- Identify the main downtime causes for each machine.
-- =====================================================

SELECT
    m.machine_code,
    SUM(sr.breakdown_minutes) AS breakdown_loss,
    SUM(sr.changeover_minutes) AS changeover_loss,
    SUM(sr.material_wait_minutes) AS material_wait_loss,
    SUM(sr.minor_stop_minutes) AS minor_stop_loss,
    SUM(sr.downtime_minutes) AS total_downtime
FROM shift_runs sr
JOIN machines m
    ON sr.machine_id = m.id
GROUP BY
    m.machine_code
ORDER BY total_downtime DESC;

-- =====================================================
-- 19. INVESTIGATION OF HIGH-SCRAP PRODUCTION DAYS
-- Business Question:
-- Which machines and shifts contributed most to
-- scrap and downtime on the worst-quality days?
-- Purpose:
-- Identify specific areas requiring investigation.
-- =====================================================

SELECT
    DATE(pd.day_starts_at) AS production_date,
    m.machine_code,
    s.shift_name,
    SUM(sr.total_parts) AS total_production,
    SUM(sr.scrap_parts) AS total_scrap,

    ROUND(
        SUM(sr.scrap_parts) * 100.0 /
        SUM(sr.total_parts), 2
    ) AS scrap_rate_percentage,

    SUM(sr.downtime_minutes) AS total_downtime

FROM shift_runs sr
JOIN machines m
    ON sr.machine_id = m.id
JOIN shifts s
    ON sr.shift_id = s.id
JOIN production_days pd
    ON s.day_id = pd.id

WHERE DATE(pd.day_starts_at) IN (
    '2025-03-05',
    '2025-03-25',
    '2025-03-26'
)

GROUP BY
    DATE(pd.day_starts_at),
    m.machine_code,
    s.shift_name

ORDER BY
    production_date,
    scrap_rate_percentage DESC;
    
    -- =====================================================
-- QUERY 20: MACHINE-SHIFT PERFORMANCE ANALYSIS
-- Business Question:
-- Which machine and shift combinations have the
-- lowest production performance?
-- Purpose:
-- Compare OEE, availability, performance, quality,
-- scrap rate and downtime for each combination.
-- =====================================================

SELECT
    m.machine_code,
    m.line_name,
    s.shift_name,

    SUM(sr.total_parts) AS total_production,
    SUM(sr.good_parts) AS good_parts,
    SUM(sr.scrap_parts) AS scrap_parts,

    ROUND(
        SUM(sr.scrap_parts) / SUM(sr.total_parts) * 100, 2
    ) AS scrap_rate,

    SUM(sr.downtime_minutes) AS total_downtime,

    ROUND(
        SUM(sr.run_minutes) / SUM(sr.planned_minutes) * 100, 2
    ) AS availability,

    ROUND(
        SUM(sr.total_parts) / SUM(sr.ideal_parts) * 100, 2
    ) AS performance,

    ROUND(
        SUM(sr.good_parts) / SUM(sr.total_parts) * 100, 2
    ) AS quality,

    ROUND(
        (
            SUM(sr.run_minutes) / SUM(sr.planned_minutes)
        ) *
        (
            SUM(sr.total_parts) / SUM(sr.ideal_parts)
        ) *
        (
            SUM(sr.good_parts) / SUM(sr.total_parts)
        ) * 100, 2
    ) AS oee

FROM shift_runs sr

JOIN machines m
    ON sr.machine_id = m.id

JOIN shifts s
    ON sr.shift_id = s.id

GROUP BY
    m.machine_code,
    m.line_name,
    s.shift_name

ORDER BY oee ASC;


-- =====================================================
-- QUERY 21: DOWNTIME CAUSE ANALYSIS BY MACHINE & SHIFT
-- Business Question:
-- What are the major downtime causes in the
-- underperforming machine-shift combinations?
-- Purpose:
-- Identify whether breakdowns, changeovers,
-- material waiting or minor stops are contributing
-- most to production downtime.
-- =====================================================

SELECT
    m.machine_code,
    s.shift_name,

    SUM(sr.breakdown_minutes) AS breakdown_minutes,
    SUM(sr.changeover_minutes) AS changeover_minutes,
    SUM(sr.material_wait_minutes) AS material_wait_minutes,
    SUM(sr.minor_stop_minutes) AS minor_stop_minutes,

    SUM(sr.downtime_minutes) AS total_downtime

FROM shift_runs sr

JOIN machines m
    ON sr.machine_id = m.id

JOIN shifts s
    ON sr.shift_id = s.id

WHERE
    (m.machine_code = 'PR-66' AND s.shift_name = 'Night')
    OR (m.machine_code = 'PR-13' AND s.shift_name IN ('Morning', 'Night'))
    OR (m.machine_code = 'PR-55' AND s.shift_name = 'Morning')

GROUP BY
    m.machine_code,
    s.shift_name

ORDER BY total_downtime DESC;

-- =====================================================
-- QUERY 22: MACHINE-SHIFT QUALITY ANALYSIS
-- Business Question:
-- Which machine and shift combinations have the
-- highest scrap rates?
-- Purpose:
-- Identify combinations that need quality improvement.
-- =====================================================

SELECT
    m.machine_code,
    m.line_name,
    s.shift_name,

    SUM(sr.total_parts) AS total_production,
    SUM(sr.good_parts) AS good_parts,
    SUM(sr.scrap_parts) AS scrap_parts,

    ROUND(
        SUM(sr.scrap_parts) / SUM(sr.total_parts) * 100, 2
    ) AS scrap_rate

FROM shift_runs sr

JOIN machines m
    ON sr.machine_id = m.id

JOIN shifts s
    ON sr.shift_id = s.id

GROUP BY
    m.machine_code,
    m.line_name,
    s.shift_name

ORDER BY scrap_rate DESC;
















    
    
    
    
    
    
    
    
    
    
    




















