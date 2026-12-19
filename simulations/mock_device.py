import json, math
for i in range(5):
    print(json.dumps({"device_id":"SMR001","event_type":"telemetry","latitude":17.6868+i*0.001,"longitude":83.2185+i*0.001,"speed_kmph":35+i*5,"battery_pct":90-i}))
