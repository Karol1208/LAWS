from fastapi import APIRouter
from datetime import datetime
from backend.services.dados import bloqueios

router = APIRouter()

eventos = [
    {"tipo": "Congestionamento", "mensagem": "Área Y com tráfego elevado", "severidade": "media"},
    {"tipo": "Desvio", "mensagem": "Rota Z recomendada", "severidade": "baixa"},
]

@router.post("/bloqueio")
def criar_bloqueio(lat: float, lng: float):
    novo = {"lat": lat, "lng": lng, "ts": datetime.utcnow().isoformat()}
    bloqueios.append(novo)

    eventos.insert(0, {
        "tipo": "Bloqueio",
        "mensagem": f"Bloqueio criado em ({lat:.5f}, {lng:.5f})",
        "severidade": "alta"
    })
    return {"msg": "bloqueio criado", "bloqueio": novo}

@router.get("/bloqueios")
def listar_bloqueios():
    return bloqueios

@router.get("/eventos")
def listar_eventos():
    return eventos[:20]
