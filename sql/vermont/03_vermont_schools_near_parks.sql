-- Query 3: Schools Within Walking Distance of a Park, by County
-- Purpose: For each Vermont county, count schools and the share of schools that
-- are within 400 meters (about a quarter mile, a short walk) of a park.
-- AI assistance: Claude helped draft this query; I ran it in PostGIS and checked the results.

-- Notes:
-- - Schools: pois (fclass = 'school'); parks: landuse_a (fclass = 'park').
-- - Counties: adminareas_a (fclass = 'admin_level6').
-- - Proximity uses ST_DWithin on ::geography so 400 means 400 meters.
-- - A cheap geometry ST_DWithin (0.01 degrees, larger than 400 m at Vermont's
--   latitude) runs first so the spatial index can narrow candidates.
-- - EXISTS checks "is there at least one park nearby", so a school is counted once.
-- - Limitation: schools mapped as building/area polygons (pois_a) are not included.

WITH counties AS (
    SELECT
        aa.name AS county_name,
        aa.geom
    FROM
        adminareas_a AS aa
    WHERE
        aa.fclass = 'admin_level6'
),
schools AS (
    SELECT
        p.osm_id,
        p.geom,
        c.county_name
    FROM
        pois AS p
    JOIN
        counties AS c ON ST_Intersects(c.geom, p.geom)
    WHERE
        p.fclass = 'school'
),
school_access AS (
    SELECT
        s.county_name,
        s.osm_id,
        EXISTS (
            SELECT 1
            FROM landuse_a AS l
            WHERE l.fclass = 'park'
              AND ST_DWithin(s.geom, l.geom, 0.01)
              AND ST_DWithin(s.geom::geography, l.geom::geography, 400)
        ) AS near_park
    FROM
        schools AS s
)
SELECT
    c.county_name,
    COUNT(sa.osm_id) AS school_count,
    COUNT(sa.osm_id) FILTER (WHERE sa.near_park) AS schools_near_park,
    CASE
        WHEN COUNT(sa.osm_id) > 0 THEN
            100.0 * COUNT(sa.osm_id) FILTER (WHERE sa.near_park) / COUNT(sa.osm_id)
        ELSE 0
    END AS percent_near_park,
    c.geom
FROM
    counties AS c
LEFT JOIN
    school_access AS sa ON sa.county_name = c.county_name
GROUP BY
    c.county_name, c.geom
ORDER BY
    percent_near_park DESC;
