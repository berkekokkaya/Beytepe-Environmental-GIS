# Beytepe Campus Environmental GIS

Course project: GMT 352 – Geographical Information Systems  
Student: Osman Berke Kökkaya  
Student ID: 2230674041

## Overview
A prototype campus environmental reporting and monitoring database for Hacettepe University Beytepe Campus. The project combines QGIS, OpenStreetMap reference layers, PostgreSQL and PostGIS.

## Main database entities
- users
- categories
- locations
- reports
- media
- verifications

## Data note
The project includes 200 records in each of the six application tables (1,200 total) for testing. These are synthetic records and are not real campus observations. GIS reference layers are separate real-life spatial data.

## Spatial reference
The locations table stores a PostGIS Point geometry using SRID 4326. The campus reference point is a study-area reference, not the exact position of every report.

## Contents
- `sql/`: SQL used to expand and test the database.
- `report/`: final project report.
- `evidence/`: database row-count verification screenshot.

## Attribution and licensing
Map data derived from OpenStreetMap must retain attribution to OpenStreetMap contributors and comply with the Open Database License (ODbL): https://www.openstreetmap.org/copyright

## Setup
1. Create a PostgreSQL database.
2. Enable PostGIS.
3. Create the six application tables using the project schema.
4. Run the SQL script in `sql/` only after reviewing it and backing up any existing data.
5. Connect QGIS to the PostgreSQL/PostGIS database to inspect spatial layers.
