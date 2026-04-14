let map;
let vehicleMarkers = [];
let blockMarkers = [];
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
  vehicleMarkers.forEach(marker => map.removeLayer(marker));
  blockMarkers.forEach(marker => map.removeLayer(marker));
  vehicleMarkers = [];
  blockMarkers = [];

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

  clearLayers();

  veiculos.forEach(v => {
    const icon = createVehicleIcon(markerColorByStatus(v.status));
    const marker = L.marker([v.lat, v.lng], { icon })
      .addTo(map)
      .bindPopup(`<strong>Veículo ${v.id}</strong><br>Status: ${v.status || "N/D"}`);
    vehicleMarkers.push(marker);
  });

  if (Array.isArray(rota) && rota.length > 1) {
    rotaPolyline = L.polyline(
      rota.map(p => [p.lat, p.lng]),
      { color: "#ffd23f", weight: 5, opacity: 0.9 }
    ).addTo(map);
  }

  bloqueios.forEach(b => {
    const marker = L.marker([b.lat, b.lng], { icon: createBlockIcon() })
      .addTo(map)
      .bindPopup(`<strong>Bloqueio</strong><br>${new Date(b.ts || Date.now()).toLocaleTimeString()}`);
    blockMarkers.push(marker);
  });

  if (veiculos.length > 0) {
    const group = L.featureGroup(vehicleMarkers);
    map.fitBounds(group.getBounds().pad(0.35));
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
