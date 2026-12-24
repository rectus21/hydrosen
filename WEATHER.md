# Optional weather

Live weather is disabled until the user selects a city and confirms in Profile. No device location permission is requested. Only the selected GeoNames ID is stored locally. The setting is excluded from manual data exports and imports. The forecast endpoint receives the selected city centre rounded to two decimals, the weather code and temperature variable names and ordinary connection metadata. No hydration, identity, reminder, or device location fields are included.

[Weather data © Open-Meteo](https://open-meteo.com/) under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). WMO codes are grouped into six decorative scenes. The free endpoint is for non-commercial use within [provider limits](https://open-meteo.com/en/terms). Before commercial distribution, review the plan and use a backend for any paid service credentials.

[Cities © GeoNames](https://download.geonames.org/export/dump/cities15000.zip) under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The TSV contains GeoNames ID, display name, country code, latitude and longitude. Filtered to Turkish provincial seats, capitals and selected populated places with at least 100,000 inhabitants. Coordinates were rounded and several Turkish display names localized. City search runs on device.
