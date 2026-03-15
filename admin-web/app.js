const API_BASE = "http://localhost:5050/api";

const loginView = document.getElementById("loginView");
const dashboardView = document.getElementById("dashboardView");
const loginBtn = document.getElementById("loginBtn");
const refreshBtn = document.getElementById("refreshBtn");
const logoutBtn = document.getElementById("logoutBtn");
const createScheduleBtn = document.getElementById("createScheduleBtn");

let token = localStorage.getItem("adminToken") || "";
let adminEmail = localStorage.getItem("adminEmail") || "";

function authHeaders() {
  return {
    "Content-Type": "application/json",
    Authorization: `Bearer ${token}`,
  };
}

async function api(path, options = {}) {
  const response = await fetch(`${API_BASE}${path}`, options);
  const json = await response.json().catch(() => ({}));
  if (!response.ok) {
    throw new Error(json?.error || json?.message || "Request failed");
  }
  return json;
}

function setAuthState(isLoggedIn) {
  loginView.classList.toggle("hidden", isLoggedIn);
  dashboardView.classList.toggle("hidden", !isLoggedIn);
  if (isLoggedIn) {
    document.getElementById("adminIdentity").textContent = `Signed in as ${adminEmail}`;
  }
}

function statCard(title, value, sub) {
  return `
    <div class="card">
      <h3 style="margin-bottom: 4px;">${title}</h3>
      <div style="font-size: 28px; font-weight: 700;">${value}</div>
      <div class="muted">${sub || ""}</div>
    </div>
  `;
}

function renderRows(bodyId, rows) {
  document.getElementById(bodyId).innerHTML = rows.join("") || `<tr><td colspan="6" class="muted">No data</td></tr>`;
}

function renderLiveMap(buses) {
  const box = document.getElementById("liveMapBox");
  if (!buses.length) {
    box.innerHTML = `<p class="muted">No active buses.</p>`;
    return;
  }
  box.innerHTML = buses
    .map((b) => {
      const lat = Number(b.current_latitude || 0).toFixed(4);
      const lng = Number(b.current_longitude || 0).toFixed(4);
      return `<div style="margin-bottom:8px;"><span class="badge">${b.bus_name || b.bus_number}</span> <span class="muted">${lat}, ${lng} • ${b.current_speed || 0} km/h</span></div>`;
    })
    .join("");
}

async function loadDashboard() {
  const [dashboard, bookings, buses, routes, live] = await Promise.all([
    api("/admin/dashboard", { headers: authHeaders() }),
    api("/admin/bookings", { headers: authHeaders() }),
    api("/admin/manage/buses", { headers: authHeaders() }),
    api("/admin/manage/routes", { headers: authHeaders() }),
    api("/admin/tracking/live?city=Hyderabad", { headers: authHeaders() }),
  ]);

  const stats = dashboard?.stats || {};
  document.getElementById("statsGrid").innerHTML = [
    statCard("Total Users", stats.totalUsers || 0, "Registered users"),
    statCard("Total Bookings", stats.totalBookings || 0, "All-time bookings"),
    statCard("Revenue", `INR ${stats.totalRevenue || 0}`, "Gross revenue"),
    statCard("Active Buses", (live?.buses || []).length, "Currently reporting"),
  ].join("");

  const bookingRows = (bookings?.bookings || []).slice(0, 20).map((b) => `
      <tr>
        <td>${b.booking_id}</td>
        <td>${b.name || "-"}</td>
        <td>${b.source_city || "-"} -> ${b.destination_city || "-"}</td>
        <td><span class="badge">${b.status || "-"}</span></td>
        <td>INR ${b.total_fare || 0}</td>
        <td>
          <button class="secondary" data-refund="${b.booking_id}">Refund</button>
        </td>
      </tr>
    `);
  renderRows("bookingsBody", bookingRows);

  const busRows = (buses?.buses || []).map((b) => `
      <tr>
        <td>${b.bus_number} - ${b.name}</td>
        <td>${b.operator_name || "-"}</td>
        <td>${b.bus_type || "-"}</td>
        <td>${b.total_seats || "-"}</td>
        <td>${b.is_active ? "Active" : "Inactive"}</td>
      </tr>
    `);
  renderRows("busesBody", busRows);

  const routeRows = (routes?.routes || []).map((r) => `
      <tr>
        <td>${r.route_id}</td>
        <td>${r.source_city}</td>
        <td>${r.destination_city}</td>
        <td>${r.distance_km || "-"} km</td>
      </tr>
    `);
  renderRows("routesBody", routeRows);

  renderLiveMap(live?.buses || []);

  document.querySelectorAll("button[data-refund]").forEach((btn) => {
    btn.addEventListener("click", async () => {
      const bookingId = btn.getAttribute("data-refund");
      const amount = window.prompt(`Refund amount for ${bookingId}`);
      if (!amount) return;
      try {
        await api("/admin/refunds", {
          method: "POST",
          headers: authHeaders(),
          body: JSON.stringify({ bookingId, amount: Number(amount) }),
        });
        await loadDashboard();
      } catch (error) {
        window.alert(error.message);
      }
    });
  });
}

loginBtn.addEventListener("click", async () => {
  const email = document.getElementById("email").value.trim();
  const password = document.getElementById("password").value;
  const err = document.getElementById("loginError");
  err.textContent = "";
  try {
    const response = await api("/admin/login", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ email, password }),
    });
    token = response.token;
    adminEmail = response.admin?.email || email;
    localStorage.setItem("adminToken", token);
    localStorage.setItem("adminEmail", adminEmail);
    setAuthState(true);
    await loadDashboard();
  } catch (error) {
    err.textContent = error.message;
  }
});

refreshBtn.addEventListener("click", () => loadDashboard().catch((e) => window.alert(e.message)));

logoutBtn.addEventListener("click", () => {
  token = "";
  adminEmail = "";
  localStorage.removeItem("adminToken");
  localStorage.removeItem("adminEmail");
  setAuthState(false);
});

createScheduleBtn.addEventListener("click", async () => {
  const busId = Number(document.getElementById("qcBusId").value);
  const routeId = Number(document.getElementById("qcRouteId").value);
  const departure = document.getElementById("qcDeparture").value;
  const arrival = document.getElementById("qcArrival").value;
  const msg = document.getElementById("quickCreateMsg");
  msg.textContent = "";

  try {
    await api("/operator/schedules", {
      method: "POST",
      headers: authHeaders(),
      body: JSON.stringify({
        busId,
        routeId,
        departureTime: new Date(departure).toISOString(),
        arrivalTime: new Date(arrival).toISOString(),
        baseFare: 699,
      }),
    });
    msg.textContent = "Schedule created.";
    await loadDashboard();
  } catch (error) {
    msg.textContent = error.message;
  }
});

(async function init() {
  if (!token) {
    setAuthState(false);
    return;
  }
  setAuthState(true);
  try {
    await loadDashboard();
  } catch {
    setAuthState(false);
  }
})();
