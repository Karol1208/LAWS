from fastapi import APIRouter, HTTPException
from pydantic import BaseModel

from backend.services.auth import register_user, login_user

router = APIRouter(prefix="/auth", tags=["auth"])

class RegisterBody(BaseModel):
    nome: str
    email: str
    senha: str

class LoginBody(BaseModel):
    email: str
    senha: str

@router.post("/register")
def register(body: RegisterBody):
    try:
        user = register_user(body.nome, body.email, body.senha)
        return {"ok": True, "message": "Usuário cadastrado com sucesso", "user": user}
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

@router.post("/login")
def login(body: LoginBody):
    try:
        user = login_user(body.email, body.senha)
        return {"ok": True, "message": "Login realizado com sucesso", "user": user}
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except PermissionError as e:
        raise HTTPException(status_code=401, detail=str(e))
