-- Query 1: Vermont Park Locations
-- Purpose: Extract all mapped park polygons in Vermont, with each park's area,
-- to see where parks are and how large they are.
-- AI assistance: Claude helped draft this query; I ran it in PostGIS and checked the results.

-- Layer: landuse_a (fclass = 'park')
-- Area uses ::geography so results are in real square meters, converted to sq km.

SELECT
    l.osm_id,
    l.name AS park_name,
    ST_Area(l.geom::geography) / 1000000 AS area_sq_km,
    l.geom
FROM
    landuse_a AS l
WHERE
    l.fclass = 'park'
ORDER BY
    area_sq_km DESC;
