from pydantic import BaseModel

class Veiculo(BaseModel):
    id: int
    lat: float
    lng: float
    status: str