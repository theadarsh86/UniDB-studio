/* Chapter 7 (2PL, Deadlocks, TSO) & Chapter 8 (4 NoSQL Models, Graph DB SVG, CAP Theorem Cluster) */

// ---------------------------------------------------------
// CHAPTER 7: 2PL LOCK MANAGER & WAIT-FOR GRAPH SIMULATOR
// ---------------------------------------------------------
let sim2PL = { steps: [], idx: 0, locks: {}, waits: [], logs: [], deadlocked: false };

const SCENARIOS_2PL = {
  deadlock: [
    { tx: "T1", ts: 1, action: "LOCK-S", item: "Row_1001" },
    { tx: "T2", ts: 2, action: "LOCK-S", item: "Row_1002" },
    { tx: "T1", ts: 1, action: "LOCK-X", item: "Row_1002" },
    { tx: "T2", ts: 2, action: "LOCK-X", item: "Row_1001" }
  ],
  waitdie: [
    { tx: "T1", ts: 1, action: "LOCK-X", item: "CGPA_1001" },
    { tx: "T2", ts: 2, action: "LOCK-X", item: "CGPA_1002" },
    { tx: "T1", ts: 1, action: "LOCK-X", item: "CGPA_1002", policy: "waitdie" },
    { tx: "T2", ts: 2, action: "LOCK-X", item: "CGPA_1001", policy: "waitdie" }
  ],
  woundwait: [
    { tx: "T1", ts: 1, action: "LOCK-X", item: "Seat_DBMS" },
    { tx: "T2", ts: 2, action: "LOCK-X", item: "Seat_OS" },
    { tx: "T1", ts: 1, action: "LOCK-X", item: "Seat_OS", policy: "woundwait" },
    { tx: "T1", ts: 1, action: "COMMIT", item: null }
  ],
  clean: [
    { tx: "T1", ts: 1, action: "LOCK-S", item: "Course_26ECSC201" },
    { tx: "T2", ts: 2, action: "LOCK-S", item: "Course_26ECSC201" },
    { tx: "T2", ts: 2, action: "COMMIT", item: null },
    { tx: "T1", ts: 1, action: "UPGRADE-X", item: "Course_26ECSC201" },
    { tx: "T1", ts: 1, action: "COMMIT", item: null }
  ]
};

function init2PLScenario() {
  const sc = document.getElementById("twopl-scenario").value;
  const variant = document.getElementById("twopl-variant").value;
  sim2PL = {
    steps: JSON.parse(JSON.stringify(SCENARIOS_2PL[sc])),
    idx: 0,
    locks: {},
    waits: [],
    logs: [`Initialized ${variant.toUpperCase()} 2PL — Scenario: ${sc}. Click 'Step Next Op' or 'Run Full Trace'.`],
    deadlocked: false,
    variant
  };
  if (variant === "conservative") {
    sim2PL.logs.push("🛡️ Conservative 2PL pre-declares and atomically acquires ALL locks before execution → Deadlock is IMPOSSIBLE!");
  }
  render2PLUI();
}

function step2PL() {
  if (sim2PL.idx >= sim2PL.steps.length || sim2PL.deadlocked) return;
  const op = sim2PL.steps[sim2PL.idx++];
  const { tx, ts, action, item, policy } = op;

  if (sim2PL.variant === "conservative" && sim2PL.idx === 1) {
    sim2PL.locks["ALL_DECLARED_ITEMS"] = { mode: "X (Pre-locked)", holders: [tx], queue: [] };
    sim2PL.logs.push(`[Step ${sim2PL.idx}] ${tx} atomically acquired ALL required locks before start. No wait-for cycle can form!`);
    render2PLUI();
    return;
  }

  if (action === "COMMIT") {
    Object.keys(sim2PL.locks).forEach(k => {
      sim2PL.locks[k].holders = sim2PL.locks[k].holders.filter(h => h !== tx);
      if (sim2PL.locks[k].holders.length === 0) delete sim2PL.locks[k];
    });
    sim2PL.waits = sim2PL.waits.filter(w => w.from !== tx && w.to !== tx);
    sim2PL.logs.push(`[Step ${sim2PL.idx}] ✅ ${tx} COMMITTED & released all locks (${sim2PL.variant === "strict" ? "Strict 2PL prevents cascading aborts" : "Shrinking phase complete"}).`);
    render2PLUI();
    return;
  }

  const cur = sim2PL.locks[item];
  if (!cur) {
    sim2PL.locks[item] = { mode: action === "LOCK-S" ? "SHARED (S)" : "EXCLUSIVE (X)", holders: [tx], queue: [] };
    sim2PL.logs.push(`[Step ${sim2PL.idx}] 🔒 ${tx} acquired ${sim2PL.locks[item].mode} on ${item} (Growing Phase).`);
  } else if (action === "LOCK-S" && cur.mode.startsWith("SHARED")) {
    if (!cur.holders.includes(tx)) cur.holders.push(tx);
    sim2PL.logs.push(`[Step ${sim2PL.idx}] 🔒 ${tx} joined SHARED (S) lock on ${item} (Compatible S+S).`);
  } else if (action === "UPGRADE-X" && cur.holders.length === 1 && cur.holders[0] === tx) {
    cur.mode = "EXCLUSIVE (X)";
    sim2PL.logs.push(`[Step ${sim2PL.idx}] ⬆ ${tx} UPGRADED S-lock → X-lock on ${item} (Lock Conversion).`);
  } else {
    // Conflict!
    const holder = cur.holders.find(h => h !== tx) || cur.holders[0];
    const holderTs = holder === "T1" ? 1 : 2;
    if (policy === "waitdie") {
      if (ts < holderTs) {
        cur.queue.push(tx);
        sim2PL.waits.push({ from: tx, to: holder, item });
        sim2PL.logs.push(`[Step ${sim2PL.idx}] ⏳ WAIT-DIE: Older ${tx} (TS=${ts}) WAITS for younger ${holder} (TS=${holderTs}) on ${item}.`);
      } else {
        sim2PL.logs.push(`[Step ${sim2PL.idx}] 💀 WAIT-DIE: Younger ${tx} (TS=${ts}) DIES (aborts & restarts with same TS) rather than waiting for older ${holder} → Deadlock prevented!`);
      }
    } else if (policy === "woundwait") {
      if (ts < holderTs) {
        cur.holders = [tx];
        cur.mode = "EXCLUSIVE (X)";
        sim2PL.logs.push(`[Step ${sim2PL.idx}] ⚡ WOUND-WAIT: Older ${tx} (TS=${ts}) WOUNDS (preempts & aborts) younger ${holder} (TS=${holderTs}) and takes X-lock on ${item} → Deadlock prevented!`);
      } else {
        cur.queue.push(tx);
        sim2PL.waits.push({ from: tx, to: holder, item });
        sim2PL.logs.push(`[Step ${sim2PL.idx}] ⏳ WOUND-WAIT: Younger ${tx} waits for older ${holder}.`);
      }
    } else {
      cur.queue.push(tx);
      sim2PL.waits.push({ from: tx, to: holder, item });
      sim2PL.logs.push(`[Step ${sim2PL.idx}] ⏳ CONFLICT! ${tx} requests ${action} on ${item} held by ${holder} → ${tx} WAITS.`);
      // Check 2-node cycle in wait-for graph
      if (sim2PL.waits.some(w => w.from === holder && w.to === tx)) {
        sim2PL.deadlocked = true;
        sim2PL.logs.push(`🚨 DEADLOCK DETECTED in Wait-For Graph: ${tx} → ${holder} → ${tx} CYCLE! Victim abort required.`);
      }
    }
  }
  render2PLUI();
}

function runAll2PL() {
  while (sim2PL.idx < sim2PL.steps.length && !sim2PL.deadlocked) step2PL();
}

function render2PLUI() {
  // Lock table
  const keys = Object.keys(sim2PL.locks);
  document.getElementById("lock-table-body").innerHTML = keys.length
    ? keys.map(k => `<tr><td><code>${k}</code></td><td><span class="badge ${sim2PL.locks[k].mode.startsWith('EX')?'badge-red':'badge-cyan'}">${sim2PL.locks[k].mode}</span></td><td>${sim2PL.locks[k].holders.join(", ")}</td><td class="text-amber">${sim2PL.locks[k].queue.join(", ") || "—"}</td></tr>`).join("")
    : `<tr><td colspan="4" style="text-align:center;color:var(--text-dim);">No active locks.</td></tr>`;

  document.getElementById("twopl-trace-log").textContent = sim2PL.logs.join("\n\n");
  const badge = document.getElementById("twopl-status-badge");
  badge.textContent = sim2PL.deadlocked ? "🚨 DEADLOCK CYCLE" : `Step ${sim2PL.idx}/${sim2PL.steps.length}`;
  badge.className = "badge " + (sim2PL.deadlocked ? "badge-red" : "badge-amber");

  // Wait-For Graph SVG
  const edges = sim2PL.waits.map(w => {
    const x1 = w.from === "T1" ? 130 : 290, x2 = w.to === "T1" ? 130 : 290;
    const curveY = w.from === "T1" ? 65 : 175;
    return `<path d="M ${x1} 120 Q 210 ${curveY} ${x2} 120" fill="none" stroke="${sim2PL.deadlocked ? '#fb7185' : '#fbbf24'}" stroke-width="2.5" marker-end="url(#wfgArr)"/>
            <text x="210" y="${w.from==='T1'?78:172}" fill="#fde68a" font-size="10" text-anchor="middle">waits (${w.item})</text>`;
  }).join("");

  document.getElementById("wfg-svg-container").innerHTML = `
  <svg viewBox="0 0 420 220" width="100%" height="220" style="font-family:'JetBrains Mono',monospace;">
    <defs><marker id="wfgArr" markerWidth="8" markerHeight="8" refX="7" refY="4" orient="auto"><polygon points="0 0, 8 4, 0 8" fill="${sim2PL.deadlocked ? '#fb7185' : '#fbbf24'}"/></marker></defs>
    <text x="210" y="24" fill="#94a3b8" font-size="11" text-anchor="middle">Wait-For Graph (WFG)</text>
    ${edges}
    <circle cx="110" cy="120" r="28" fill="#172038" stroke="${sim2PL.deadlocked ? '#fb7185' : '#38bdf8'}" stroke-width="2.5"/>
    <text x="110" y="124" fill="#fff" font-size="13" font-weight="700" text-anchor="middle">T1 (TS=1)</text>
    <circle cx="310" cy="120" r="28" fill="#172038" stroke="${sim2PL.deadlocked ? '#fb7185' : '#8b5cf6'}" stroke-width="2.5"/>
    <text x="310" y="124" fill="#fff" font-size="13" font-weight="700" text-anchor="middle">T2 (TS=2)</text>
  </svg>`;
}

// ---------------------------------------------------------
// CHAPTER 7: TIMESTAMP ORDERING (TSO) PROTOCOL TRACER
// ---------------------------------------------------------
const TSO_PRESETS = [
  { name: "Syllabus Ch7 Q4: S1", s: "r2(z); r2(y); w2(y); r3(y); r3(z); r1(x); w1(x); w3(y); w3(z); r2(x); r1(y); w1(y); w2(x)" },
  { name: "Syllabus Ch7 Q4: S2", s: "r3(y); r3(z); r1(x); w1(x); w3(y); w3(z); r2(z); r1(y); w1(y); r2(y); w2(y); r2(x); w2(x)" },
  { name: "Valid TSO Schedule", s: "r1(x); w1(x); r2(x); w2(x); r3(x); w3(x)" }
];

function runTSO() {
  const ops = parseSchedule(document.getElementById("tso-input").value);
  const rTS = {}, wTS = {};
  const aborted = new Set();
  const rows = [];

  ops.forEach((op, idx) => {
    const ts = Number(op.tx.slice(1));
    const x = op.item;
    if (!x) return;
    if (!(x in rTS)) { rTS[x] = 0; wTS[x] = 0; }

    let status = "", badge = "badge-green";
    if (aborted.has(op.tx)) {
      status = `Skipped (${op.tx} already aborted & awaiting restart)`;
      badge = "badge-amber";
    } else if (op.type === "r") {
      if (ts < wTS[x]) {
        aborted.add(op.tx);
        status = `ABORT ${op.tx}! TS(${op.tx})=${ts} < W-TS(${x})=${wTS[x]} (Too late to read)`;
        badge = "badge-red";
      } else {
        rTS[x] = Math.max(rTS[x], ts);
        status = `OK → R-TS(${x}) = max(${rTS[x]}, ${ts}) = ${rTS[x]}`;
      }
    } else if (op.type === "w") {
      if (ts < rTS[x] || ts < wTS[x]) {
        aborted.add(op.tx);
        status = `ABORT ${op.tx}! TS=${ts} violates R-TS(${x})=${rTS[x]} or W-TS(${x})=${wTS[x]}`;
        badge = "badge-red";
      } else {
        wTS[x] = ts;
        status = `OK → W-TS(${x}) = ${ts}`;
      }
    }
    rows.push(`<tr>
      <td>${idx + 1}</td>
      <td><code>${op.raw}</code></td>
      <td>${ts}</td>
      <td>R-TS(${x})=${rTS[x]}, W-TS(${x})=${wTS[x]}</td>
      <td><span class="badge ${badge}">${escapeHTML(status)}</span></td>
    </tr>`);
  });

  document.getElementById("tso-result-container").innerHTML = `
    <div class="alert ${aborted.size ? 'alert-warn' : 'alert-success'}">
      <strong>Verdict:</strong> ${aborted.size ? `Basic TSO REJECTS & ABORTS [${[...aborted].join(", ")}] to preserve Timestamp Serializability.` : "✅ Basic TSO ALLOWS entire schedule with zero rollbacks!"}
    </div>
    <div class="table-scroll"><table class="data-table">
      <thead><tr><th>#</th><th>Operation</th><th>TS(Ti)</th><th>Item Timestamps After</th><th>TSO Decision</th></tr></thead>
      <tbody>${rows.join("")}</tbody>
    </table></div>`;
}

// ---------------------------------------------------------
// CHAPTER 8: 4 NOSQL DATA MODELS + GRAPH SVG + CAP CLUSTER
// ---------------------------------------------------------
function runKVLookup() {
  const key = document.getElementById("kv-key-input").value.trim();
  const m = key.match(/^student:(\d+)$/);
  const out = document.getElementById("kv-output");
  if (!m) {
    out.textContent = `> GET ${key}\n(nil) — Try keys like student:1001 through student:1160`;
    return;
  }
  const rows = queryObjects("SELECT s.usn, s.full_name, d.dept_code, s.semester, s.cgpa, s.scholarship_tier FROM students s JOIN departments d ON s.dept_id=d.dept_id WHERE s.student_id=?", [Number(m[1])]);
  if (!rows.length) {
    out.textContent = `> GET ${key}\n(nil) — Key not found in Redis cache.`;
  } else {
    out.textContent = `> GET "${key}"   # TTL: 3600s | Latency: 0.14ms (O(1) Hash Bucket)\n` + JSON.stringify(rows[0], null, 2);
  }
}

function runDocumentQuery() {
  const filter = document.getElementById("doc-dept-filter").value;
  let sql = `SELECT s.student_id, s.usn, s.full_name, s.cgpa, s.city, d.dept_code, d.dept_name
             FROM students s JOIN departments d ON s.dept_id = d.dept_id`;
  if (filter !== "ALL") sql += ` WHERE d.dept_code = '${filter}' AND s.cgpa >= 8.5`;
  sql += ` ORDER BY s.cgpa DESC LIMIT 3`;
  const studs = queryObjects(sql);
  const docs = studs.map(s => {
    const enrolls = queryObjects(`
      SELECT c.course_code, c.title, e.total_marks, e.grade,
             ROUND(e.classes_attended*100.0/e.classes_held,1) AS attendance_pct
      FROM enrollments e JOIN sections sec ON e.section_id=sec.section_id
      JOIN courses c ON sec.course_code=c.course_code
      WHERE e.student_id = ?`, [s.student_id]);
    return {
      _id: s.usn,
      full_name: s.full_name,
      cgpa: s.cgpa,
      city: s.city,
      department: { code: s.dept_code, name: s.dept_name },
      embedded_enrollments: enrolls
    };
  });
  document.getElementById("doc-output").textContent =
    `// MongoDB Shell Query (No JOIN needed — denormalized embedded array!)\ndb.students.find(${filter === "ALL" ? "{}" : `{ "department.code": "${filter}", "cgpa": { "$gte": 8.5 } }`}).limit(3)\n\n` +
    JSON.stringify(docs, null, 2);
}

function renderCassandraPartition(deptCode, btn) {
  document.querySelectorAll("#cassandra-dept-chips .chip").forEach(c => c.classList.remove("active"));
  if (btn) btn.classList.add("active");
  const rows = queryObjects(`
    SELECT s.usn, s.full_name, s.cgpa, c.course_code, e.grade,
           ROUND(e.classes_attended*100.0/e.classes_held,1) AS att
    FROM students s JOIN departments d ON s.dept_id=d.dept_id
    JOIN enrollments e ON s.student_id=e.student_id
    JOIN sections sec ON e.section_id=sec.section_id
    JOIN courses c ON sec.course_code=c.course_code
    WHERE d.dept_code = ? ORDER BY s.usn LIMIT 30`, [deptCode]);

  // Group into wide-column rows by USN
  const grouped = {};
  rows.forEach(r => {
    if (!grouped[r.usn]) grouped[r.usn] = { usn: r.usn, name: r.full_name, cgpa: r.cgpa, cols: [] };
    grouped[r.usn].cols.push(`${r.course_code}: ${r.grade} (${r.att}%)`);
  });

  const html = `<table class="data-table">
    <thead><tr><th>Partition Key (dept)</th><th>Clustering Key (usn)</th><th>CF: profile</th><th>CF: dynamic_grades (Sparse Wide Columns)</th></tr></thead>
    <tbody>${Object.values(grouped).map(g => `<tr>
      <td><span class="badge badge-cyan">${deptCode}</span></td>
      <td><code>${g.usn}</code></td>
      <td>${escapeHTML(g.name)} (CGPA ${g.cgpa})</td>
      <td>${g.cols.map(c => `<span class="badge badge-violet" style="margin-right:4px;">${escapeHTML(c)}</span>`).join("")}</td>
    </tr>`).join("")}</tbody></table>`;
  document.getElementById("cassandra-output").innerHTML = html;
}

// Graph DB Neo4j SVG Explorer
const GRAPH_MODES = [
  {
    name: "CSE & AI Course Prerequisite DAG",
    cypher: "MATCH (c:Course)-[:REQUIRES*1..3]->(pre:Course)\nWHERE c.dept IN ['CSE', 'AIDS']\nRETURN c, pre",
    render: () => {
      const nodes = [
        { id: "26ECSC101", label: "DSA\n101", x: 110, y: 110, col: "#34d399" },
        { id: "26ECSC102", label: "DMS\n102", x: 110, y: 245, col: "#34d399" },
        { id: "26EADS101", label: "LinAlg\n101", x: 110, y: 340, col: "#34d399" },
        { id: "26ECSC201", label: "DBMS\n201", x: 350, y: 175, col: "#8b5cf6" },
        { id: "26ECSC202", label: "OS\n202", x: 350, y: 70, col: "#8b5cf6" },
        { id: "26EADS201", label: "ML\n201", x: 350, y: 315, col: "#8b5cf6" },
        { id: "26ECSC301", label: "CN\n301", x: 590, y: 75, col: "#38bdf8" },
        { id: "26EADS202", label: "DataMine\n202", x: 590, y: 200, col: "#38bdf8" },
        { id: "26EADS301", label: "DeepLearn\n301", x: 590, y: 320, col: "#38bdf8" },
        { id: "26ECSC401", label: "DistDB\n401", x: 830, y: 120, col: "#fbbf24" },
        { id: "26EADS401", label: "BigData\nNoSQL", x: 830, y: 255, col: "#fbbf24" }
      ];
      const edges = [
        ["26ECSC201","26ECSC101"], ["26ECSC201","26ECSC102"], ["26ECSC202","26ECSC101"],
        ["26ECSC301","26ECSC202"], ["26ECSC401","26ECSC201"], ["26ECSC401","26ECSC301"],
        ["26EADS202","26ECSC201"], ["26EADS401","26EADS202"], ["26EADS401","26ECSC201"],
        ["26EADS201","26EADS101"], ["26EADS301","26EADS201"]
      ];
      return drawGraphSVG(nodes, edges, "REQUIRES");
    }
  },
  {
    name: "DBMS Ecosystem (Students ↔ Course ↔ Prof)",
    cypher: "MATCH (s:Student)-[:ENROLLED_IN]->(c:Course {code:'26ECSC201'})<-[:TEACHES]-(p:Professor)\nRETURN s, c, p LIMIT 6",
    render: () => {
      const topS = queryObjects("SELECT s.full_name, e.grade FROM enrollments e JOIN students s ON e.student_id=s.student_id JOIN sections sec ON e.section_id=sec.section_id WHERE sec.course_code='26ECSC201' ORDER BY e.total_marks DESC LIMIT 5");
      const prof = queryObjects("SELECT p.full_name FROM sections sec JOIN professors p ON sec.prof_id=p.prof_id WHERE sec.course_code='26ECSC201' LIMIT 2");
      const nodes = [
        { id: "DBMS", label: "DBMS\n26ECSC201", x: 470, y: 190, col: "#8b5cf6" },
        { id: "DEPT", label: "CSE Dept", x: 470, y: 55, col: "#34d399" }
      ];
      const edges = [["DBMS", "DEPT"]];
      topS.forEach((s, i) => {
        const nid = "S" + i;
        nodes.push({ id: nid, label: s.full_name.split(" ")[0] + `\n(${s.grade})`, x: 145, y: 55 + i * 72, col: "#38bdf8" });
        edges.push([nid, "DBMS"]);
      });
      prof.forEach((p, i) => {
        const pid = "P" + i;
        nodes.push({ id: pid, label: p.full_name.replace("Dr. ", "Dr.\n"), x: 800, y: 125 + i * 130, col: "#fbbf24" });
        edges.push([pid, "DBMS"]);
      });
      return drawGraphSVG(nodes, edges, "LINKED");
    }
  }
];

function drawGraphSVG(nodes, edges, relLabel) {
  const byId = Object.fromEntries(nodes.map(n => [n.id, n]));
  const eSvg = edges.map(([u, v]) => {
    const a = byId[u], b = byId[v];
    if (!a || !b) return "";
    const dx = b.x - a.x, dy = b.y - a.y, d = Math.hypot(dx, dy) || 1;
    const x1 = a.x + (dx/d)*34, y1 = a.y + (dy/d)*34;
    const x2 = b.x - (dx/d)*38, y2 = b.y - (dy/d)*38;
    return `<line x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}" stroke="#64748b" stroke-width="2" marker-end="url(#gArr)"/>`;
  }).join("");

  const nSvg = nodes.map(n => {
    const lines = n.label.split("\n");
    return `<g>
      <circle cx="${n.x}" cy="${n.y}" r="34" fill="#11192c" stroke="${n.col}" stroke-width="2.6"/>
      <text x="${n.x}" y="${lines.length>1?n.y-2:n.y+4}" fill="#f8fafc" font-size="10.5" font-weight="700" text-anchor="middle">${escapeHTML(lines[0])}</text>
      ${lines[1] ? `<text x="${n.x}" y="${n.y+13}" fill="${n.col}" font-size="9.5" text-anchor="middle">${escapeHTML(lines[1])}</text>` : ""}
    </g>`;
  }).join("");

  return `<svg viewBox="0 0 940 385" width="100%" height="385" style="font-family:'JetBrains Mono',monospace;">
    <defs><marker id="gArr" markerWidth="8" markerHeight="8" refX="7" refY="4" orient="auto"><polygon points="0 0, 8 4, 0 8" fill="#a78bfa"/></marker></defs>
    ${eSvg}${nSvg}
  </svg>`;
}

function selectGraphMode(idx, btn) {
  document.querySelectorAll("#graph-query-chips .chip").forEach(c => c.classList.remove("active"));
  if (btn) btn.classList.add("active");
  const m = GRAPH_MODES[idx];
  document.getElementById("cypher-code-box").textContent = `// Neo4j Cypher Query (Index-Free Adjacency — O(1) per hop)\n${m.cypher}`;
  document.getElementById("graph-nosql-svg").innerHTML = m.render();
}

// ---------------------------------------------------------
// CHAPTER 8: INTERACTIVE CAP THEOREM CLUSTER SIMULATOR
// ---------------------------------------------------------
const capState = {
  partitioned: false,
  nodes: [
    { id: "Node A (Hubballi Primary)", cgpa: 8.85, ver: 1, isolated: false },
    { id: "Node B (Bengaluru Replica)", cgpa: 8.85, ver: 1, isolated: false },
    { id: "Node C (Mumbai Replica)", cgpa: 8.85, ver: 1, isolated: false }
  ],
  logs: ["Cluster healthy: All 3 replicas synchronized at student:1001 CGPA = 8.85 (v1)."]
};

function updateCapUI() {
  const mode = document.getElementById("cap-mode-select").value;
  document.getElementById("cap-mode-badge").textContent =
    mode === "CP" ? "Mode: CP (Strong Consistency + Partition Tolerance)" : "Mode: AP (High Availability + Eventual Consistency)";
  document.getElementById("cap-partition-btn").textContent =
    capState.partitioned ? "⚡ Partition ACTIVE (Node C Cut Off)" : "⚡ Trigger Network Partition";

  const maxVer = Math.max(...capState.nodes.map(n => n.ver));
  document.getElementById("cap-nodes-container").innerHTML = capState.nodes.map((n, i) => {
    const stale = n.ver < maxVer;
    const cls = n.isolated ? "partitioned" : (stale ? "stale" : "");
    return `<div class="cap-node ${cls}">
      <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;">
        <strong>${n.id}</strong>
        <span class="badge ${n.isolated ? 'badge-red' : (stale ? 'badge-amber' : 'badge-green')}">${n.isolated ? 'PARTITIONED' : (stale ? 'STALE' : 'ONLINE')}</span>
      </div>
      <div style="font-family:var(--font-mono);font-size:13px;">
        student:1001.cgpa = <strong class="text-cyan">${n.cgpa}</strong><br/>
        Version Vector: <code>v${n.ver}</code>
      </div>
    </div>`;
  }).join("");
  document.getElementById("cap-event-log").textContent = capState.logs.join("\n");
}

function toggleCapPartition() {
  capState.partitioned = !capState.partitioned;
  capState.nodes[2].isolated = capState.partitioned;
  capState.logs.unshift(capState.partitioned
    ? "🔌 NETWORK PARTITION! Fiber link between {Node A, Node B} and {Node C - Mumbai} severed!"
    : "🔗 Network link restored (click 'Heal Partition & Reconcile' to sync versions).");
  updateCapUI();
}

function capWriteNodeA() {
  const mode = document.getElementById("cap-mode-select").value;
  const val = Number(document.getElementById("cap-new-val").value);
  if (capState.partitioned && mode === "CP") {
    capState.logs.unshift(`🚫 [CP MODE] WRITE REJECTED on Node A! Cannot guarantee full quorum / global consistency while Node C is partitioned (Availability sacrificed for Consistency).`);
  } else {
    const nextVer = Math.max(...capState.nodes.map(n => n.ver)) + 1;
    capState.nodes[0].cgpa = val; capState.nodes[0].ver = nextVer;
    capState.nodes[1].cgpa = val; capState.nodes[1].ver = nextVer;
    if (!capState.partitioned) {
      capState.nodes[2].cgpa = val; capState.nodes[2].ver = nextVer;
      capState.logs.unshift(`✅ WRITE COMMITTED across all 3 nodes: student:1001.cgpa = ${val} (v${nextVer}).`);
    } else {
      capState.logs.unshift(`⚠️ [AP MODE] WRITE ACCEPTED on Node A & B (v${nextVer} = ${val}), while partitioned Node C remains STALE at v${capState.nodes[2].ver} (${capState.nodes[2].cgpa})!`);
    }
  }
  updateCapUI();
}

function capReadNodeC() {
  const mode = document.getElementById("cap-mode-select").value;
  const c = capState.nodes[2];
  if (capState.partitioned && mode === "CP") {
    capState.logs.unshift(`🚫 [CP MODE] READ REJECTED by Node C (503 Service Unavailable) — refuses to serve potentially stale data!`);
  } else if (capState.partitioned && mode === "AP") {
    capState.logs.unshift(`📖 [AP MODE] Node C SERVED STALE READ: cgpa = ${c.cgpa} (v${c.ver}) — 100% Available, Consistency temporarily relaxed!`);
  } else {
    capState.logs.unshift(`✅ Node C SERVED CONSISTENT READ: cgpa = ${c.cgpa} (v${c.ver}).`);
  }
  updateCapUI();
}

function capHealPartition() {
  capState.partitioned = false;
  capState.nodes[2].isolated = false;
  const latest = capState.nodes[0];
  capState.nodes.forEach(n => { n.cgpa = latest.cgpa; n.ver = latest.ver; });
  capState.logs.unshift(`🔄 PARTITION HEALED & RECONCILED! Anti-entropy gossip synced Node C → cgpa = ${latest.cgpa} (v${latest.ver}). Eventual Consistency achieved!`);
  updateCapUI();
}

function initCh7Ch8() {
  init2PLScenario();

  const tsoDiv = document.getElementById("tso-preset-chips");
  tsoDiv.innerHTML = TSO_PRESETS.map((p, i) =>
    `<button class="chip ${i===0?'active':''}" onclick="loadTSOPreset(${i}, this)">${p.name}</button>`
  ).join("");
  runTSO();

  runKVLookup();
  runDocumentQuery();

  const casDiv = document.getElementById("cassandra-dept-chips");
  const depts = ["CSE", "ECE", "AIDS", "MECH", "CIVIL", "ROBO", "BIOT", "ARCH"];
  casDiv.innerHTML = depts.map((d, i) =>
    `<button class="chip ${i===0?'active':''}" onclick="renderCassandraPartition('${d}', this)">Partition: ${d}</button>`
  ).join("");
  renderCassandraPartition("CSE", casDiv.children[0]);

  const gDiv = document.getElementById("graph-query-chips");
  gDiv.innerHTML = GRAPH_MODES.map((m, i) =>
    `<button class="chip ${i===0?'active':''}" onclick="selectGraphMode(${i}, this)">${m.name}</button>`
  ).join("");
  selectGraphMode(0, gDiv.children[0]);

  updateCapUI();
}

function loadTSOPreset(i, btn) {
  document.querySelectorAll("#tso-preset-chips .chip").forEach(c => c.classList.remove("active"));
  if (btn) btn.classList.add("active");
  document.getElementById("tso-input").value = TSO_PRESETS[i].s;
  runTSO();
}
