from fastapi.testclient import TestClient
import sys; sys.path.insert(0,'backend')
from app.main import app
c=TestClient(app)
def test_flow():
    assert c.get('/health').json()['ok']
    assert c.post('/device/telemetry',json={'device_id':'SMR001','latitude':17.68,'longitude':83.21,'speed_kmph':42}).json()['stored']
    assert c.get('/vehicles/SMR001/location').json()['speed_kmph']==42
    assert c.post('/device/events',json={'device_id':'SMR001','event_type':'possible_crash'}).json()['alert']
    assert c.post('/routes/recommend',json={'preferred_speed_kmph':80}).json()['routes'][0]['preferred_speed_kmph']==50
