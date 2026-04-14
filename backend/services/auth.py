from typing import Dict, List, Optional

# armazenamento em memória (MVP funcional)
_users: List[Dict] = [
    {
        "id": 1,
        "nome": "Administrador",
        "email": "admin@laws.local",
        "senha": "123456",
    }
]

def _find_user_by_email(email: str) -> Optional[Dict]:
    email_norm = email.strip().lower()
    for u in _users:
        if u["email"].lower() == email_norm:
            return u
    return None

def register_user(nome: str, email: str, senha: str) -> Dict:
    if not nome or not nome.strip():
        raise ValueError("Nome é obrigatório")
    if not email or "@" not in email:
        raise ValueError("Email inválido")
    if not senha or len(senha) < 6:
        raise ValueError("Senha deve ter no mínimo 6 caracteres")
    if _find_user_by_email(email):
        raise ValueError("Email já cadastrado")

    user = {
        "id": len(_users) + 1,
        "nome": nome.strip(),
        "email": email.strip().lower(),
        "senha": senha,
    }
    _users.append(user)
    return {"id": user["id"], "nome": user["nome"], "email": user["email"]}

def login_user(email: str, senha: str) -> Dict:
    if not email or not senha:
        raise ValueError("Email e senha são obrigatórios")

    user = _find_user_by_email(email)
    if not user or user["senha"] != senha:
        raise PermissionError("Credenciais inválidas")

    return {"id": user["id"], "nome": user["nome"], "email": user["email"]}
