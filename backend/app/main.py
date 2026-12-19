from fastapi import FastAPI
from pydantic import BaseModel
from datetime import datetime, timezone
app=FastAPI(title="SmartRide API")
DB={"telemetry":[],"events":[],"alerts":[],"contacts":[],"vehicles":[{"id":"SMR001","name":"Demo Vehicle","security_armed":False}]}
class Telemetry(BaseModel):
    device_id:str; latitude:float; longitude:float; speed_kmph:float; battery_pct:float|None=None; timestamp:str|None=None
class Event(BaseModel):
    device_id:str; event_type:str; latitude:float|None=None; longitude:float|None=None; detail:str|None=None
@app.get("/health")
def health(): return {"ok":True,"time":datetime.now(timezone.utc).isoformat()}
@app.post("/device/telemetry")
def telemetry(t:Telemetry):
    DB["telemetry"].append(t.model_dump()); return {"stored":True,"count":len(DB["telemetry"])}
@app.post("/device/events")
def event(e:Event):
    DB["events"].append(e.model_dump())
    if e.event_type in ("possible_crash","theft_movement","tamper","power_disconnected"):
        DB["alerts"].append(e.model_dump())
    return {"stored":True,"alert":e.event_type in ("possible_crash","theft_movement","tamper","power_disconnected")}
@app.get("/vehicles")
def vehicles(): return DB["vehicles"]
@app.get("/vehicles/{vid}/location")
def location(vid:str):
    rows=[x for x in DB["telemetry"] if x["device_id"]==vid]
    return rows[-1] if rows else {"device_id":vid,"status":"no_data"}
@app.get("/alerts")
def alerts(): return DB["alerts"]
@app.post("/vehicles/{vid}/security/arm")
def arm(vid:str): return {"vehicle":vid,"security_armed":True}
@app.post("/vehicles/{vid}/security/disarm")
def disarm(vid:str): return {"vehicle":vid,"security_armed":False}
@app.post("/routes/recommend")
def route(body:dict):
    pref=body.get("preferred_speed_kmph",40)
    return {"routes":[{"name":"Safer route","legal_limit_kmph":50,"preferred_speed_kmph":min(pref,50),"note":"Legal limit overrides preference"},{"name":"Faster route","legal_limit_kmph":60,"preferred_speed_kmph":min(pref,60)}]}
@app.get("/road-conditions")
def roads(): return {"observations":[],"note":"Aggregated only, confidence after calibration"}
