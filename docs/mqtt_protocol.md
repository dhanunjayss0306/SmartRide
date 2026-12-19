# MQTT protocol v1
Topics: smartride/{device_id}/telemetry|events|status|commands
Units: speed km/h, coordinates decimal degrees, timestamp UTC ISO8601.
Telemetry: device_id,event_type,latitude,longitude,speed_kmph,timestamp,battery_pct,signal_dbm
Events: overspeed,possible_crash,theft_movement,tamper,power_disconnected,road_observation,helmet_reminder
Auth: per-device credentials, TLS, never in mobile app. Retry with backoff, queue offline, dedupe by event_id.
Privacy: ordinary overspeed not sent to police; road hazards aggregated/de-identified only.
