# SmartRide software plan (user supplied 2026-12-20)
Stack: ESP32 C/C++ PlatformIO, MQTT over TLS 4G, Python FastAPI, PostgreSQL+PostGIS, Flutter, OpenStreetMap+OSRM/GraphHopper.
Architecture: hardware GPS/IMU/buzzer/tamper/battery -> firmware local alerts -> MQTT -> FastAPI -> Postgres -> Flutter rider/family. Phone not required for basic safety.
Firmware modules: main,gps,imu,speed_monitor,crash_detector,theft_detector,tamper_detector,buzzer,lte_manager,mqtt_client,power_manager,config_manager.
Backend: api/services/models/database/device/security, tests, migrations.
Features 1-8 mapped hardware/firmware/backend/db/frontend. Crash/road-condition require validation/calibration, no fake claims. Helmet reminder self-confirm only.
APIs auth/vehicles/trips/alerts/security/emergency/routes/road-conditions/settings. Device auth separate, no MQTT creds in app.
Repo: firmware/backend/mobile_app/infrastructure/docs/simulations.
Build order: sensors, local safety, 4G MQTT, backend/db, Flutter, routes, algorithms, integration.
Team 4: hardware, firmware, backend/db, mobile/routes. Integration contract mqtt_protocol.md first.
First milestone simulation then GPS->ESP32->4G->Backend->App.
Privacy: ordinary overspeed not to police, aggregated hazards only, permission/retention.
