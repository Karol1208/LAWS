from fastapi import APIRouter
from backend.services.dados import veiculos

router = APIRouter()

@router.get("/veiculos")
def listar_veiculos():
    return veiculos
