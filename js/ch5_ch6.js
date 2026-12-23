/* Chapter 5 (Animated B+ Tree, Hashing & Index Benchmark) & Chapter 6 (ACID Transfer, State Machine & Serializability) */

// ---------------------------------------------------------
// B+ TREE ENGINE (Order 4 => max 3 keys per node)
// ---------------------------------------------------------
class BPlusNode {
  constructor(leaf = false) {
    this.leaf = leaf;
    this.keys = [];
    this.children = [];
    this.next = null;
  }
}

class BPlusTree {
  constructor(order = 4) {
    this.order = order; // max keys = order - 1 = 3
    this.root = new BPlusNode(true);
    this.keyCount = 0;
  }

  insert(key) {
    const k = Number(key);
    if (this.searchPath(k).found) return { inserted: false, msg: `Key ${k} already exists in B+ Tree.` };
    const split = this._insertRec(this.root, k);
    if (split) {
      const newRoot = new BPlusNode(false);
      newRoot.keys = [split.mid];
      newRoot.children = [this.root, split.right];
      this.root = newRoot;
    }
    this.keyCount++;
    return { inserted: true, msg: `Inserted key ${k}. Tree height = ${this.height()}, total keys = ${this.keyCount}.` };
  }

  _insertRec(node, key) {
    if (node.leaf) {
      let idx = node.keys.findIndex(x => x > key);
      if (idx === -1) node.keys.push(key);
      else node.keys.splice(idx, 0, key);

      if (node.keys.length >= this.order) {
        const midIdx = Math.ceil(this.order / 2);
        const right = new BPlusNode(true);
        right.keys = node.keys.splice(midIdx);
        right.next = node.next;
        node.next = right;
        return { mid: right.keys[0], right };
      }
      return null;
    } else {
      let i = 0;
      while (i < node.keys.length && key >= node.keys[i]) i++;
      const split = this._insertRec(node.children[i], key);
      if (split) {
        node.keys.splice(i, 0, split.mid);
        node.children.splice(i + 1, 0, split.right);
        if (node.keys.length >= this.order) {
          const midIdx = Math.floor(this.order / 2);
          const upKey = node.keys[midIdx];
          const right = new BPlusNode(false);
          right.keys = node.keys.splice(midIdx + 1);
          node.keys.pop(); // remove upKey
          right.children = node.children.splice(midIdx + 1);
          return { mid: upKey, right };
        }
      }
      return null;
    }
  }

  height() {
    let h = 1, cur = this.root;
    while (!cur.leaf && cur.children.length) { cur = cur.children[0]; h++; }
    return h;
  }

  searchPath(key) {
    const visited = new Set();
    let cur = this.root;
    const hops = [];
    while (cur) {
      visited.add(cur);
      hops.push(`[${cur.keys.join(", ")}]`);
      if (cur.leaf) {
        return { found: cur.keys.includes(key), visited, hops, leaf: cur };
      }
      let i = 0;
      while (i < cur.keys.length && key >= cur.keys[i]) i++;
      cur = cur.children[i];
    }
    return { found: false, visited, hops, leaf: null };
  }

  rangeScan(lo, hi) {
    const sp = this.searchPath(lo);
    const visited = new Set(sp.visited);
    const matches = [];
    let leaf = sp.leaf;
    let leafHops = 0;
    while (leaf) {
      visited.add(leaf);
      leafHops++;
      for (const k of leaf.keys) {
        if (k >= lo && k <= hi) matches.push(k);
        if (k > hi) return { matches, visited, hops: sp.hops, leafHops };
      }
      leaf = leaf.next;
    }
    return { matches, visited, hops: sp.hops, leafHops };
  }
}

let btree = new BPlusTree(4);

function renderBPlusTree(highlightSet = new Set(), rangeMatches = new Set()) {
  // BFS levels
  const levels = [];
  let q = [btree.root];
  while (q.length) {
    levels.push(q);
    const next = [];
    q.forEach(n => { if (!n.leaf) next.push(...n.children); });
    q = next;
  }

  const width = Math.max(820, levels[levels.length - 1].length * 145);
  const height = Math.max(290, levels.length * 105 + 40);
  const pos = new Map();

  levels.forEach((lvl, li) => {
    const step = width / (lvl.length + 1);
    lvl.forEach((node, ni) => {
      pos.set(node, { x: step * (ni + 1), y: 52 + li * 100 });
    });
  });

  let edges = "";
  let leafLinks = "";
  let nodesSvg = "";

  levels.forEach((lvl, li) => {
    lvl.forEach((node, ni) => {
      const p = pos.get(node);
      if (!node.leaf) {
        node.children.forEach(ch => {
          const cp = pos.get(ch);
          const hot = highlightSet.has(node) && highlightSet.has(ch);
          edges += `<line x1="${p.x}" y1="${p.y + 18}" x2="${cp.x}" y2="${cp.y - 18}" stroke="${hot ? '#38bdf8' : '#475569'}" stroke-width="${hot ? 2.8 : 1.6}"/>`;
        });
      } else if (node.next && pos.has(node.next)) {
        const np = pos.get(node.next);
        leafLinks += `<line x1="${p.x + 56}" y1="${p.y}" x2="${np.x - 56}" y2="${np.y}" stroke="#34d399" stroke-width="2" stroke-dasharray="4 3" marker-end="url(#arrowGreen)"/>`;
      }

      const wBox = Math.max(88, node.keys.length * 36 + 16);
      const isHot = highlightSet.has(node);
      const strokeCol = isHot ? "#38bdf8" : (node.leaf ? "#34d399" : "#8b5cf6");
      const fillCol = isHot ? "#132944" : (node.leaf ? "#0e2226" : "#1a1735");
      nodesSvg += `<g>
        <rect x="${p.x - wBox/2}" y="${p.y - 18}" width="${wBox}" height="36" rx="8" fill="${fillCol}" stroke="${strokeCol}" stroke-width="${isHot ? 2.6 : 1.8}"/>
        <text x="${p.x}" y="${p.y + 5}" fill="#f8fafc" font-size="11.5" font-weight="700" text-anchor="middle">${node.keys.length ? node.keys.join(" | ") : "EMPTY"}</text>
        <text x="${p.x}" y="${p.y - 24}" fill="#64748b" font-size="9" text-anchor="middle">${node.leaf ? "LEAF" : "INTERNAL"}</text>
      </g>`;
    });
  });

  document.getElementById("btree-svg-container").innerHTML = `
  <svg viewBox="0 0 ${width} ${height}" width="100%" height="${height}" style="font-family:'JetBrains Mono',monospace;">
    <defs>
      <marker id="arrowGreen" markerWidth="7" markerHeight="7" refX="6" refY="3.5" orient="auto">
        <polygon points="0 0, 7 3.5, 0 7" fill="#34d399"/>
      </marker>
    </defs>
    ${edges}
    ${leafLinks}
    ${nodesSvg}
  </svg>`;

  document.getElementById("btree-metrics-badge").textContent =
    `Order 4 • Height: ${btree.height()} • Indexed Keys: ${btree.keyCount} • Max Disk Hops: ${btree.height()}`;
}

function btreeInsertUI() {
  const k = Number(document.getElementById("btree-key-input").value);
  if (Number.isNaN(k)) return;
  const r = btree.insert(k);
  const sp = btree.searchPath(k);
  renderBPlusTree(sp.visited);
  document.getElementById("btree-log").textContent = `${r.msg}\nSearch path to ${k}: ${sp.hops.join(" → ")}`;
  document.getElementById("btree-key-input").value = k + Math.floor(Math.random() * 9 + 3);
}

function btreeSearchUI() {
  const k = Number(document.getElementById("btree-key-input").value);
  const sp = btree.searchPath(k);
  renderBPlusTree(sp.visited);
  document.getElementById("btree-log").textContent =
    `B+ Tree Search(${k}): ${sp.found ? "✅ FOUND" : "❌ NOT FOUND"}\n` +
    `Disk Page Hops : ${sp.hops.length} (${sp.hops.join(" → ")})\n` +
    `Vs Linear Scan : Would inspect up to ${btree.keyCount} records!`;
}

function btreeRangeUI() {
  const lo = Number(document.getElementById("btree-range-lo").value);
  const hi = Number(document.getElementById("btree-range-hi").value);
  const r = btree.rangeScan(lo, hi);
  renderBPlusTree(r.visited, new Set(r.matches));
  document.getElementById("btree-log").textContent =
    `B+ Tree Leaf-Linked Range Scan [${lo}, ${hi}]:\n` +
    `• Root-to-leaf descent: ${r.hops.join(" → ")}\n` +
    `• Sequential leaf sibling hops: ${r.leafHops} (green dashed pointers — NO re-traversing tree!)\n` +
    `• Matched Student IDs (${r.matches.length}): [ ${r.matches.join(", ")} ]`;
}

function btreeLoadSample() {
  btree = new BPlusTree(4);
  const sample = [1005, 1012, 1018, 1025, 1031, 1037, 1044, 1050, 1058, 1063, 1071, 1079, 1085, 1092, 1099, 1015, 1040, 1068];
  sample.forEach(k => btree.insert(k));
  renderBPlusTree();
  document.getElementById("btree-log").textContent =
    `Loaded 18 Student ID keys into Order-4 B+ Tree.\nTry Search(1044) or Leaf Range Scan [1010, 1055] to see why B+ Trees dominate relational databases!`;
}

function btreeClear() {
  btree = new BPlusTree(4);
  renderBPlusTree();
  document.getElementById("btree-log").textContent = "B+ Tree cleared.";
}

// ---------------------------------------------------------
// HASHING & COLLISION RESOLUTION SIMULATOR
// ---------------------------------------------------------
let hashKeysHistory = [];
let hashTable = [];

function hashClear() {
  hashKeysHistory = [];
  hashResetAndRebuild();
}

function hashResetAndRebuild() {
  const M = Number(document.getElementById("hash-size").value);
  const method = document.getElementById("hash-method").value;
  hashTable = Array.from({ length: M }, () => method === "chaining" ? [] : null);
  const logs = [];
  let collisions = 0;

  hashKeysHistory.forEach(k => {
    const res = insertIntoHashTable(k, M, method);
    collisions += res.collisions;
    logs.push(res.trace);
  });
  renderHashGrid(M, method, -1, []);
  const filled = method === "chaining"
    ? hashKeysHistory.length
    : hashTable.filter(x => x !== null).length;
  document.getElementById("hash-load-badge").textContent =
    `Load Factor α = ${(filled / M).toFixed(2)} • Collisions: ${collisions}`;
  document.getElementById("hash-trace-log").textContent =
    logs.length ? logs.join("\n") : `Hash table initialized (M=${M}, method=${method}). Insert keys or click "Insert 8 Colliding Keys".`;
}

function insertIntoHashTable(k, M, method) {
  const h1 = k % M;
  if (method === "chaining") {
    const coll = hashTable[h1].length > 0 ? 1 : 0;
    hashTable[h1].push(k);
    return {
      placed: h1, probes: [h1], collisions: coll,
      trace: `Key ${k}: h(${k}) = ${k} mod ${M} = ${h1} ${coll ? "→ COLLISION! Appended to chain." : "→ Placed in empty bucket."}`
    };
  }
  const probes = [];
  let collisions = 0;
  const h2 = 7 - (k % 7);
  for (let i = 0; i < M; i++) {
    let idx;
    if (method === "linear") idx = (h1 + i) % M;
    else if (method === "quadratic") idx = (h1 + i * i) % M;
    else idx = (h1 + i * h2) % M;

    probes.push(idx);
    if (hashTable[idx] === null) {
      hashTable[idx] = k;
      return {
        placed: idx, probes, collisions,
        trace: `Key ${k}: h1=${h1}${method==="double"?`, h2=${h2}`:""} | Probes: [${probes.join(" → ")}] → Placed at slot ${idx} (${collisions} collision(s))`
      };
    }
    collisions++;
  }
  return { placed: -1, probes, collisions, trace: `Key ${k}: TABLE FULL! Overflow after probing [${probes.join(" → ")}]` };
}

function renderHashGrid(M, method, highlightSlot = -1, collisionSlots = []) {
  const container = document.getElementById("hash-grid-container");
  container.innerHTML = hashTable.map((val, i) => {
    const cls = i === highlightSlot ? "highlight" : (collisionSlots.includes(i) ? "collision" : "");
    let body = `<span style="color:var(--text-dim);font-size:11px;">[ empty ]</span>`;
    if (method === "chaining") {
      body = val.length ? val.map(k => `<span class="hash-key-pill">${k}</span>`).join(" → ") : body;
    } else if (val !== null) {
      body = `<span class="hash-key-pill">${val}</span>`;
    }
    return `<div class="hash-bucket ${cls}"><div class="hash-idx">Bucket [${i}]</div><div>${body}</div></div>`;
  }).join("");
}

function hashInsertUI() {
  const k = Number(document.getElementById("hash-key-input").value);
  if (Number.isNaN(k)) return;
  const M = Number(document.getElementById("hash-size").value);
  const method = document.getElementById("hash-method").value;
  hashKeysHistory.push(k);
  const res = insertIntoHashTable(k, M, method);
  renderHashGrid(M, method, res.placed, res.probes.slice(0, -1));
  const filled = hashKeysHistory.length;
  document.getElementById("hash-load-badge").textContent = `Load Factor α = ${(filled / M).toFixed(2)}`;
  const log = document.getElementById("hash-trace-log");
  log.textContent = (log.textContent.startsWith("Hash table initialized") ? "" : log.textContent + "\n") + res.trace;
  document.getElementById("hash-key-input").value = k + M; // Next key intentionally collides!
}

function hashDemoBatch() {
  const M = Number(document.getElementById("hash-size").value);
  hashKeysHistory = [1001, 1001 + M, 1001 + 2*M, 1005, 1005 + M, 1008, 1012, 1001 + 3*M];
  hashResetAndRebuild();
}

// Live SQLite Index Benchmark
function runIndexBenchmark() {
  const tests = [
    {
      title: "1. Primary Key Lookup (`student_id = 1045`)",
      sql: "SELECT * FROM students WHERE student_id = 1045",
      type: "Primary B-Tree Index (INTEGER PRIMARY KEY)"
    },
    {
      title: "2. Composite Secondary Index (`dept_id = 1 AND cgpa >= 9.0`)",
      sql: "SELECT usn, full_name, cgpa FROM students WHERE dept_id = 1 AND cgpa >= 9.0",
      type: "Secondary Composite Index (`idx_students_dept_cgpa`)"
    },
    {
      title: "3. Secondary Index (`grade = 'S'` on 480 Enrollments)",
      sql: "SELECT student_id, total_marks, grade FROM enrollments WHERE grade = 'S'",
      type: "Secondary Non-Clustered Index (`idx_enrollments_grade`)"
    },
    {
      title: "4. Unindexed Column Filter (`residence_type = 'Hosteller'`)",
      sql: "SELECT usn, full_name FROM students WHERE residence_type = 'Hosteller'",
      type: "Full Table Scan (No Index on `residence_type`)"
    }
  ];

  let html = "";
  tests.forEach(t => {
    const plan = queryObjects("EXPLAIN QUERY PLAN " + t.sql).map(r => r.detail).join(" | ");
    const t0 = performance.now();
    let count = 0;
    for (let i = 0; i < 40; i++) {
      const r = AppState.db.exec(t.sql);
      count = r.length ? r[0].values.length : 0;
    }
    const avgMs = ((performance.now() - t0) / 40).toFixed(3);
    const isScan = plan.includes("SCAN");
    html += `<div class="alert ${isScan ? 'alert-warn' : 'alert-success'}">
      <strong>${t.title}</strong> — <span class="badge ${isScan ? 'badge-amber' : 'badge-green'}">${isScan ? 'TABLE SCAN' : 'INDEX SEARCH'}</span><br/>
      <code>SQLite Planner:</code> <code>${escapeHTML(plan)}</code><br/>
      <span style="font-size:12px;">Matched ${count} rows • Avg execution (40 runs): <strong>${avgMs} ms</strong> • Index Type: ${t.type}</span>
    </div>`;
  });
  document.getElementById("index-bench-output").innerHTML = html;
}

// ---------------------------------------------------------
// CHAPTER 6: LIVE SQLITE ACID TRANSACTION & STATE MACHINE
// ---------------------------------------------------------
function renderTxStateSVG(activeState) {
  const states = [
    { id: "ACTIVE", x: 75, y: 88, col: "#38bdf8" },
    { id: "PARTIALLY\nCOMMITTED", x: 225, y: 45, col: "#fbbf24" },
    { id: "COMMITTED", x: 385, y: 45, col: "#34d399" },
    { id: "FAILED", x: 225, y: 132, col: "#fb7185" },
    { id: "ABORTED", x: 385, y: 132, col: "#f43f5e" }
  ];
  const svg = `<svg viewBox="0 0 470 175" width="100%" height="175" style="font-family:'JetBrains Mono',monospace;">
    <g stroke="#64748b" stroke-width="1.8" fill="none">
      <line x1="125" y1="76" x2="170" y2="54"/>
      <line x1="280" y1="45" x2="330" y2="45"/>
      <line x1="125" y1="100" x2="170" y2="124"/>
      <line x1="225" y1="68" x2="225" y2="108"/>
      <line x1="280" y1="132" x2="330" y2="132"/>
    </g>
    ${states.map(s => {
      const cleanId = s.id.replace("\n", " ");
      const on = activeState === cleanId;
      return `<g>
        <rect x="${s.x - 54}" y="${s.y - 22}" width="108" height="44" rx="10"
              fill="${on ? '#1e293b' : '#0b1120'}" stroke="${on ? s.col : '#334155'}" stroke-width="${on ? 3 : 1.5}"/>
        <text x="${s.x}" y="${s.y + 4}" fill="${on ? s.col : '#94a3b8'}" font-size="9.5" font-weight="700" text-anchor="middle">${cleanId}</text>
      </g>`;
    }).join("")}
  </svg>`;
  document.getElementById("tx-state-svg").innerHTML = svg;
  document.getElementById("tx-state-badge").textContent = activeState;
}

function renderAcidAccounts() {
  const f = Number(document.getElementById("acid-from").value);
  const t = Number(document.getElementById("acid-to").value);
  const rows = queryObjects(`
    SELECT fa.student_id, s.full_name, fa.wallet_balance, fa.tuition_due
    FROM fee_accounts fa JOIN students s ON fa.student_id = s.student_id
    WHERE fa.student_id IN (?, ?)
  `, [f, t]);
  const total = rows.reduce((a, r) => a + Number(r.wallet_balance), 0);
  document.getElementById("acid-accounts-view").innerHTML = `
    <div class="table-scroll"><table class="data-table">
      <thead><tr><th>Student ID</th><th>Name</th><th>Wallet Balance (₹)</th><th>Tuition Due</th></tr></thead>
      <tbody>${rows.map(r => `<tr><td>${r.student_id}</td><td>${escapeHTML(r.full_name)}</td><td class="text-emerald"><strong>₹${r.wallet_balance.toLocaleString()}</strong></td><td>₹${r.tuition_due.toLocaleString()}</td></tr>`).join("")}</tbody>
    </table></div>
    <div style="margin-top:8px;font-size:12.5px;color:var(--cyan);">Consistency Invariant (Sum of Both Wallets): <strong>₹${total.toLocaleString()}</strong></div>
  `;
}

function runAcidTransfer() {
  const fromId = Number(document.getElementById("acid-from").value);
  const toId = Number(document.getElementById("acid-to").value);
  const amt = Number(document.getElementById("acid-amt").value);
  const mode = document.getElementById("acid-mode").value;
  const wal = [];
  const stamp = () => new Date().toLocaleTimeString();

  try {
    wal.push(`[${stamp()}] BEGIN TRANSACTION;   -- State: ACTIVE`);
    AppState.db.run("BEGIN TRANSACTION;");

    const actualAmt = mode === "constraint" ? 9999999 : amt;
    wal.push(`[${stamp()}] UPDATE fee_accounts SET wallet_balance = wallet_balance - ${actualAmt} WHERE student_id = ${fromId};`);
    AppState.db.run("UPDATE fee_accounts SET wallet_balance = wallet_balance - ? WHERE student_id = ?", [actualAmt, fromId]);

    if (mode === "crash") {
      throw new Error("SIMULATED POWER FAILURE AFTER DEBIT BEFORE CREDIT!");
    }

    wal.push(`[${stamp()}] UPDATE fee_accounts SET wallet_balance = wallet_balance + ${actualAmt} WHERE student_id = ${toId};`);
    AppState.db.run("UPDATE fee_accounts SET wallet_balance = wallet_balance + ? WHERE student_id = ?", [actualAmt, toId]);

    wal.push(`[${stamp()}] COMMIT;              -- State: PARTIALLY COMMITTED → COMMITTED (Durable!)`);
    AppState.db.run("COMMIT;");
    renderTxStateSVG("COMMITTED");
    showToast("ACID Transaction COMMITTED!");
  } catch (err) {
    wal.push(`[${stamp()}] ✕ ERROR: ${err.message}`);
    wal.push(`[${stamp()}] ROLLBACK;            -- State: FAILED → ABORTED (Atomicity preserved!)`);
    try { AppState.db.run("ROLLBACK;"); } catch (e) {}
    renderTxStateSVG("ABORTED");
    showToast("Transaction ROLLED BACK — zero money lost!");
  }
  document.getElementById("acid-wal-log").textContent = wal.join("\n");
  renderAcidAccounts();
}

// ---------------------------------------------------------
// CHAPTER 6: PRECEDENCE GRAPH, SERIALIZABILITY & RECOVERABILITY
// ---------------------------------------------------------
const SCHEDULE_PRESETS = [
  { name: "Syllabus Ch6 S1 (Serializable)", s: "r1(x); r2(z); r1(z); r3(x); r3(y); w1(x); c1; w3(y); c3; r2(y); w2(z); w2(y); c2" },
  { name: "Syllabus Ch6 S2 (Non-Serializable Cycle)", s: "r1(x); r2(z); r3(x); r1(z); r2(y); r3(y); w1(x); w2(z); w3(y); w2(y); c1; c2; c3" },
  { name: "Non-Recoverable Dirty Read", s: "r1(A); w1(A); r2(A); w2(B); c2; a1" },
  { name: "Recoverable but Cascading", s: "r1(A); w1(A); r2(A); w2(B); c1; c2" },
  { name: "Strict & Conflict Serializable", s: "r1(A); w1(A); c1; r2(A); w2(A); c2" }
];

function parseSchedule(str) {
  const tokens = str.split(/[;,\s]+/).map(x => x.trim().toLowerCase()).filter(Boolean);
  const ops = [];
  tokens.forEach((tok, idx) => {
    const rw = tok.match(/^([rw])(\d+)\(([^)]+)\)$/);
    if (rw) {
      ops.push({ idx, type: rw[1], tx: "T" + rw[2], item: rw[3].toUpperCase(), raw: tok });
      return;
    }
    const ca = tok.match(/^([ca])(\d+)$/);
    if (ca) {
      ops.push({ idx, type: ca[1], tx: "T" + ca[2], item: null, raw: tok });
    }
  });
  return ops;
}

function analyzeScheduleUI() {
  const raw = document.getElementById("schedule-input").value;
  const ops = parseSchedule(raw);
  const txs = [...new Set(ops.map(o => o.tx))].sort();

  const edges = [];
  const adj = {};
  txs.forEach(t => adj[t] = new Set());

  // Conflict detection (different tx, same item, at least one write)
  for (let i = 0; i < ops.length; i++) {
    const a = ops[i];
    if (a.type !== "r" && a.type !== "w") continue;
    for (let j = i + 1; j < ops.length; j++) {
      const b = ops[j];
      if (b.type !== "r" && b.type !== "w") continue;
      if (a.tx !== b.tx && a.item === b.item && (a.type === "w" || b.type === "w")) {
        const kind = (a.type === "w" && b.type === "r") ? "WR" : (a.type === "r" && b.type === "w" ? "RW" : "WW");
        adj[a.tx].add(b.tx);
        edges.push({ from: a.tx, to: b.tx, label: `${kind}(${a.item})`, detail: `${a.raw} → ${b.raw}` });
      }
    }
  }

  // Kahn's Topological Sort for cycle detection
  const indeg = {};
  txs.forEach(t => indeg[t] = 0);
  txs.forEach(u => adj[u].forEach(v => indeg[v]++));
  const queue = txs.filter(t => indeg[t] === 0);
  const order = [];
  while (queue.length) {
    const u = queue.shift();
    order.push(u);
    adj[u].forEach(v => {
      indeg[v]--;
      if (indeg[v] === 0) queue.push(v);
    });
  }
  const serializable = order.length === txs.length;

  // Recoverability / Cascadeless / Strict check
  const commitIdx = {};
  const abortIdx = {};
  ops.forEach(o => {
    if (o.type === "c") commitIdx[o.tx] = o.idx;
    if (o.type === "a") abortIdx[o.tx] = o.idx;
  });

  let recoverable = true, cascadeless = true, strict = true;
  const recNotes = [];
  for (let i = 0; i < ops.length; i++) {
    const a = ops[i];
    if (a.type !== "w") continue;
    const endA = commitIdx[a.tx] ?? abortIdx[a.tx] ?? Infinity;
    for (let j = i + 1; j < ops.length; j++) {
      const b = ops[j];
      if (b.tx === a.tx || b.item !== a.item) continue;
      if (b.type === "r" || b.type === "w") {
        if (j < endA) {
          strict = false;
          if (b.type === "r") {
            cascadeless = false;
            recNotes.push(`Dirty Read: ${b.tx} reads ${a.item} written by uncommitted ${a.tx} (${a.raw} before ${b.raw})`);
            const commitB = commitIdx[b.tx];
            const commitA = commitIdx[a.tx];
            if (commitB !== undefined && (commitA === undefined || commitB < commitA)) {
              recoverable = false;
              recNotes.push(`IRRECOVERABLE: ${b.tx} commits before ${a.tx} commits/aborts!`);
            }
          } else {
            recNotes.push(`Not Strict: ${b.tx} overwrites ${a.item} before ${a.tx} commits/aborts.`);
          }
        }
      }
    }
  }

  let recClass = "STRICT (also Cascadeless & Recoverable)";
  if (!recoverable) recClass = "NON-RECOVERABLE (Unsafe!)";
  else if (!cascadeless) recClass = "RECOVERABLE (but Cascading Rollbacks possible)";
  else if (!strict) recClass = "CASCADELESS / ACA (but NOT Strict)";

  // Draw SVG Precedence Graph
  const cx = 210, cy = 135, rad = 82;
  const coords = {};
  txs.forEach((t, i) => {
    const ang = (i / Math.max(1, txs.length)) * Math.PI * 2 - Math.PI / 2;
    coords[t] = { x: cx + rad * Math.cos(ang), y: cy + rad * Math.sin(ang) };
  });

  const uniquePairs = new Map();
  edges.forEach(e => {
    const key = `${e.from}->${e.to}`;
    if (!uniquePairs.has(key)) uniquePairs.set(key, []);
    uniquePairs.get(key).push(e.label);
  });

  let edgeSvg = "";
  uniquePairs.forEach((labels, key) => {
    const [u, v] = key.split("->");
    const p1 = coords[u], p2 = coords[v];
    const hasRev = uniquePairs.has(`${v}->${u}`);
    const dx = p2.x - p1.x, dy = p2.y - p1.y;
    const dist = Math.hypot(dx, dy) || 1;
    const ux = dx / dist, uy = dy / dist;
    const sx = p1.x + ux * 26, sy = p1.y + uy * 26;
    const ex = p2.x - ux * 28, ey = p2.y - uy * 28;
    const mx = (sx + ex) / 2 + (hasRev ? -uy * 22 : 0);
    const my = (sy + ey) / 2 + (hasRev ? ux * 22 : 0);
    const col = !serializable ? "#fb7185" : "#38bdf8";
    edgeSvg += `<path d="M ${sx} ${sy} Q ${mx} ${my} ${ex} ${ey}" fill="none" stroke="${col}" stroke-width="2.2" marker-end="url(#pgArrow)"/>`;
    edgeSvg += `<text x="${mx}" y="${my - 5}" fill="#fde68a" font-size="9.5" text-anchor="middle">${labels.slice(0,2).join(",")}</text>`;
  });

  const nodeSvg = txs.map(t => `
    <circle cx="${coords[t].x}" cy="${coords[t].y}" r="24" fill="#172038" stroke="${serializable ? '#34d399' : '#fb7185'}" stroke-width="2.5"/>
    <text x="${coords[t].x}" y="${coords[t].y + 5}" fill="#fff" font-size="13" font-weight="700" text-anchor="middle">${t}</text>
  `).join("");

  document.getElementById("precedence-svg-container").innerHTML = `
  <svg viewBox="0 0 420 275" width="100%" height="275" style="font-family:'JetBrains Mono',monospace;">
    <defs>
      <marker id="pgArrow" markerWidth="8" markerHeight="8" refX="7" refY="4" orient="auto">
        <polygon points="0 0, 8 4, 0 8" fill="${serializable ? '#38bdf8' : '#fb7185'}"/>
      </marker>
    </defs>
    ${edgeSvg}${nodeSvg}
  </svg>`;

  document.getElementById("serializability-report").textContent =
    `CONFLICT SERIALIZABILITY:\n` +
    (serializable
      ? `✅ CONFLICT SERIALIZABLE (Acyclic Precedence Graph)\nEquivalent Serial Order: ${order.join(" → ")}`
      : `❌ NOT CONFLICT SERIALIZABLE (Cycle detected in Precedence Graph!)`) +
    `\n\nRECOVERABILITY CLASS:\n• ${recClass}\n` +
    (recNotes.length ? recNotes.map(n => `  ↳ ${n}`).join("\n") : "  ↳ No uncommitted reads or overwrites.") +
    `\n\nCONFLICTING PAIRS (${edges.length}):\n` +
    (edges.length ? edges.slice(0, 12).map(e => `  • ${e.from} → ${e.to} [${e.label}] via ${e.detail}`).join("\n") : "  None.");
}

function initCh5Ch6() {
  btreeLoadSample();
  hashDemoBatch();
  runIndexBenchmark();
  renderTxStateSVG("ACTIVE");
  renderAcidAccounts();
  document.getElementById("acid-wal-log").textContent = "Click 'Execute SQLite Transaction' to run a real BEGIN → COMMIT/ROLLBACK sequence on fee_accounts.";

  const sDiv = document.getElementById("schedule-preset-chips");
  sDiv.innerHTML = SCHEDULE_PRESETS.map((p, i) =>
    `<button class="chip ${i===0?'active':''}" onclick="loadSchedulePreset(${i}, this)">${p.name}</button>`
  ).join("");
  analyzeScheduleUI();
}

function loadSchedulePreset(i, btn) {
  document.querySelectorAll("#schedule-preset-chips .chip").forEach(c => c.classList.remove("active"));
  if (btn) btn.classList.add("active");
  document.getElementById("schedule-input").value = SCHEDULE_PRESETS[i].s;
  analyzeScheduleUI();
}
