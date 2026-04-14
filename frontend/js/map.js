let map;
let vehicleMarkers = {}; // Em vez de Array, usaremos objetos de chave/valor para controlar a existência
let blockMarkers = {};
let rotaPolyline;

function markerColorByStatus(status = "") {
  const s = status.toLowerCase();
  if (s.includes("manut")) return "#ff5b5b";
  if (s.includes("dispon")) return "#35d17f";
  return "#ffb347";
}

function createVehicleIcon(color = "#ffb347") {
  return L.divIcon({
    className: "custom-vehicle-icon",
    html: `<div style="
      width:14px;height:14px;border-radius:50%;
      background:${color};
      border:2px solid #fff;
      box-shadow:0 0 8px rgba(0,0,0,.5);
    "></div>`,
    iconSize: [14, 14],
    iconAnchor: [7, 7]
  });
}

function createBlockIcon() {
  return L.divIcon({
    className: "custom-block-icon",
    html: `<div style="
      width:16px;height:16px;border-radius:4px;
      background:#ff4a57;color:#fff;font-weight:800;
      display:grid;place-items:center;
      border:1px solid #fff;
      box-shadow:0 0 10px rgba(255,74,87,.45);
      font-size:11px;
    ">!</div>`,
    iconSize: [16, 16],
    iconAnchor: [8, 8]
  });
}

async function setupMap() {
  if (map) return;

  map = L.map("map", {
    zoomControl: true
  }).setView([-10.184, -48.333], 15);

  L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
    maxZoom: 19
  }).addTo(map);

  await refreshMapData();
}

function clearLayers() {
  Object.values(vehicleMarkers).forEach(m => map.removeLayer(m));
  Object.values(blockMarkers).forEach(m => map.removeLayer(m));
  vehicleMarkers = {};
  blockMarkers = {};

  if (rotaPolyline) {
    map.removeLayer(rotaPolyline);
    rotaPolyline = null;
  }
}

async function refreshMapData() {
  if (!map) return;

  const [veiculos, rota, bloqueios] = await Promise.all([
    getVeiculos(),
    getRota(),
    getBloqueios()
  ]);

  // =============== ATUALIZAÇÃO REATIVA DE VEÍCULOS ===============
  const currentVeiculoIds = new Set(veiculos.map(v => v.id));
  
  // Remove do mapa quem sumiu da API
  Object.keys(vehicleMarkers).forEach(id => {
    if (!currentVeiculoIds.has(id)) {
      map.removeLayer(vehicleMarkers[id]);
      delete vehicleMarkers[id];
    }
  });

  // Atualiza existentes ou cria novos marcadores
  veiculos.forEach(v => {
    const icon = createVehicleIcon(markerColorByStatus(v.status));
    if (vehicleMarkers[v.id]) {
      // Diferencial: Move o marcador sem deletar o DOM
      vehicleMarkers[v.id].setLatLng([v.lat, v.lng]);
      vehicleMarkers[v.id].setIcon(icon);
      vehicleMarkers[v.id].setPopupContent(`<strong>Veículo ${v.id}</strong><br>Status: ${v.status || "N/D"}`);
    } else {
      const marker = L.marker([v.lat, v.lng], { icon })
        .addTo(map)
        .bindPopup(`<strong>Veículo ${v.id}</strong><br>Status: ${v.status || "N/D"}`);
      vehicleMarkers[v.id] = marker;
    }
  });

  // =============== ATUALIZAÇÃO DA ROTA ===============
  if (rotaPolyline) {
    map.removeLayer(rotaPolyline);
  }
  if (Array.isArray(rota) && rota.length > 1) {
    rotaPolyline = L.polyline(
      rota.map(p => [p.lat, p.lng]),
      { color: "#ffd23f", weight: 5, opacity: 0.9 }
    ).addTo(map);
  }

  // =============== ATUALIZAÇÃO DE BLOQUEIOS ===============
  const currentBlockKeys = new Set(bloqueios.map(b => `${b.lat},${b.lng}`));
  
  Object.keys(blockMarkers).forEach(key => {
    if (!currentBlockKeys.has(key)) {
      map.removeLayer(blockMarkers[key]);
      delete blockMarkers[key];
    }
  });

  bloqueios.forEach(b => {
    const key = `${b.lat},${b.lng}`;
    if (!blockMarkers[key]) {
      const marker = L.marker([b.lat, b.lng], { icon: createBlockIcon() })
        .addTo(map)
        .bindPopup(`<strong>Bloqueio</strong><br>${new Date(b.ts || Date.now()).toLocaleTimeString()}`);
      blockMarkers[key] = marker;
    }
  });

  // Auto-Ajuste de tela suave se o mapa acabou de "nascer"
  if (Object.keys(vehicleMarkers).length > 0 && !window._mapBoundsConfigured) {
    const group = L.featureGroup(Object.values(vehicleMarkers));
    map.fitBounds(group.getBounds().pad(0.35), { animate: true });
    window._mapBoundsConfigured = true;
  }

  if (typeof updateDashboardFromData === "function") {
    updateDashboardFromData({ veiculos, rota, bloqueios });
  }
}

async function createRandomBlockAndRefresh() {
  const lat = -10.184 + Math.random() * 0.004 - 0.002;
  const lng = -48.333 + Math.random() * 0.004 - 0.002;
  await criarBloqueioAPI(lat, lng);
  await refreshMapData();
}
