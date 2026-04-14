from pydantic import BaseModel

class Evento(BaseModel):
    lat: float
    lng: float
    tipo: str