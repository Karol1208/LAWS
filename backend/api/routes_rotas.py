from fastapi import APIRouter
from backend.services.roteirizacao import calcular_rota
from backend.services.dados import bloqueios

router = APIRouter()

@router.get("/rota")
def rota(orig_lat: float, orig_lng: float, dest_lat: float, dest_lng: float):
    return calcular_rota(orig_lat, orig_lng, dest_lat, dest_lng, bloqueios)

@router.get("/rotas/ativa")
def rota_ativa():
    return [
        {"lat": -10.1844, "lng": -48.3346},
        {"lat": -10.1838, "lng": -48.3340},
        {"lat": -10.1834, "lng": -48.3330},
        {"lat": -10.1829, "lng": -48.3322}
    ]
