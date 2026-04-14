from pydantic import BaseModel

class PontoRota(BaseModel):
    lat: float
    lng: float