# MapBackEnd PHP API

Native PHP REST API for map services using OpenStreetMap providers:
- Nominatim (search + reverse geocoding)
- Overpass (nearby POI lookup)

Service area:
- Fayoum, Egypt only
- Any search or coordinates outside Fayoum return: "التطبيق غير متوفر في هذا المكان"

## Requirements

- PHP 8.0+
- cURL extension enabled

## Run Locally

From this project folder:

```bash
php -S localhost:8000
```

Base URL:

```text
http://localhost:8000
```

## Endpoints

### 1) Search location

`GET /api/search?q=location_name`

Returns results from Fayoum only.

Example:

```text
http://localhost:8000/api/search?q=Times%20Square
```

### 2) Reverse geocoding

`GET /api/reverse?lat=...&lon=...`

Coordinates must be inside Fayoum.

Example:

```text
http://localhost:8000/api/reverse?lat=40.7580&lon=-73.9855
```

### 3) Nearby places / POIs

`GET /api/nearby?lat=...&lon=...&type=restaurant`

Coordinates must be inside Fayoum, and returned places are filtered to Fayoum only.

Optional:
- `radius` in meters (100-10000, default 1500)
- `type` can be plain value (defaults to `amenity`) or `key:value`:
  - `restaurant` -> `amenity=restaurant`
  - `shop:supermarket` -> `shop=supermarket`

Example:

```text
http://localhost:8000/api/nearby?lat=40.7580&lon=-73.9855&type=restaurant&radius=1200
```

## Response Format

All responses are JSON only:

```json
{
  "success": true,
  "data": {}
}
```

Errors:

```json
{
  "success": false,
  "error": {
    "message": "Validation error",
    "details": {}
  }
}
```
