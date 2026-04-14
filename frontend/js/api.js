const API_URL = "http://127.0.0.1:8001";

const mockData = {
  veiculos: [
    { id: "05", lat: -10.1843, lng: -48.3334, status: "Em Trânsito", tipo: "Caminhão" },
    { id: "07", lat: -10.1836, lng: -48.3325, status: "Em Rota", tipo: "Caminhão" },
    { id: "12", lat: -10.1828, lng: -48.3342, status: "Disponível", tipo: "Van" }
  ],
  rota: [
    { lat: -10.1844, lng: -48.3346 },
    { lat: -10.1838, lng: -48.3340 },
    { lat: -10.1834, lng: -48.3330 },
    { lat: -10.1829, lng: -48.3322 }
  ],
  eventos: [
    { tipo: "Bloqueio", mensagem: "Via X Interditada há 2 min", severidade: "alta" },
    { tipo: "Congestionamento", mensagem: "Congestionamento na Área Y há 5 min", severidade: "media" },
    { tipo: "Desvio", mensagem: "Desvio recomendado: Rota Z há 8 min", severidade: "baixa" }
  ],
  bloqueios: []
};

async function requestJson(url, options = {}) {
  try {
    const response = await fetch(url, options);
    const data = await response.json().catch(() => ({}));
    if (!response.ok) {
      const detail = data?.detail || "Erro de requisição";
      throw new Error(detail);
    }
    return data;
  } catch (_) {
    return null;
  }
}

async function requestJsonStrict(url, options = {}) {
  const response = await fetch(url, options);
  const data = await response.json().catch(() => ({}));
  if (!response.ok) {
    throw new Error(data?.detail || "Erro de requisição");
  }
  return data;
}

async function loginAPI(email, senha) {
  return await requestJsonStrict(`${API_URL}/auth/login`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ email, senha })
  });
}

async function registerAPI(nome, email, senha) {
  return await requestJsonStrict(`${API_URL}/auth/register`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ nome, email, senha })
  });
}

async function getVeiculos() {
  const data = await requestJson(`${API_URL}/veiculos`);
  if (Array.isArray(data)) return data;
  return mockData.veiculos;
}

async function getRota() {
  const data = await requestJson(`${API_URL}/rotas/ativa`);
  if (Array.isArray(data)) return data;
  return mockData.rota;
}

async function getEventos() {
  const data = await requestJson(`${API_URL}/eventos`);
  if (Array.isArray(data)) return data;
  return mockData.eventos;
}

async function criarBloqueioAPI(lat, lng) {
  const payload = { lat, lng };

  const data = await requestJson(`${API_URL}/bloqueio?lat=${lat}&lng=${lng}`, { method: "POST" })
    || await requestJson(`${API_URL}/bloqueio`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payload)
    });

  mockData.bloqueios.push({
    lat,
    lng,
    ts: new Date().toISOString()
  });

  return data || { ok: true, source: "mock" };
}

async function getBloqueios() {
  const data = await requestJson(`${API_URL}/bloqueios`);
  if (Array.isArray(data)) return data;
  return mockData.bloqueios;
}
