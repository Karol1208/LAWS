from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from backend.api import routes_veiculos, routes_rotas, routes_eventos, routes_auth

app = FastAPI(title="LAWS API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(routes_auth.router)
app.include_router(routes_veiculos.router)
app.include_router(routes_rotas.router)
app.include_router(routes_eventos.router)
