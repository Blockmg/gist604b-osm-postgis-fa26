-- Query 2: Forest Cover by County
-- Purpose: Calculate the area and percent of each Vermont county covered by
-- mapped forest (landuse_a fclass = 'forest').
-- AI assistance: Claude helped draft this query; I ran it in PostGIS and checked the results.

-- Notes:
-- - Counties come from adminareas_a (fclass = 'admin_level6').
-- - Forest polygons are clipped to each county with ST_Intersection.
-- - ST_Union merges overlapping forest polygons so area is not double counted.
-- - ST_MakeValid guards against invalid OSM geometries.
-- - ::geography gives accurate areas in square meters (converted to sq km).

WITH counties AS (
    SELECT
        aa.name AS county_name,
        aa.geom,
        ST_Area(aa.geom::geography) / 1000000 AS county_area_sq_km
    FROM
        adminareas_a AS aa
    WHERE
        aa.fclass = 'admin_level6'
),
forest AS (
    SELECT
        c.county_name,
        ST_Area(
            ST_Union(ST_Intersection(ST_MakeValid(l.geom), c.geom))::geography
        ) / 1000000 AS forest_area_sq_km
    FROM
        counties AS c
    JOIN
        landuse_a AS l ON ST_Intersects(c.geom, l.geom)
    WHERE
        l.fclass = 'forest'
    GROUP BY
        c.county_name
)
SELECT
    c.county_name,
    c.county_area_sq_km,
    COALESCE(f.forest_area_sq_km, 0) AS forest_area_sq_km,
    CASE
        WHEN c.county_area_sq_km > 0 THEN
            COALESCE(f.forest_area_sq_km, 0) / c.county_area_sq_km * 100
        ELSE 0
    END AS percent_forest,
    c.geom
FROM
    counties AS c
LEFT JOIN
    forest AS f ON f.county_name = c.county_name
ORDER BY
    percent_forest DESC;
