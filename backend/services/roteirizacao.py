def calcular_rota(orig_lat, orig_lng, dest_lat, dest_lng, bloqueios):
    # Simples (pode evoluir pra IA depois)

    rota = [
        {"lat": orig_lat, "lng": orig_lng},
        {"lat": (orig_lat + dest_lat) / 2, "lng": (orig_lng + dest_lng) / 2},
        {"lat": dest_lat, "lng": dest_lng}
    ]

    return rota