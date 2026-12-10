# OSM & PostGIS Spatial Analysis: Arizona and Vermont

**Student:** Maiya Block Ngaybe
**Course:** GIST 604B – Open Source GIS
**Module:** Module 5 – OSM & PostGIS Spatial Analysis
**University of Arizona**

## Project Description
This project builds a reusable Python workflow that creates a PostGIS database, downloads OpenStreetMap shapefiles from Geofabrik, and loads them with `shp2pgsql`. I used it to run prepared spatial SQL analyses for Arizona, then adapted the workflow to Vermont to study green space access: park locations, forest cover by county, and the share of schools within 400 meters of a park.

## Tools and Technologies
- OpenStreetMap data (Geofabrik shapefile extracts)
- PostgreSQL / PostGIS (geography type, CTEs, ST_Intersection, ST_DWithin)
- Python: psycopg2, SQLAlchemy, GeoPandas, matplotlib
- Docker, Jupyter notebooks

## What I Did
- Implemented `setup_osm_postgis()` to create a database, enable PostGIS, download and unzip OSM data, and load selected layers
- Ran and inspected five Arizona queries on restaurants, parks, cycleways and railway density
- Wrote three Vermont queries: park extraction, county forest cover, and school proximity to parks
- Used `::geography` casts for accurate areas and distances
- Visualized each result with maps and charts and interpreted the findings

## How to View / Run
- View the notebooks with their outputs directly on GitHub: `notebooks/osm_postgis_queries.ipynb` (Arizona) and `notebooks/osm_postgis_vermont.ipynb` (Vermont).
- To run: open in Codespaces, start the database with `docker compose up -d`, then run the notebooks with `RUN_SETUP = True` once to load the data.

## Repository Structure
- `src/setup_osm_postgis.py` – reusable database setup and data loading function
- `notebooks/setup_osm_postgis.ipynb` – step-by-step development of the setup function
- `notebooks/osm_postgis_queries.ipynb` – Arizona analysis
- `notebooks/osm_postgis_vermont.ipynb` – Vermont green space analysis
- `sql/arizona/` – five prepared Arizona queries
- `sql/vermont/` – my three Vermont queries
- `docker-compose.yml` – PostGIS container definition
