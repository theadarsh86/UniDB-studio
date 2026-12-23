/* UniDB Studio — Core Engine: GPU Background, SQLite WASM Loader, Navigation, Exports */

window.AppState = {
  SQL: null,
  db: null,
  lastQueryResult: null,
  ready: false
};

const TABLE_METADATA = [
  { name: "departments", pk: "dept_id" },
  { name: "classrooms", pk: "room_id" },
  { name: "professors", pk: "prof_id" },
  { name: "courses", pk: "course_code" },
  { name: "prerequisites", pk: "(course_code, prereq_code)" },
  { name: "students", pk: "student_id" },
  { name: "sections", pk: "section_id" },
  { name: "enrollments", pk: "enrollment_id" },
  { name: "fee_accounts", pk: "account_id" }
];

const SYLLABUS_META = [
  { id: "sec-ch1", ch: "CH 1", co: "CO1", title: "ER Model & 3-Schema", desc: "Elmasri-Navathe ER SVG, weak entities, 3-schema views & data independence." },
  { id: "sec-ch2", ch: "CH 2", co: "CO1–CO2", title: "Relational Algebra", desc: "7-step ER mapping, live σ/π/⋈/⟕/÷ playground & FK violation lab." },
  { id: "sec-ch3", ch: "CH 3", co: "CO2", title: "SQL & Query Optimizer", desc: "Live SQLite WASM IDE, Visual CRUD & Selinger cost-based plan trees." },
  { id: "sec-ch4", ch: "CH 4", co: "CO3", title: "Normalization & FDs", desc: "Closure X+, Candidate Keys, Minimal Cover, 1NF→BCNF solver & anomalies." },
  { id: "sec-ch5", ch: "CH 5", co: "CO4", title: "B+ Tree & Hashing", desc: "Animated B+ Tree splits/range scans, hashing probes & SQLite index bench." },
  { id: "sec-ch6", ch: "CH 6", co: "CO4–CO5", title: "Transactions & ACID", desc: "Live SQLite ROLLBACK lab, state machine, precedence graph & recoverability." },
  { id: "sec-ch7", ch: "CH 7", co: "CO5", title: "Concurrency Control", desc: "2PL Lock Manager, Wait-For Graph deadlocks, Wait-Die/Wound-Wait & TSO." },
  { id: "sec-ch8", ch: "CH 8", co: "CO5", title: "NoSQL & CAP Theorem", desc: "Key-Value, Document, Column-Family, Graph Neo4j SVG & 3-node CAP lab." }
];

function escapeHTML(val) {
  return String(val ?? "").replace(/[&<>"']/g, c => ({
    "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;"
  })[c]);
}

function showToast(msg, duration = 3000) {
  const container = document.getElementById("toast-container");
  if (!container) return;
  const el = document.createElement("div");
  el.className = "toast";
  el.textContent = msg;
  container.appendChild(el);
  setTimeout(() => el.remove(), duration);
}

function downloadBlob(content, filename, mime) {
  const blob = content instanceof Blob ? content : new Blob([content], { type: mime });
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}

function b64ToUint8Array(b64) {
  const bin = atob(b64);
  const len = bin.length;
  const bytes = new Uint8Array(len);
  for (let i = 0; i < len; i++) bytes[i] = bin.charCodeAt(i);
  return bytes;
}

// Execute query and return array of objects
function queryObjects(sql, params = []) {
  if (!AppState.db) return [];
  const stmt = AppState.db.prepare(sql);
  if (params && params.length) stmt.bind(params);
  const rows = [];
  while (stmt.step()) rows.push(stmt.getAsObject());
  stmt.free();
  return rows;
}

function renderResultTable(columns, values, maxRows = 150) {
  if (!columns || !columns.length) {
    return '<div style="padding:16px;color:var(--text-muted);font-size:13px;">Query executed successfully (0 result columns returned).</div>';
  }
  const slice = values.slice(0, maxRows);
  let html = '<table class="data-table"><thead><tr>';
  columns.forEach(c => { html += `<th>${escapeHTML(c)}</th>`; });
  html += '</tr></thead><tbody>';
  if (!slice.length) {
    html += `<tr><td colspan="${columns.length}" style="text-align:center;color:var(--text-dim);">No rows matched.</td></tr>`;
  } else {
    slice.forEach(row => {
      html += '<tr>';
      row.forEach(cell => {
        const display = cell === null ? '<span style="color:var(--text-dim);font-style:italic;">NULL</span>' : escapeHTML(cell);
        html += `<td>${display}</td>`;
      });
      html += '</tr>';
    });
  }
  html += '</tbody></table>';
  if (values.length > maxRows) {
    html += `<div style="padding:8px 12px;font-size:12px;color:var(--amber);">Showing first ${maxRows} of ${values.length} rows. Use Export CSV for full result.</div>`;
  }
  return html;
}

// GPU-accelerated Canvas Node Network Background
function initGPUBackground() {
  const canvas = document.getElementById("gpu-bg-canvas");
  if (!canvas || window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
  const ctx = canvas.getContext("2d");
  let w, h, nodes = [];
  const NODE_COUNT = 42;

  function resize() {
    w = canvas.width = window.innerWidth;
    h = canvas.height = window.innerHeight;
  }
  window.addEventListener("resize", resize);
  resize();

  for (let i = 0; i < NODE_COUNT; i++) {
    nodes.push({
      x: Math.random() * w,
      y: Math.random() * h,
      vx: (Math.random() - 0.5) * 0.35,
      vy: (Math.random() - 0.5) * 0.35,
      r: 1.5 + Math.random() * 2.2,
      hue: i % 2 === 0 ? "139,92,246" : "56,189,248"
    });
  }

  function frame() {
    ctx.clearRect(0, 0, w, h);
    for (let i = 0; i < nodes.length; i++) {
      const a = nodes[i];
      a.x += a.vx; a.y += a.vy;
      if (a.x < 0 || a.x > w) a.vx *= -1;
      if (a.y < 0 || a.y > h) a.vy *= -1;

      for (let j = i + 1; j < nodes.length; j++) {
        const b = nodes[j];
        const dx = a.x - b.x, dy = a.y - b.y;
        const dist = Math.hypot(dx, dy);
        if (dist < 165) {
          ctx.strokeStyle = `rgba(139, 92, 246, ${(1 - dist / 165) * 0.16})`;
          ctx.lineWidth = 1;
          ctx.beginPath();
          ctx.moveTo(a.x, a.y);
          ctx.lineTo(b.x, b.y);
          ctx.stroke();
        }
      }

      ctx.fillStyle = `rgba(${a.hue}, 0.55)`;
      ctx.beginPath();
      ctx.arc(a.x, a.y, a.r, 0, Math.PI * 2);
      ctx.fill();
    }
    requestAnimationFrame(frame);
  }
  requestAnimationFrame(frame);
}

// Navigation
function navigateTo(sectionId) {
  document.querySelectorAll(".module-section").forEach(s => s.classList.remove("active"));
  document.querySelectorAll(".nav-item").forEach(b => b.classList.remove("active"));

  const sec = document.getElementById(sectionId);
  if (sec) sec.classList.add("active");
  const btn = document.querySelector(`.nav-item[data-target="${sectionId}"]`);
  if (btn) btn.classList.add("active");

  const meta = SYLLABUS_META.find(m => m.id === sectionId);
  const titleEl = document.getElementById("topbar-title");
  const coEl = document.getElementById("topbar-co");
  if (meta) {
    titleEl.textContent = `${meta.ch}: ${meta.title}`;
    coEl.textContent = meta.co;
  } else if (sectionId === "sec-downloads") {
    titleEl.textContent = "Reference Database Download & Export Center";
    coEl.textContent = "SQLite • MySQL • CSV • JSON";
  } else {
    titleEl.textContent = "Overview & Syllabus Command Center";
    coEl.textContent = "CO1 – CO5";
  }

  document.getElementById("sidebar").classList.remove("open");
  window.scrollTo({ top: 0, behavior: "smooth" });
}

function setupNavigation() {
  document.querySelectorAll(".nav-item").forEach(btn => {
    btn.addEventListener("click", () => navigateTo(btn.dataset.target));
  });
  document.getElementById("mobile-menu-btn").addEventListener("click", () => {
    document.getElementById("sidebar").classList.toggle("open");
  });

  // Subtabs
  document.querySelectorAll(".subtabs").forEach(group => {
    const btns = group.querySelectorAll(".subtab-btn");
    btns.forEach(btn => {
      btn.addEventListener("click", () => {
        btns.forEach(b => b.classList.remove("active"));
        btn.classList.add("active");
        const parent = group.parentElement;
        parent.querySelectorAll(":scope > .subtab-panel").forEach(p => p.classList.remove("active"));
        const target = document.getElementById(btn.dataset.tab);
        if (target) target.classList.add("active");
      });
    });
  });

  // Syllabus launch grid on overview
  const grid = document.getElementById("syllabus-launch-grid");
  if (grid) {
    grid.innerHTML = SYLLABUS_META.map(m => `
      <div class="kpi-card" style="cursor:pointer;" onclick="navigateTo('${m.id}')">
        <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:6px;">
          <span class="badge badge-violet">${m.ch}</span>
          <span class="badge badge-cyan">${m.co}</span>
        </div>
        <div style="font-weight:700;font-size:14.5px;margin-bottom:6px;">${m.title}</div>
        <div class="kpi-meta">${m.desc}</div>
      </div>
    `).join("");
  }
}

// Refresh Live Overview KPIs & Tables
function refreshOverviewStats() {
  if (!AppState.db) return;
  let total = 0;
  let tbody = "";
  TABLE_METADATA.forEach(t => {
    let cnt = 0;
    try {
      const r = AppState.db.exec(`SELECT COUNT(*) FROM ${t.name}`);
      cnt = r.length ? r[0].values[0][0] : 0;
    } catch (e) { cnt = 0; }
    total += cnt;
    tbody += `<tr>
      <td><code>${t.name}</code></td>
      <td><strong class="text-cyan">${cnt}</strong></td>
      <td><code>${t.pk}</code></td>
      <td><button class="btn btn-outline btn-sm" onclick="inspectTableInStudio('${t.name}')">Browse</button></td>
    </tr>`;
  });

  document.getElementById("overview-table-stats").innerHTML = tbody;
  document.getElementById("kpi-total-rows").textContent = total.toLocaleString();

  try {
    const stCnt = AppState.db.exec("SELECT COUNT(*) FROM students")[0].values[0][0];
    const enCnt = AppState.db.exec("SELECT COUNT(*) FROM enrollments")[0].values[0][0];
    document.getElementById("kpi-students-enroll").textContent = `${stCnt} / ${enCnt}`;
  } catch (e) {}

  try {
    const depts = queryObjects("SELECT * FROM v_department_analytics ORDER BY avg_cgpa DESC");
    document.getElementById("overview-dept-stats").innerHTML = depts.map(d => `
      <tr>
        <td><span class="badge badge-violet">${escapeHTML(d.dept_code)}</span></td>
        <td>${d.total_students}</td>
        <td class="text-emerald"><strong>${d.avg_cgpa}</strong></td>
        <td>${d.faculty_count}</td>
        <td>${d.course_count}</td>
      </tr>
    `).join("");
  } catch (e) {}

  // CSV Download buttons
  const csvDiv = document.getElementById("csv-download-buttons");
  if (csvDiv) {
    csvDiv.innerHTML = TABLE_METADATA.map(t =>
      `<button class="chip" onclick="downloadTableCSV('${t.name}')">⬇ ${t.name}.csv</button>`
    ).join("");
  }
}

function inspectTableInStudio(tableName) {
  navigateTo("sec-ch3");
  const ed = document.getElementById("sql-editor");
  if (ed) {
    ed.value = `SELECT * FROM ${tableName} LIMIT 50;`;
    if (typeof runEditorSQL === "function") runEditorSQL();
  }
}

// Downloads
function downloadLiveSQLite() {
  if (!AppState.db) return showToast("Database still initializing...");
  const binary = AppState.db.export();
  downloadBlob(binary, "university.sqlite", "application/x-sqlite3");
  showToast("Downloaded live university.sqlite!");
}

function downloadMySQLDump() {
  if (window.PREBUILT_MYSQL_SQL) {
    downloadBlob(window.PREBUILT_MYSQL_SQL, "university_mysql.sql", "application/sql");
    showToast("Downloaded university_mysql.sql!");
  }
}

function downloadLiveJSON() {
  if (!AppState.db) return;
  const out = { exported_at: new Date().toISOString(), tables: {} };
  TABLE_METADATA.forEach(t => {
    try { out.tables[t.name] = queryObjects(`SELECT * FROM ${t.name}`); } catch (e) {}
  });
  downloadBlob(JSON.stringify(out, null, 2), "university_dataset.json", "application/json");
  showToast("Downloaded university_dataset.json!");
}

function downloadTableCSV(tableName) {
  if (!AppState.db) return;
  const res = AppState.db.exec(`SELECT * FROM ${tableName}`);
  if (!res.length) return showToast("Table is empty.");
  const { columns, values } = res[0];
  const csvLines = [columns.join(",")];
  values.forEach(row => {
    csvLines.push(row.map(v => `"${String(v ?? "").replace(/"/g, '""')}"`).join(","));
  });
  downloadBlob(csvLines.join("\n"), `${tableName}.csv`, "text/csv");
  showToast(`Exported ${tableName}.csv (${values.length} rows)`);
}

function exportLastQueryCSV() {
  const r = AppState.lastQueryResult;
  if (!r || !r.columns) return showToast("Run a SELECT query first.");
  const lines = [r.columns.join(",")];
  r.values.forEach(row => lines.push(row.map(v => `"${String(v ?? "").replace(/"/g, '""')}"`).join(",")));
  downloadBlob(lines.join("\n"), "query_result.csv", "text/csv");
  showToast("Exported query result as CSV!");
}

// Boot SQLite WASM & Load Prebuilt Reference DB
async function loadPrebuiltBinary() {
  // Try fetching binary file from GitHub Pages first; fall back seamlessly to embedded base64 for local file://
  try {
    const resp = await fetch("database/university.sqlite");
    if (resp.ok) {
      const buf = await resp.arrayBuffer();
      return new Uint8Array(buf);
    }
  } catch (e) {
    // Expected on file:// protocol
  }
  return b64ToUint8Array(window.PREBUILT_SQLITE_B64);
}

async function resetDatabase() {
  if (!AppState.SQL) return;
  const bytes = await loadPrebuiltBinary();
  if (AppState.db) AppState.db.close();
  AppState.db = new AppState.SQL.Database(bytes);
  AppState.db.run("PRAGMA foreign_keys = ON;");
  refreshOverviewStats();
  if (typeof initCh1Ch2 === "function") initCh1Ch2();
  if (typeof initCh3Ch4 === "function") initCh3Ch4();
  if (typeof initCh5Ch6 === "function") initCh5Ch6();
  if (typeof initCh7Ch8 === "function") initCh7Ch8();
  showToast("Restored prebuilt 1,007-row Reference UniversityDB!");
}

async function bootEngine() {
  initGPUBackground();
  setupNavigation();

  const statusText = document.getElementById("engine-status-text");
  try {
    AppState.SQL = await initSqlJs({
      locateFile: file => `https://cdnjs.cloudflare.com/ajax/libs/sql.js/1.12.0/${file}`
    });
    const bytes = await loadPrebuiltBinary();
    AppState.db = new AppState.SQL.Database(bytes);
    AppState.db.run("PRAGMA foreign_keys = ON;");
    AppState.ready = true;

    statusText.textContent = "SQLite WASM • 1,007 Rows Live";
    refreshOverviewStats();

    // Initialize all chapter modules
    if (typeof initCh1Ch2 === "function") initCh1Ch2();
    if (typeof initCh3Ch4 === "function") initCh3Ch4();
    if (typeof initCh5Ch6 === "function") initCh5Ch6();
    if (typeof initCh7Ch8 === "function") initCh7Ch8();

    // Custom SQLite upload listener
    const up = document.getElementById("upload-sqlite-input");
    if (up) {
      up.addEventListener("change", e => {
        const file = e.target.files[0];
        if (!file) return;
        const reader = new FileReader();
        reader.onload = () => {
          try {
            const arr = new Uint8Array(reader.result);
            if (AppState.db) AppState.db.close();
            AppState.db = new AppState.SQL.Database(arr);
            AppState.db.run("PRAGMA foreign_keys = ON;");
            statusText.textContent = `Loaded: ${file.name}`;
            refreshOverviewStats();
            showToast(`Loaded custom database: ${file.name}`);
          } catch (err) {
            showToast("Invalid SQLite file: " + err.message);
          }
        };
        reader.readAsArrayBuffer(file);
      });
    }
  } catch (err) {
    statusText.textContent = "Engine Load Error (Check Internet)";
    console.error(err);
    showToast("Failed to load sql.js WASM CDN: " + err.message, 6000);
  }
}

window.addEventListener("DOMContentLoaded", bootEngine);
