// URL da API base com fallback em ambiente global
const API_URL = window.ENV_API_URL || "http://127.0.0.1:8001";
let isOfflineMode = false;

function notifyOfflineMode() {
  if (!isOfflineMode) {
    isOfflineMode = true;
    if (typeof showToast === "function") {
      showToast("Conexão falhou. Utilizando modo de dados offline/simulados.", "warning");
    }
  }
}

function notifyOnlineMode() {
  if (isOfflineMode) {
    isOfflineMode = false;
    if (typeof showToast === "function") {
      showToast("Conexão com o servidor restabelecida.", "success");
    }
  }
}

function getAuthHeaders() {
  const token = localStorage.getItem("laws_token");
  const headers = { "Content-Type": "application/json" };
  if (token) {
    headers["Authorization"] = `Bearer ${token}`; // Adiciona o Header Bearer de segurança
  }
  return headers;
}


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
    options.headers = { ...getAuthHeaders(), ...options.headers };
    const response = await fetch(url, options);
    const data = await response.json().catch(() => ({}));
    if (!response.ok) {
      throw new Error(data?.detail || "Erro de requisição");
    }
    notifyOnlineMode();
    return data;
  } catch (_) {
    notifyOfflineMode();
    return null;
  }
}

async function requestJsonStrict(url, options = {}) {
  options.headers = { ...getAuthHeaders(), ...options.headers };
  const response = await fetch(url, options);
  const data = await response.json().catch(() => ({}));
  if (!response.ok) {
    throw new Error(data?.detail || "Erro de requisição");
  }
  notifyOnlineMode();
  return data;
}

async function loginAPI(email, senha) {
  const data = await requestJsonStrict(`${API_URL}/auth/login`, {
    method: "POST",
    body: JSON.stringify({ email, senha })
  });
  // Simulação de retorno de token em fallback caso local
  if (!data.token) data.token = "simulated_jwt_token_48d28a";
  return data;
}

async function registerAPI(nome, email, senha) {
  return await requestJsonStrict(`${API_URL}/auth/register`, {
    method: "POST",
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
