const API_BASE = "http://localhost:5050/api";

const loginView = document.getElementById("loginView");
const dashboardView = document.getElementById("dashboardView");
const loginBtn = document.getElementById("loginBtn");
const refreshBtn = document.getElementById("refreshBtn");
const logoutBtn = document.getElementById("logoutBtn");
const createScheduleBtn = document.getElementById("createScheduleBtn");
const AUTO_REFRESH_MS = 30000;

let token = localStorage.getItem("adminToken") || "";
let adminEmail = localStorage.getItem("adminEmail") || "";
let autoRefreshTimer = null;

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

function renderRows(bodyId, rows, colSpan = 6) {
  document.getElementById(bodyId).innerHTML = rows.join("") || `<tr><td colspan="${colSpan}" class="muted">No data</td></tr>`;
}

function startAutoRefresh() {
  if (autoRefreshTimer) {
    clearInterval(autoRefreshTimer);
  }
  autoRefreshTimer = setInterval(() => {
    loadDashboard().catch(() => {
      // Ignore polling failures and keep manual controls available.
    });
  }, AUTO_REFRESH_MS);
}

function stopAutoRefresh() {
  if (autoRefreshTimer) {
    clearInterval(autoRefreshTimer);
    autoRefreshTimer = null;
  }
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
      return `<div style="margin-bottom:8px;"><span class="badge">${b.bus_number || b.bus_id}</span> <span class="muted">${lat}, ${lng} • ${b.speed || 0} km/h</span></div>`;
    })
    .join("");
}

async function loadDashboard() {
  const [dashboard, revenue, bookings, buses, routes, live, emergency, waitlist] = await Promise.all([
    api("/admin/dashboard", { headers: authHeaders() }),
    api("/admin/revenue", { headers: authHeaders() }),
    api("/admin/bookings", { headers: authHeaders() }),
    api("/admin/manage/buses", { headers: authHeaders() }),
    api("/admin/manage/routes", { headers: authHeaders() }),
    api("/admin/tracking/live", { headers: authHeaders() }),
    api("/admin/emergency/active", { headers: authHeaders() }),
    api("/admin/waitlist/overview", { headers: authHeaders() }),
  ]);

  const totalRevenue = (revenue?.dailyRevenue || []).reduce((sum, row) => sum + Number(row.revenue || 0), 0);
  document.getElementById("statsGrid").innerHTML = [
    statCard("Total Users", dashboard?.activeUsers || 0, "Registered users"),
    statCard("Total Bookings", dashboard?.totalBookings || 0, "All-time bookings"),
    statCard("Revenue (30d)", `INR ${totalRevenue.toFixed(0)}`, "From confirmed bookings"),
    statCard("Active Buses", (live?.live || []).length, "Currently reporting"),
  ].join("");

  const bookingRows = (bookings?.bookings || []).slice(0, 20).map((b) => `
      <tr>
        <td>${b.booking_id}</td>
        <td>-</td>
        <td>-</td>
        <td><span class="badge">${b.status || "-"}</span></td>
        <td>INR ${b.total_fare || 0}</td>
        <td>
          <button class="secondary" data-refund="${b.booking_id}">Refund</button>
        </td>
      </tr>
    `);
  renderRows("bookingsBody", bookingRows);

  const busRows = (buses?.data || []).map((b) => `
      <tr>
        <td>${b.bus_number || b.id}${b.name ? ` - ${b.name}` : ""}</td>
        <td>${b.operator_name || "-"}</td>
        <td>${b.bus_type || "-"}</td>
        <td>${b.total_seats || b.capacity || "-"}</td>
        <td>${b.is_active ? "Active" : "Inactive"}</td>
      </tr>
    `);
  renderRows("busesBody", busRows, 5);

  const routeRows = (routes?.data || []).map((r) => `
      <tr>
        <td>${r.route_id || r.id || "-"}</td>
        <td>${r.source_city || r.source || "-"}</td>
        <td>${r.destination_city || r.destination || "-"}</td>
        <td>${r.distance_km || "-"} km</td>
      </tr>
    `);
  renderRows("routesBody", routeRows, 4);

  const emergencyRows = (emergency?.alerts || []).slice(0, 20).map((a) => `
      <tr>
        <td>${a.alert_id}</td>
        <td>${a.user_name || "-"}</td>
        <td>${a.bus_id || "-"}</td>
        <td><span class="badge">${a.severity || "high"}</span></td>
        <td>${a.status || "open"}</td>
        <td>${a.created_at ? new Date(a.created_at).toLocaleString() : "-"}</td>
        <td><button class="secondary" data-resolve-alert="${a.alert_id}">Resolve</button></td>
      </tr>
    `);
  renderRows("emergencyBody", emergencyRows, 7);

  const waitlistRows = (waitlist?.entries || []).slice(0, 20).map((w) => `
      <tr>
        <td>${w.schedule_id || "-"}</td>
        <td>${w.user_name || "-"}</td>
        <td>${w.requested_seat_count || 1}</td>
        <td>${Number(w.distance_km || 0).toFixed(1)} km</td>
        <td><span class="badge">${w.status || "waiting"}</span></td>
        <td>${w.created_at ? new Date(w.created_at).toLocaleString() : "-"}</td>
        <td>
          <button class="secondary" data-process-waitlist="${w.schedule_id || ""}" ${w.schedule_id ? "" : "disabled"}>Process</button>
        </td>
      </tr>
    `);
  renderRows("waitlistBody", waitlistRows, 7);

  renderLiveMap(live?.live || []);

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

  document.querySelectorAll("button[data-resolve-alert]").forEach((btn) => {
    btn.addEventListener("click", async () => {
      const alertId = btn.getAttribute("data-resolve-alert");
      if (!alertId) return;
      try {
        await api(`/admin/emergency/${alertId}/resolve`, {
          method: "POST",
          headers: authHeaders(),
          body: JSON.stringify({ reason: "resolved_from_dashboard" }),
        });
        await loadDashboard();
      } catch (error) {
        window.alert(error.message);
      }
    });
  });

  document.querySelectorAll("button[data-process-waitlist]").forEach((btn) => {
    btn.addEventListener("click", async () => {
      const scheduleId = btn.getAttribute("data-process-waitlist");
      if (!scheduleId) return;
      try {
        const result = await api(`/admin/waitlist/${scheduleId}/process`, {
          method: "POST",
          headers: authHeaders(),
        });
        window.alert(`Processed ${result.processedCount || 0} waitlist entries for schedule ${scheduleId}`);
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
    startAutoRefresh();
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
  stopAutoRefresh();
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
    stopAutoRefresh();
    return;
  }
  setAuthState(true);
  startAutoRefresh();
  try {
    await loadDashboard();
  } catch {
    stopAutoRefresh();
    setAuthState(false);
  }
})();
