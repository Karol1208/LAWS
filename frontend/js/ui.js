const authScreen = document.getElementById("auth-screen");
const dashboardScreen = document.getElementById("dashboard-screen");

const navAuthToggle = document.getElementById("nav-auth-toggle");
const authTitle = document.getElementById("auth-title");
const loginForm = document.getElementById("login-form");
const signupForm = document.getElementById("signup-form");
const authSwitchBtn = document.getElementById("auth-switch-btn");
const authSwitchPrefix = document.getElementById("auth-switch-prefix");
const logoutBtn = document.getElementById("logout-btn");

let authMode = "login"; // login | signup
let dashboardInterval = null;

// Função nativa de aviso visual com Toasts na tela
function showToast(message, type = "info") {
  const container = document.getElementById("toast-container");
  if (!container) return;

  const toast = document.createElement("div");
  toast.className = `toast ${type}`;
  toast.textContent = message;

  container.appendChild(toast);

  // Auto destruir elemento após 4s
  setTimeout(() => {
    toast.classList.add("fade-out");
    toast.addEventListener("animationend", () => toast.remove());
  }, 4000);
}

function setAuthMode(mode) {
  authMode = mode;
  const isLogin = mode === "login";

  authTitle.textContent = isLogin ? "Log in" : "Sign up";
  navAuthToggle.textContent = isLogin ? "LOG IN" : "SIGN UP";
  navAuthToggle.classList.add("active-btn");

  loginForm.classList.toggle("active-form", isLogin);
  signupForm.classList.toggle("active-form", !isLogin);

  authSwitchPrefix.textContent = "or";
  authSwitchBtn.textContent = isLogin ? "Sign up" : "Log in";
}

function validateLogin() {
  const email = document.getElementById("login-username").value.trim();
  const pass = document.getElementById("login-password").value.trim();
  return email.length >= 3 && pass.length >= 3;
}

function validateSignup() {
  const name = document.getElementById("signup-name").value.trim();
  const email = document.getElementById("signup-email").value.trim();
  const pass = document.getElementById("signup-password").value;
  const confirm = document.getElementById("signup-confirm-password").value;

  const validEmail = /\S+@\S+\.\S+/.test(email);
  return name.length >= 3 && validEmail && pass.length >= 6 && pass === confirm;
}

function saveSession(user, token) {
  localStorage.setItem("laws_user", JSON.stringify(user || {}));
  if (token) {
    localStorage.setItem("laws_token", token);
  }
}

function clearSession() {
  localStorage.removeItem("laws_user");
  localStorage.removeItem("laws_token");
}

function hasSession() {
  return !!localStorage.getItem("laws_token") || !!localStorage.getItem("laws_user");
}

function showDashboard() {
  authScreen.classList.remove("active");
  dashboardScreen.classList.add("active");
  setupMap().then(() => refreshAllData());

  if (dashboardInterval) clearInterval(dashboardInterval);
  dashboardInterval = setInterval(refreshAllData, 5000);
}

function showAuth() {
  dashboardScreen.classList.remove("active");
  authScreen.classList.add("active");

  if (dashboardInterval) {
    clearInterval(dashboardInterval);
    dashboardInterval = null;
  }
}

async function refreshAllData() {
  await refreshMapData();

  const eventos = await getEventos();
  updateAlerts(eventos);
  updateMissions(eventos);
}

function updateAlerts(eventos = []) {
  const list = document.getElementById("alert-list");
  list.innerHTML = "";

  if (!eventos.length) {
    const li = document.createElement("li");
    li.textContent = "Sem eventos no momento";
    list.appendChild(li);
    return;
  }

  eventos.slice(0, 5).forEach(e => {
    const li = document.createElement("li");
    li.textContent = `${e.tipo}: ${e.mensagem}`;
    list.appendChild(li);
  });
}

function updateMissions(eventos = []) {
  const missoesList = document.getElementById("missoes-list");
  missoesList.innerHTML = "";
  const base = [
    "Transporte de Carga para Pier 3",
    "Equipe de Manutenção no Setor 9",
    "Inspeção de Segurança"
  ];

  base.forEach((m, idx) => {
    const p = document.createElement("p");
    p.textContent = `${idx + 1}. ${m} ${eventos[idx] ? "(Em execução)" : ""}`;
    missoesList.appendChild(p);
  });
}

function updateVehicleList(veiculos = []) {
  const veiculosList = document.getElementById("veiculos-list");
  veiculosList.innerHTML = "";

  veiculos.slice(0, 6).forEach(v => {
    const p = document.createElement("p");
    p.textContent = `Veículo ${v.id}: ${v.status || "N/D"}`;
    veiculosList.appendChild(p);
  });
}

function setDashboardTab(tab) {
  const allButtons = document.querySelectorAll(".side-tab-btn");
  const allContents = document.querySelectorAll(".side-tab-content");

  allButtons.forEach(btn => {
    btn.classList.toggle("active", btn.getAttribute("data-side-tab") === tab);
  });

  allContents.forEach(content => {
    content.classList.toggle("active", content.id === `side-content-${tab}`);
  });
}

function updateDashboardFromData({ veiculos = [], rota = [], bloqueios = [] }) {
  const veiculosCount = veiculos.length;
  const bloqueiosCount = bloqueios.length;
  const rotasCount = rota.length > 1 ? 1 : 0;
  const emRota = veiculos.filter(v => (v.status || "").toLowerCase().includes("rota") || (v.status || "").toLowerCase().includes("trânsito")).length;
  const disponivel = veiculos.filter(v => (v.status || "").toLowerCase().includes("dispon")).length;
  const manutencao = Math.max(0, veiculosCount - emRota - disponivel);

  document.getElementById("kpi-veiculos").textContent = veiculosCount;
  document.getElementById("kpi-bloqueios").textContent = bloqueiosCount;
  document.getElementById("kpi-missoes").textContent = Math.max(1, emRota);

  document.getElementById("status-veiculos").textContent = veiculosCount;
  document.getElementById("status-rotas").textContent = rotasCount;
  document.getElementById("status-bloqueios").textContent = bloqueiosCount;

  document.getElementById("util-em-rota").textContent = emRota;
  document.getElementById("util-parado").textContent = disponivel;
  document.getElementById("util-manutencao").textContent = manutencao;

  const trafego = bloqueiosCount >= 3 ? "Alto" : bloqueiosCount >= 1 ? "Moderado" : "Baixo";
  document.getElementById("trafego-nivel").textContent = `Nível: ${trafego}`;

  document.getElementById("analise-veiculos").textContent = veiculosCount;
  document.getElementById("analise-alertas").textContent = bloqueiosCount;
  document.getElementById("analise-rotas").textContent = rotasCount;

  updateVehicleList(veiculos);
}

function bindEvents() {
  authSwitchBtn.addEventListener("click", () => {
    setAuthMode(authMode === "login" ? "signup" : "login");
  });

  navAuthToggle.addEventListener("click", () => {
    setAuthMode(authMode === "login" ? "signup" : "login");
  });

  loginForm.addEventListener("submit", async (e) => {
    e.preventDefault();
    if (!validateLogin()) {
      alert("Preencha email e senha válidos.");
      return;
    }

    const email = document.getElementById("login-username").value.trim();
    const senha = document.getElementById("login-password").value;

    try {
      const res = await loginAPI(email, senha);
      saveSession(res.user, res.token || "dummy-jwt-token");
      showDashboard();
    } catch (err) {
      alert(`Falha no login: ${err.message}`);
    }
  });

  signupForm.addEventListener("submit", async (e) => {
    e.preventDefault();
    if (!validateSignup()) {
      alert("Dados inválidos. Verifique os campos de cadastro.");
      return;
    }

    const nome = document.getElementById("signup-name").value.trim();
    const email = document.getElementById("signup-email").value.trim();
    const senha = document.getElementById("signup-password").value;

    try {
      await registerAPI(nome, email, senha);
      const loginRes = await loginAPI(email, senha);
      saveSession(loginRes.user, loginRes.token || "dummy-jwt-token");
      showDashboard();
    } catch (err) {
      alert(`Falha no cadastro: ${err.message}`);
    }
  });

  logoutBtn.addEventListener("click", () => {
    clearSession();
    showAuth();
  });

  document.querySelectorAll(".toggle-pass").forEach(btn => {
    btn.addEventListener("click", () => {
      const id = btn.getAttribute("data-target");
      const input = document.getElementById(id);
      input.type = input.type === "password" ? "text" : "password";
    });
  });

  const btnBloqueio = document.getElementById("btn-bloqueio");
  btnBloqueio.addEventListener("click", async () => {
    await createRandomBlockAndRefresh();
  });

  document.querySelectorAll(".side-tab-btn").forEach(btn => {
    btn.addEventListener("click", () => {
      setDashboardTab(btn.getAttribute("data-side-tab"));
    });
  });

  document.getElementById("btn-refresh").addEventListener("click", refreshAllData);
  document.getElementById("btn-recalcular").addEventListener("click", async () => {
    document.getElementById("tempo-medio").textContent = `${10 + Math.floor(Math.random() * 8)} min`;
    await refreshAllData();
  });

  const btnRecalcularSide = document.getElementById("btn-recalcular-side");
  if (btnRecalcularSide) {
    btnRecalcularSide.addEventListener("click", async () => {
      document.getElementById("tempo-medio").textContent = `${10 + Math.floor(Math.random() * 8)} min`;
      await refreshAllData();
    });
  }
}

(function init() {
  setAuthMode("login");
  bindEvents();
  setDashboardTab("real-time");

  if (hasSession()) {
    showDashboard();
  }
})();
