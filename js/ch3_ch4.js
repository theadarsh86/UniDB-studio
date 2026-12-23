/* Chapter 3 (Live SQL Studio, CRUD, Selinger Optimizer) & Chapter 4 (FD/Closure/BCNF Engine & Anomalies) */

const SQL_PRESETS = [
  {
    name: "Top Honors (GROUP BY + HAVING)",
    sql: `SELECT s.usn, s.full_name, d.dept_code, s.cgpa,
       COUNT(e.enrollment_id) AS courses,
       ROUND(AVG(e.classes_attended * 100.0 / e.classes_held), 1) AS avg_att_pct
FROM students s
JOIN departments d ON s.dept_id = d.dept_id
JOIN enrollments e ON s.student_id = e.student_id
GROUP BY s.student_id
HAVING s.cgpa >= 9.0 AND avg_att_pct >= 80
ORDER BY s.cgpa DESC;`
  },
  {
    name: "Attendance Eligibility View (<75%)",
    sql: `SELECT usn, student_name, dept_code, course_code,
       classes_attended || '/' || classes_held AS ratio,
       attendance_pct, eligibility_status, classes_needed_for_75
FROM v_attendance_eligibility
WHERE attendance_pct < 75.0
ORDER BY attendance_pct ASC
LIMIT 30;`
  },
  {
    name: "Correlated Subquery (Above Dept Avg)",
    sql: `SELECT s.usn, s.full_name, d.dept_code, s.cgpa,
       (SELECT ROUND(AVG(s2.cgpa), 2) FROM students s2 WHERE s2.dept_id = s.dept_id) AS dept_avg_cgpa
FROM students s
JOIN departments d ON s.dept_id = d.dept_id
WHERE s.cgpa > (SELECT AVG(s3.cgpa) FROM students s3 WHERE s3.dept_id = s.dept_id)
ORDER BY d.dept_code, s.cgpa DESC
LIMIT 25;`
  },
  {
    name: "Multi-Table 5-Way JOIN",
    sql: `SELECT s.usn, s.full_name AS student, c.course_code, c.title,
       p.full_name AS professor, cl.room_id, e.total_marks, e.grade
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN sections sec ON e.section_id = sec.section_id
JOIN courses c ON sec.course_code = c.course_code
JOIN professors p ON sec.prof_id = p.prof_id
JOIN classrooms cl ON sec.room_id = cl.room_id
WHERE c.course_code = '26ECSC201'
ORDER BY e.total_marks DESC
LIMIT 25;`
  },
  {
    name: "Window Function (Dept Rank)",
    sql: `SELECT dept_code, usn, full_name, cgpa,
       RANK() OVER (PARTITION BY dept_code ORDER BY cgpa DESC) AS dept_rank
FROM students s
JOIN departments d ON s.dept_id = d.dept_id
ORDER BY dept_code, dept_rank
LIMIT 32;`
  },
  {
    name: "BETWEEN & LIKE Pattern Match",
    sql: `SELECT full_name, designation, salary, research_area
FROM professors
WHERE salary BETWEEN 110000 AND 165000
  AND (research_area LIKE '%Data%' OR research_area LIKE '%System%' OR research_area LIKE '%AI%')
ORDER BY salary DESC;`
  },
  {
    name: "Recursive CTE (Course Prereq Chain)",
    sql: `WITH RECURSIVE prereq_chain(course_code, prereq_code, depth) AS (
  SELECT course_code, prereq_code, 1 FROM prerequisites WHERE course_code = '26ECSC401'
  UNION ALL
  SELECT pc.course_code, p.prereq_code, pc.depth + 1
  FROM prereq_chain pc
  JOIN prerequisites p ON pc.prereq_code = p.course_code
)
SELECT pc.depth, pc.prereq_code, c.title, c.recommended_sem
FROM prereq_chain pc
JOIN courses c ON pc.prereq_code = c.course_code
ORDER BY pc.depth;`
  },
  {
    name: "EXISTS / NOT EXISTS (Zero Backlogs)",
    sql: `SELECT s.usn, s.full_name, d.dept_code, s.cgpa
FROM students s
JOIN departments d ON s.dept_id = d.dept_id
WHERE NOT EXISTS (
  SELECT 1 FROM enrollments e WHERE e.student_id = s.student_id AND e.grade = 'F'
)
ORDER BY s.cgpa DESC
LIMIT 20;`
  },
  {
    name: "Department Salary vs Budget Analytics",
    sql: `SELECT * FROM v_department_analytics ORDER BY annual_budget DESC;`
  }
];

function runEditorSQL() {
  const sql = document.getElementById("sql-editor").value.trim();
  const bar = document.getElementById("sql-status-bar");
  const out = document.getElementById("sql-output-container");
  if (!sql) return;
  try {
    const t0 = performance.now();
    const results = AppState.db.exec(sql);
    const dt = (performance.now() - t0).toFixed(2);
    if (results.length) {
      const last = results[results.length - 1];
      AppState.lastQueryResult = last;
      bar.style.color = "var(--emerald)";
      bar.textContent = `✓ Executed in ${dt} ms — ${last.values.length} row(s) returned.`;
      out.innerHTML = renderResultTable(last.columns, last.values, 200);
    } else {
      AppState.lastQueryResult = null;
      const changes = AppState.db.getRowsModified();
      bar.style.color = "var(--cyan)";
      bar.textContent = `✓ Statement executed in ${dt} ms (${changes} row(s) modified).`;
      out.innerHTML = `<div style="padding:14px;color:var(--emerald);">DDL/DML committed to live in-memory SQLite database. Overview KPIs refreshed!</div>`;
      refreshOverviewStats();
      renderCrudTable();
    }
  } catch (err) {
    bar.style.color = "var(--rose)";
    bar.textContent = `✕ SQL Error: ${err.message}`;
    out.innerHTML = `<div class="alert alert-error" style="margin:12px;">${escapeHTML(err.message)}</div>`;
  }
}

function runExplainPlan() {
  const sql = document.getElementById("sql-editor").value.trim().replace(/^EXPLAIN\s+QUERY\s+PLAN\s+/i, "");
  try {
    const res = AppState.db.exec("EXPLAIN QUERY PLAN " + sql);
    document.getElementById("sql-status-bar").style.color = "var(--amber)";
    document.getElementById("sql-status-bar").textContent = "🔍 SQLite Cost-Based Execution Plan (EXPLAIN QUERY PLAN):";
    document.getElementById("sql-output-container").innerHTML = renderResultTable(res[0].columns, res[0].values, 50);
  } catch (err) {
    showToast("Explain error: " + err.message);
  }
}

// CRUD Manager
function handleCrudSubmit(e) {
  e.preventDefault();
  const usn = document.getElementById("crud-usn").value.trim().toUpperCase();
  const name = document.getElementById("crud-name").value.trim();
  const dept = Number(document.getElementById("crud-dept").value);
  const sem = Number(document.getElementById("crud-sem").value);
  const cgpa = Number(document.getElementById("crud-cgpa").value);
  const city = document.getElementById("crud-city").value.trim();
  const fb = document.getElementById("crud-feedback");

  try {
    const maxId = AppState.db.exec("SELECT COALESCE(MAX(student_id), 1000) FROM students")[0].values[0][0];
    const newId = maxId + 1;
    const email = `${usn.toLowerCase()}@unidb.edu.in`;
    const tier = cgpa >= 9.2 ? "Merit Gold" : (cgpa >= 8.5 ? "Merit Silver" : "Standard");
    AppState.db.run(
      `INSERT INTO students VALUES (?, ?, ?, 'M', ?, ?, 2026, ?, ?, ?, 'Day Scholar', ?)`,
      [newId, usn, name, dept, sem, cgpa, email, city, tier]
    );
    AppState.db.run(
      `INSERT INTO fee_accounts VALUES (?, ?, 50000, 15000, 0, 'Active')`,
      [newId, newId]
    );
    fb.innerHTML = `<div class="alert alert-success">✓ Inserted <strong>${escapeHTML(name)}</strong> (${escapeHTML(usn)}) + linked Fee Account (ID ${newId}).</div>`;
    refreshOverviewStats();
    renderCrudTable();
    showToast(`Added student ${usn}!`);
  } catch (err) {
    fb.innerHTML = `<div class="alert alert-error">✕ Insert Rejected: ${escapeHTML(err.message)}</div>`;
  }
}

function handleCrudUpdate() {
  const usn = document.getElementById("crud-usn").value.trim().toUpperCase();
  const cgpa = Number(document.getElementById("crud-cgpa").value);
  const fb = document.getElementById("crud-feedback");
  if (!usn) return showToast("Enter USN to update.");
  try {
    AppState.db.run("UPDATE students SET cgpa = ? WHERE usn = ?", [cgpa, usn]);
    const ch = AppState.db.getRowsModified();
    if (ch > 0) {
      fb.innerHTML = `<div class="alert alert-success">✓ Updated CGPA of <strong>${escapeHTML(usn)}</strong> to <strong>${cgpa}</strong>.</div>`;
      refreshOverviewStats();
      renderCrudTable();
    } else {
      fb.innerHTML = `<div class="alert alert-warn">No student found with USN ${escapeHTML(usn)}.</div>`;
    }
  } catch (err) {
    fb.innerHTML = `<div class="alert alert-error">✕ Update Rejected: ${escapeHTML(err.message)}</div>`;
  }
}

function deleteStudentById(sid, usn) {
  try {
    AppState.db.run("DELETE FROM students WHERE student_id = ?", [sid]);
    refreshOverviewStats();
    renderCrudTable();
    showToast(`Deleted ${usn} (ON DELETE CASCADE cleaned enrollments & fee account)`);
  } catch (err) {
    showToast("Delete error: " + err.message);
  }
}

function renderCrudTable() {
  const q = (document.getElementById("crud-search")?.value || "").trim().toLowerCase();
  const rows = queryObjects(`
    SELECT s.student_id, s.usn, s.full_name, d.dept_code, s.cgpa
    FROM students s JOIN departments d ON s.dept_id = d.dept_id
    ORDER BY s.student_id DESC
  `);
  const filtered = q ? rows.filter(r =>
    r.usn.toLowerCase().includes(q) || r.full_name.toLowerCase().includes(q) || r.dept_code.toLowerCase().includes(q)
  ) : rows;

  document.getElementById("crud-table-body").innerHTML = filtered.slice(0, 60).map(r => `
    <tr>
      <td><code>${escapeHTML(r.usn)}</code></td>
      <td>${escapeHTML(r.full_name)}</td>
      <td><span class="badge badge-violet">${escapeHTML(r.dept_code)}</span></td>
      <td class="text-emerald"><strong>${r.cgpa}</strong></td>
      <td><button class="btn btn-rose btn-sm" style="padding:3px 8px;" onclick="deleteStudentById(${r.student_id}, '${escapeHTML(r.usn)}')">✕</button></td>
    </tr>
  `).join("");
}

// =========================================================
// CHAPTER 3: SELINGER QUERY OPTIMIZER VISUALIZER
// =========================================================
const OPT_SCENARIOS = [
  {
    name: "CSE Students with Grade 'S'",
    sql: "SELECT s.full_name, e.total_marks FROM students s JOIN enrollments e ON s.student_id = e.student_id WHERE s.dept_id = 1 AND e.grade = 'S';",
    compute: () => {
      const nS = AppState.db.exec("SELECT COUNT(*) FROM students")[0].values[0][0];
      const nE = AppState.db.exec("SELECT COUNT(*) FROM enrollments")[0].values[0][0];
      const nS_f = AppState.db.exec("SELECT COUNT(*) FROM students WHERE dept_id = 1")[0].values[0][0];
      const nE_f = AppState.db.exec("SELECT COUNT(*) FROM enrollments WHERE grade = 'S'")[0].values[0][0];
      const finalN = AppState.db.exec("SELECT COUNT(*) FROM students s JOIN enrollments e ON s.student_id=e.student_id WHERE s.dept_id=1 AND e.grade='S'")[0].values[0][0];
      return {
        r1: `STUDENTS (${nS})`, r2: `ENROLLMENTS (${nE})`,
        naiveMid: `× Cartesian (${(nS*nE).toLocaleString()} tuples!)`,
        naiveTop: `π_name,marks (σ_{dept=1 ∧ grade='S'} → ${finalN} rows)`,
        optLeft: `σ_{dept=1}(S) → ${nS_f} rows`,
        optRight: `σ_{grade='S'}(E) → ${nE_f} rows`,
        optJoin: `⋈ Index Nested Loop (${(nS_f * nE_f).toLocaleString()} pairs → ${finalN} rows)`,
        naiveCost: nS * nE,
        optCost: nS_f + nE_f + finalN,
        explain: `Selinger Cost-Based Analysis:\n• Naive Canonical Plan computes STUDENTS × ENROLLMENTS = ${(nS*nE).toLocaleString()} intermediate tuples BEFORE filtering!\n• Heuristic Pushdown pushes σ_{dept_id=1} onto STUDENTS (via idx_students_dept_cgpa → ${nS_f} rows) and σ_{grade='S'} onto ENROLLMENTS (via idx_enrollments_grade → ${nE_f} rows).\n• Intermediate tuple reduction: ${((1 - (nS_f+nE_f)/(nS*nE))*100).toFixed(2)}% fewer tuple evaluations!`
      };
    }
  },
  {
    name: "DBMS (26ECSC201) Profs & Rooms",
    sql: "SELECT c.title, p.full_name, sec.room_id FROM courses c JOIN sections sec ON c.course_code = sec.course_code JOIN professors p ON sec.prof_id = p.prof_id WHERE c.course_code = '26ECSC201';",
    compute: () => {
      const nC = AppState.db.exec("SELECT COUNT(*) FROM courses")[0].values[0][0];
      const nSec = AppState.db.exec("SELECT COUNT(*) FROM sections")[0].values[0][0];
      const nSec_f = AppState.db.exec("SELECT COUNT(*) FROM sections WHERE course_code='26ECSC201'")[0].values[0][0];
      return {
        r1: `COURSES (${nC})`, r2: `SECTIONS (${nSec})`,
        naiveMid: `× Cartesian (${(nC*nSec).toLocaleString()} tuples)`,
        naiveTop: `π_title,room (σ_{code='26ECSC201'} → ${nSec_f} rows)`,
        optLeft: `PK Seek(C) → 1 row`,
        optRight: `σ_{code='26ECSC201'}(Sec) → ${nSec_f} rows`,
        optJoin: `⋈ PK/FK Hash Join → ${nSec_f} rows`,
        naiveCost: nC * nSec,
        optCost: 1 + nSec_f,
        explain: `Selinger Join-Order Selection:\n• Selecting on Primary Key course_code='26ECSC201' has selectivity 1/${nC} = ${(1/nC).toFixed(4)}.\n• Selinger Dynamic Programming places the most selective table (COURSES, 1 row) as the outer relation first, shrinking the 3-way join cost by >99.8%.`
      };
    }
  }
];

function renderOptimizerScenario(idx, btn) {
  document.querySelectorAll("#opt-scenario-chips .chip").forEach(c => c.classList.remove("active"));
  if (btn) btn.classList.add("active");
  const sc = OPT_SCENARIOS[idx];
  const d = sc.compute();

  document.getElementById("opt-naive-cost").textContent = `${d.naiveCost.toLocaleString()} Tuple Ops`;
  document.getElementById("opt-best-cost").textContent = `${d.optCost.toLocaleString()} Tuple Ops`;

  document.getElementById("opt-naive-svg").innerHTML = `
  <svg viewBox="0 0 460 230" width="100%" height="230" style="font-family:'JetBrains Mono',monospace;">
    <line x1="230" y1="54" x2="230" y2="95" stroke="#fb7185" stroke-width="2"/>
    <line x1="230" y1="135" x2="115" y2="175" stroke="#fb7185" stroke-width="2"/>
    <line x1="230" y1="135" x2="345" y2="175" stroke="#fb7185" stroke-width="2"/>
    <rect x="45" y="16" width="370" height="38" rx="8" fill="#2d1322" stroke="#fb7185" stroke-width="1.8"/>
    <text x="230" y="39" fill="#fecdd3" font-size="11" text-anchor="middle">${escapeHTML(d.naiveTop)}</text>
    <rect x="95" y="95" width="270" height="40" rx="8" fill="#4c1125" stroke="#f43f5e" stroke-width="2"/>
    <text x="230" y="119" fill="#fff" font-size="11.5" font-weight="700" text-anchor="middle">${escapeHTML(d.naiveMid)}</text>
    <rect x="35" y="175" width="160" height="36" rx="8" fill="#172038" stroke="#64748b"/>
    <text x="115" y="197" fill="#cbd5e1" font-size="11" text-anchor="middle">${escapeHTML(d.r1)}</text>
    <rect x="265" y="175" width="160" height="36" rx="8" fill="#172038" stroke="#64748b"/>
    <text x="345" y="197" fill="#cbd5e1" font-size="11" text-anchor="middle">${escapeHTML(d.r2)}</text>
  </svg>`;

  document.getElementById("opt-best-svg").innerHTML = `
  <svg viewBox="0 0 460 230" width="100%" height="230" style="font-family:'JetBrains Mono',monospace;">
    <line x1="230" y1="54" x2="115" y2="100" stroke="#34d399" stroke-width="2"/>
    <line x1="230" y1="54" x2="345" y2="100" stroke="#34d399" stroke-width="2"/>
    <line x1="115" y1="138" x2="115" y2="175" stroke="#38bdf8" stroke-width="2"/>
    <line x1="345" y1="138" x2="345" y2="175" stroke="#38bdf8" stroke-width="2"/>
    <rect x="35" y="16" width="390" height="38" rx="8" fill="#0d2f27" stroke="#34d399" stroke-width="2"/>
    <text x="230" y="39" fill="#a7f3d0" font-size="11" font-weight="700" text-anchor="middle">${escapeHTML(d.optJoin)}</text>
    <rect x="20" y="100" width="190" height="38" rx="8" fill="#10293d" stroke="#38bdf8" stroke-width="1.8"/>
    <text x="115" y="123" fill="#bae6fd" font-size="10.5" text-anchor="middle">${escapeHTML(d.optLeft)}</text>
    <rect x="250" y="100" width="190" height="38" rx="8" fill="#10293d" stroke="#38bdf8" stroke-width="1.8"/>
    <text x="345" y="123" fill="#bae6fd" font-size="10.5" text-anchor="middle">${escapeHTML(d.optRight)}</text>
    <rect x="35" y="175" width="160" height="36" rx="8" fill="#172038" stroke="#64748b"/>
    <text x="115" y="197" fill="#cbd5e1" font-size="11" text-anchor="middle">${escapeHTML(d.r1)}</text>
    <rect x="265" y="175" width="160" height="36" rx="8" fill="#172038" stroke="#64748b"/>
    <text x="345" y="197" fill="#cbd5e1" font-size="11" text-anchor="middle">${escapeHTML(d.r2)}</text>
  </svg>`;

  const plan = queryObjects("EXPLAIN QUERY PLAN " + sc.sql);
  document.getElementById("opt-analysis-box").textContent =
    `SQL:\n${sc.sql}\n\n${d.explain}\n\nLive SQLite EXPLAIN QUERY PLAN:\n` +
    plan.map(p => `  ↳ [id:${p.id}] ${p.detail}`).join("\n");
}

// =========================================================
// CHAPTER 4: ALGORITHMIC FD, CLOSURE, MINIMAL COVER & BCNF SOLVER
// =========================================================

const FD_PRESETS = [
  { name: "Syllabus ISA-2 / ESA: R(A..H)", attrs: "A,B,C,D,E,F,G,H", deps: "B,C -> A,D; E -> F,H; F -> G,H", x: "B,C,E" },
  { name: "University Enrollment Schema", attrs: "SID,SName,Dept,DeptHead,CID,CTitle,Prof,Grade", deps: "SID -> SName,Dept; Dept -> DeptHead; CID -> CTitle,Prof; SID,CID -> Grade", x: "SID,CID" },
  { name: "Syllabus Q15: StudentCourse", attrs: "StudentID,CourseID,Instructor,Grade", deps: "StudentID,CourseID -> Grade; CourseID -> Instructor", x: "StudentID,CourseID" },
  { name: "Syllabus Q10: R(A..J) 2NF/3NF", attrs: "A,B,C,D,E,F,G,H,I,J", deps: "A,B -> C; A -> D,E; B -> F; F -> G,H; D -> I,J", x: "A,B" },
  { name: "Syllabus Q7: R(A,B,C,D,E)", attrs: "A,B,C,D,E", deps: "A,B -> C; B -> D; C -> E", x: "A,B" }
];

function parseFDInput(attrsStr, depsStr) {
  const attrs = [...new Set(attrsStr.split(",").map(s => s.trim()).filter(Boolean))];
  const fds = [];
  depsStr.split(";").map(s => s.trim()).filter(Boolean).forEach(part => {
    const segs = part.split(/->|→/);
    if (segs.length !== 2) return;
    const lhs = [...new Set(segs[0].split(",").map(s => s.trim()).filter(Boolean))];
    const rhs = [...new Set(segs[1].split(",").map(s => s.trim()).filter(Boolean))];
    if (lhs.length && rhs.length) fds.push({ lhs, rhs });
  });
  return { attrs, fds };
}

function computeClosure(attrSet, fds) {
  const cl = new Set(attrSet);
  let changed = true;
  while (changed) {
    changed = false;
    for (const fd of fds) {
      if (fd.lhs.every(a => cl.has(a))) {
        for (const b of fd.rhs) {
          if (!cl.has(b)) { cl.add(b); changed = true; }
        }
      }
    }
  }
  return [...cl];
}

function findCandidateKeys(attrs, fds) {
  const rhsAll = new Set();
  const lhsAll = new Set();
  fds.forEach(fd => {
    fd.lhs.forEach(a => lhsAll.add(a));
    fd.rhs.forEach(b => rhsAll.add(b));
  });
  // Essential: attributes never on RHS must be in every candidate key
  const essential = attrs.filter(a => !rhsAll.has(a));
  const middle = attrs.filter(a => rhsAll.has(a) && lhsAll.has(a));

  const keys = [];
  const isSuper = set => computeClosure(set, fds).length === attrs.length;

  if (isSuper(essential)) return [essential];

  // BFS by size over middle attributes (capped safely for huge schemas)
  const maxMiddle = middle.slice(0, 10);
  const queue = [essential];
  const visited = new Set([essential.slice().sort().join(",")]);

  while (queue.length && keys.length < 12) {
    const curr = queue.shift();
    if (keys.some(k => k.every(a => curr.includes(a)))) continue;
    if (isSuper(curr)) {
      keys.push(curr);
      continue;
    }
    for (const m of maxMiddle) {
      if (!curr.includes(m)) {
        const next = [...curr, m].sort();
        const sig = next.join(",");
        if (!visited.has(sig)) {
          visited.add(sig);
          queue.push(next);
        }
      }
    }
  }
  return keys.length ? keys : [attrs];
}

function computeMinimalCover(fds) {
  // 1. Singleton RHS
  let canon = [];
  fds.forEach(fd => fd.rhs.forEach(b => {
    if (!fd.lhs.includes(b)) canon.push({ lhs: [...fd.lhs].sort(), rhs: [b] });
  }));
  // 2. Remove extraneous LHS attributes
  canon = canon.map(fd => {
    let lhs = [...fd.lhs];
    if (lhs.length > 1) {
      for (const a of [...lhs]) {
        const reduced = lhs.filter(x => x !== a);
        if (computeClosure(reduced, canon).includes(fd.rhs[0])) {
          lhs = reduced;
        }
      }
    }
    return { lhs, rhs: fd.rhs };
  });
  // Deduplicate
  const seen = new Set();
  canon = canon.filter(fd => {
    const k = fd.lhs.join(",") + "->" + fd.rhs[0];
    if (seen.has(k)) return false;
    seen.add(k); return true;
  });
  // 3. Remove redundant FDs
  const result = [...canon];
  for (let i = result.length - 1; i >= 0; i--) {
    const without = result.filter((_, idx) => idx !== i);
    if (computeClosure(result[i].lhs, without).includes(result[i].rhs[0])) {
      result.splice(i, 1);
    }
  }
  return result;
}

function decomposeBCNF(attrs, fds) {
  // Project FDs onto sub-relation R_sub using closure
  function findViolation(subAttrs) {
    const subSet = new Set(subAttrs);
    // Check subsets derived from original FDs' LHS contained in subAttrs
    for (const fd of fds) {
      if (fd.lhs.every(a => subSet.has(a))) {
        const cl = computeClosure(fd.lhs, fds).filter(a => subSet.has(a));
        const nonTrivial = cl.filter(a => !fd.lhs.includes(a));
        if (nonTrivial.length > 0 && cl.length < subAttrs.length) {
          return { lhs: fd.lhs, closureInSub: cl };
        }
      }
    }
    return null;
  }

  let relations = [attrs];
  const steps = [];
  let guard = 0;
  while (guard++ < 15) {
    let split = false;
    for (let i = 0; i < relations.length; i++) {
      const rel = relations[i];
      const v = findViolation(rel);
      if (v) {
        const r1 = v.closureInSub;
        const r2 = [...new Set([...v.lhs, ...rel.filter(a => !v.closureInSub.includes(a))])];
        steps.push(`Violation in R(${rel.join(", ")}): {${v.lhs.join(",")}} → {${v.closureInSub.filter(x => !v.lhs.includes(x)).join(",")}} is NOT a superkey.\n  ↳ Split into R1(${r1.join(", ")}) and R2(${r2.join(", ")})`);
        relations.splice(i, 1, r1, r2);
        split = true;
        break;
      }
    }
    if (!split) break;
  }
  return { relations, steps };
}

function runFDSolver() {
  const { attrs, fds } = parseFDInput(
    document.getElementById("fd-attrs").value,
    document.getElementById("fd-deps").value
  );
  const xInput = document.getElementById("fd-closure-input").value.split(",").map(s => s.trim()).filter(Boolean);
  const xClosure = xInput.length ? computeClosure(xInput, fds) : [];
  const keys = findCandidateKeys(attrs, fds);
  const primeAttrs = new Set(keys.flat());
  const minCover = computeMinimalCover(fds);

  // Normal form diagnosis
  const partialViol = [], transViol = [], bcnfViol = [];
  const isSuperkey = lhs => keys.some(k => k.every(a => lhs.includes(a)));

  minCover.forEach(fd => {
    const b = fd.rhs[0];
    const superL = isSuperkey(fd.lhs);
    if (!superL) {
      bcnfViol.push(`${fd.lhs.join(",")} → ${b}`);
      if (!primeAttrs.has(b)) {
        const isProperSubsetOfKey = keys.some(k => fd.lhs.length < k.length && fd.lhs.every(a => k.includes(a)));
        if (isProperSubsetOfKey) partialViol.push(`${fd.lhs.join(",")} → ${b}`);
        else transViol.push(`${fd.lhs.join(",")} → ${b}`);
      }
    }
  });

  let highestNF = "BCNF (Boyce-Codd Normal Form)";
  let nfBadge = "badge-green";
  if (partialViol.length) { highestNF = "1NF (Violates 2NF — Partial Dependency)"; nfBadge = "badge-red"; }
  else if (transViol.length) { highestNF = "2NF (Violates 3NF — Transitive Dependency)"; nfBadge = "badge-amber"; }
  else if (bcnfViol.length) { highestNF = "3NF (Violates BCNF — Non-Superkey Determinant)"; nfBadge = "badge-cyan"; }

  const bcnf = decomposeBCNF(attrs, fds);

  document.getElementById("fd-results-grid").innerHTML = `
    <div class="grid-2" style="margin-bottom:14px;">
      <div class="console-box">
<strong>1. ATTRIBUTE CLOSURE &amp; KEYS</strong>
• Requested Closure {${escapeHTML(xInput.join(", "))}}⁺ = { ${escapeHTML(xClosure.join(", "))} } ${xClosure.length === attrs.length ? "  ✅ (SUPERKEY!)" : ""}
• Candidate Key(s): ${keys.map(k => `{ ${escapeHTML(k.join(", "))} }`).join(" , ")}
• Prime Attributes: { ${escapeHTML([...primeAttrs].join(", "))} }
• Non-Prime Attrs : { ${escapeHTML(attrs.filter(a => !primeAttrs.has(a)).join(", ")) || "None"} }

<strong>2. MINIMAL (CANONICAL) COVER Fc</strong>
${minCover.map(fd => `  • ${escapeHTML(fd.lhs.join(", "))} → ${escapeHTML(fd.rhs[0])}`).join("\n")}
      </div>

      <div class="console-box">
<strong>3. NORMAL FORM DIAGNOSIS</strong>
Highest Normal Form: <span class="badge ${nfBadge}">${highestNF}</span>

• 2NF Partial Violations   : ${partialViol.length ? escapeHTML(partialViol.join(" ; ")) : "None ✓"}
• 3NF Transitive Violations: ${transViol.length ? escapeHTML(transViol.join(" ; ")) : "None ✓"}
• BCNF Violations          : ${bcnfViol.length ? escapeHTML(bcnfViol.join(" ; ")) : "None ✓"}
      </div>
    </div>

    <div class="console-box">
<strong>4. LOSSLESS BCNF DECOMPOSITION TRACE</strong>
${bcnf.steps.length ? bcnf.steps.map((s, i) => `Step ${i+1}: ${escapeHTML(s)}`).join("\n\n") : "✅ Already in BCNF! No decomposition needed."}

<strong>FINAL BCNF RELATIONS (${bcnf.relations.length} Tables):</strong>
${bcnf.relations.map((r, i) => `  R${i+1}( ${escapeHTML(r.join(", "))} )`).join("\n")}
    </div>
  `;
}

function showAnomaly(kind, btn) {
  document.querySelectorAll("#ch4-anomalies .chip").forEach(c => c.classList.remove("active"));
  if (btn) btn.classList.add("active");
  const map = {
    insert: `<div class="alert alert-error"><strong>Insertion Anomaly (Unnormalized UNI_FLAT Table):</strong> Suppose we want to add a brand-new <em>Quantum Computing</em> department before any student enrolls in it. In a flat table where <code>student_id</code> is part of the PK, we CANNOT insert the department without inventing a fake NULL student! <strong>BCNF Fix:</strong> Separate <code>departments</code> table stores departments independently.</div>`,
    update: `<div class="alert alert-warn"><strong>Update Anomaly:</strong> Suppose CSE moves from <em>Tech Park Block A</em> to <em>AI Tower Z</em>. In a flat unnormalized table with 160 students × 3 enrollments = 480 rows, you would have to update 120+ duplicated rows—missing even one creates contradictory campus addresses! <strong>BCNF Fix:</strong> Update 1 single row in <code>departments</code>.</div>`,
    delete: `<div class="alert alert-error"><strong>Deletion Anomaly:</strong> If the last student enrolled in <em>Parametric Architecture</em> drops the course, deleting their enrollment row accidentally erases the entire course record, credit count, and professor assignment! <strong>BCNF Fix:</strong> Deleting from <code>enrollments</code> leaves <code>courses</code> and <code>professors</code> intact.</div>`,
    spurious: `<div class="alert alert-info"><strong>Spurious Tuples (Lossy Join):</strong> Decomposing a table on a non-key attribute (violating the Lossless Join property <code>(R1 ∩ R2) → R1</code> or <code>(R1 ∩ R2) → R2</code>) creates phantom false rows when re-joined via Natural Join (⋈). Our BCNF solver above guarantees lossless-join splits at every step!</div>`
  };
  document.getElementById("anomaly-demo-output").innerHTML = map[kind];
}

function initCh3Ch4() {
  // SQL Presets
  const pDiv = document.getElementById("sql-preset-chips");
  pDiv.innerHTML = SQL_PRESETS.map((p, i) =>
    `<button class="chip ${i===0?'active':''}" onclick="loadSQLPreset(${i}, this)">${p.name}</button>`
  ).join("");
  runEditorSQL();

  document.getElementById("sql-editor").addEventListener("keydown", e => {
    if ((e.ctrlKey || e.metaKey) && e.key === "Enter") {
      e.preventDefault();
      runEditorSQL();
    }
  });

  renderCrudTable();

  // Optimizer scenarios
  const optDiv = document.getElementById("opt-scenario-chips");
  optDiv.innerHTML = OPT_SCENARIOS.map((s, i) =>
    `<button class="chip ${i===0?'active':''}" onclick="renderOptimizerScenario(${i}, this)">${s.name}</button>`
  ).join("");
  renderOptimizerScenario(0, optDiv.children[0]);

  // FD Presets
  const fdDiv = document.getElementById("fd-preset-chips");
  fdDiv.innerHTML = FD_PRESETS.map((p, i) =>
    `<button class="chip ${i===0?'active':''}" onclick="loadFDPreset(${i}, this)">${p.name}</button>`
  ).join("");
  runFDSolver();
  showAnomaly("insert", document.querySelector("#ch4-anomalies .chip"));
}

function loadSQLPreset(idx, btn) {
  document.querySelectorAll("#sql-preset-chips .chip").forEach(c => c.classList.remove("active"));
  if (btn) btn.classList.add("active");
  document.getElementById("sql-editor").value = SQL_PRESETS[idx].sql;
  runEditorSQL();
}

function loadFDPreset(idx, btn) {
  document.querySelectorAll("#fd-preset-chips .chip").forEach(c => c.classList.remove("active"));
  if (btn) btn.classList.add("active");
  const p = FD_PRESETS[idx];
  document.getElementById("fd-attrs").value = p.attrs;
  document.getElementById("fd-deps").value = p.deps;
  document.getElementById("fd-closure-input").value = p.x;
  runFDSolver();
}
