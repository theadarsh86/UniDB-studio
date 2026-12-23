/* Chapter 1 (ER Model, 3-Schema) & Chapter 2 (Relational Mapping, Relational Algebra, Integrity Lab) */

const ER_NODES = {
  DEPARTMENT: {
    type: "Strong Entity", table: "departments", pk: "dept_id (PK), dept_code (Candidate Key)",
    attrs: "dept_id [PK], dept_code [UNIQUE], dept_name, building, annual_budget, established_year",
    constraints: "1:N with STUDENT (Offers), 1:N with PROFESSOR (Employs), 1:N with COURSE (Administers).",
    notes: "Primary organizational unit. Normalizing department info here eliminates update anomalies when a building or budget changes."
  },
  STUDENT: {
    type: "Strong Entity", table: "students", pk: "student_id (PK), usn (Candidate Key), email (Candidate Key)",
    attrs: "student_id [PK], usn [UNIQUE], full_name (Composite: First+Last), gender, semester, cgpa (Derived from Grades), city, scholarship_tier",
    constraints: "Total participation in BELONGS_TO (every student must belong to exactly 1 department). 1:1 with FEE_ACCOUNT.",
    notes: "Stores 160 student records across 8 departments with composite secondary index (dept_id, cgpa DESC)."
  },
  PROFESSOR: {
    type: "Strong Entity", table: "professors", pk: "prof_id (PK), email (Candidate Key)",
    attrs: "prof_id [PK], full_name, designation, salary (CHECK >= 40000), hire_year, research_area (Multivalued in conceptual ER)",
    constraints: "N:1 to DEPARTMENT; 1:N teaches SECTION.",
    notes: "Salary is restricted from Student External Views via Three-Schema security abstraction."
  },
  COURSE: {
    type: "Strong Entity", table: "courses", pk: "course_code (PK)",
    attrs: "course_code [PK], title, credits (1–5), recommended_sem (1–8)",
    constraints: "Recursive M:N relationship REQUIRES (prerequisites table) forms a Directed Acyclic Graph (DAG). Identifying owner of weak entity SECTION.",
    notes: "Includes 26ECSC201 Database Management System plus 47 other realistic engineering & architecture courses."
  },
  SECTION: {
    type: "Weak Entity (Identifying Owner: COURSE)", table: "sections", pk: "Partial Key: (section_letter, term) + Owner PK: course_code → Surrogate PK section_id",
    attrs: "section_id [PK], section_letter, term, time_slot, max_capacity, course_code [FK], prof_id [FK], room_id [FK]",
    constraints: "Double rectangle in Elmasri-Navathe notation: a section cannot exist without a parent COURSE. Scheduled in CLASSROOM (N:1).",
    notes: "Demonstrates weak entity mapping (Step 2 of ER-to-Relational algorithm) and UNIQUE(course_code, section_letter, term)."
  },
  CLASSROOM: {
    type: "Strong Entity", table: "classrooms", pk: "room_id (PK)",
    attrs: "room_id [PK], building, room_number, capacity (CHECK > 0), room_type",
    constraints: "1:N hosts SECTION.",
    notes: "20 campus halls & specialized labs (DBMS Lab, OS Lab, GPU Lab, VLSI Lab)."
  },
  FEE_ACCOUNT: {
    type: "Strong Entity (1:1 Total Participation)", table: "fee_accounts", pk: "account_id (PK), student_id (UNIQUE FK)",
    attrs: "account_id [PK], student_id [UNIQUE FK], wallet_balance (>=0), tuition_due (>=0), scholarship_credit, account_status",
    constraints: "1:1 relationship HAS_ACCOUNT with STUDENT (ON DELETE CASCADE).",
    notes: "Used in Chapter 6 live SQLite ACID Transaction & Rollback demonstrations."
  },
  ENROLLS_IN: {
    type: "M:N Relationship with Descriptive Attributes", table: "enrollments", pk: "enrollment_id (PK) + UNIQUE(student_id, section_id)",
    attrs: "classes_held, classes_attended, isa1, isa2, tw_sl, esa, total_marks, grade, grade_points, status",
    constraints: "M:N between STUDENT and SECTION mapped to junction table `enrollments` (480 rows). Protected by CHECK & BEFORE INSERT Trigger.",
    notes: "Derived attribute `attendance_pct` & `eligibility_status` are computed dynamically via SQL View `v_attendance_eligibility` instead of storing redundant derived columns!"
  },
  REQUIRES: {
    type: "Recursive M:N Relationship", table: "prerequisites", pk: "(course_code, prereq_code)",
    attrs: "course_code [FK → courses], prereq_code [FK → courses] with CHECK(course_code <> prereq_code)",
    constraints: "Links courses to their prerequisite courses (e.g., 26ECSC201 requires 26ECSC101 Data Structures & 26ECSC102 DMS).",
    notes: "Also powers our Chapter 8 Neo4j Graph Database traversal!"
  }
};

function renderERDiagram() {
  const svg = `
  <svg viewBox="0 0 1040 475" width="100%" height="475" xmlns="http://www.w3.org/2000/svg" style="font-family:'JetBrains Mono',monospace;">
    <defs>
      <filter id="glow" x="-20%" y="-20%" width="140%" height="140%">
        <feGaussianBlur stdDeviation="3" result="blur"/>
        <feComposite in="SourceGraphic" in2="blur" operator="over"/>
      </filter>
    </defs>

    <!-- Relationship Lines -->
    <g stroke="#64748b" stroke-width="2" fill="none">
      <!-- Dept - Prof -->
      <line x1="175" y1="95" x2="315" y2="95"/>
      <line x1="405" y1="95" x2="520" y2="95"/>
      <!-- Dept - Student (Total participation double line on Student side) -->
      <line x1="105" y1="130" x2="105" y2="215"/>
      <line x1="102" y1="275" x2="102" y2="345" stroke="#38bdf8" stroke-width="2"/>
      <line x1="108" y1="275" x2="108" y2="345" stroke="#38bdf8" stroke-width="2"/>
      <!-- Dept - Course -->
      <line x1="175" y1="120" x2="295" y2="210"/>
      <line x1="365" y1="225" x2="465" y2="225"/>
      <!-- Course - Section (Identifying double line) -->
      <line x1="595" y1="225" x2="670" y2="225"/>
      <line x1="760" y1="222" x2="845" y2="222" stroke="#fbbf24" stroke-width="2"/>
      <line x1="760" y1="228" x2="845" y2="228" stroke="#fbbf24" stroke-width="2"/>
      <!-- Prof - Section -->
      <line x1="640" y1="95" x2="770" y2="95"/>
      <line x1="850" y1="95" x2="915" y2="95"/>
      <line x1="915" y1="95" x2="915" y2="190"/>
      <!-- Section - Classroom -->
      <line x1="915" y1="265" x2="915" y2="315"/>
      <line x1="915" y1="365" x2="915" y2="398"/>
      <!-- Student - Enrolls - Section -->
      <line x1="185" y1="380" x2="455" y2="380"/>
      <line x1="575" y1="380" x2="780" y2="380"/>
      <line x1="780" y1="380" x2="780" y2="250"/>
      <line x1="780" y1="250" x2="845" y2="250"/>
      <!-- Student - Fee Account -->
      <line x1="185" y1="402" x2="295" y2="432"/>
      <line x1="365" y1="432" x2="455" y2="432"/>
      <!-- Course recursive Prereq -->
      <path d="M 505 190 L 505 152 L 560 152 L 560 190" stroke="#a78bfa" stroke-dasharray="4 3"/>
    </g>

    <!-- Cardinality Labels -->
    <g fill="#38bdf8" font-size="11" font-weight="700">
      <text x="190" y="88">1</text><text x="498" y="88">N</text>
      <text x="115" y="160">1</text><text x="115" y="330">N</text>
      <text x="195" y="155">1</text><text x="442" y="218">N</text>
      <text x="615" y="218">1</text><text x="822" y="216" fill="#fbbf24">N</text>
      <text x="665" y="88">1</text><text x="922" y="165">N</text>
      <text x="210" y="373">M</text><text x="810" y="246">N</text>
      <text x="925" y="295">N</text><text x="925" y="390">1</text>
      <text x="200" y="425">1</text><text x="430" y="425">1</text>
    </g>

    <!-- STRONG ENTITIES -->
    <g class="er-clickable" onclick="inspectERNode('DEPARTMENT')">
      <rect x="35" y="60" width="140" height="70" rx="8" fill="#172038" stroke="#8b5cf6" stroke-width="2.5"/>
      <text x="105" y="92" fill="#fff" font-size="13" font-weight="700" text-anchor="middle">DEPARTMENT</text>
      <text x="105" y="112" fill="#a78bfa" font-size="10" text-anchor="middle" text-decoration="underline">dept_id (PK)</text>
    </g>

    <g class="er-clickable" onclick="inspectERNode('PROFESSOR')">
      <rect x="520" y="60" width="135" height="70" rx="8" fill="#172038" stroke="#8b5cf6" stroke-width="2.5"/>
      <text x="587" y="92" fill="#fff" font-size="13" font-weight="700" text-anchor="middle">PROFESSOR</text>
      <text x="587" y="112" fill="#a78bfa" font-size="10" text-anchor="middle" text-decoration="underline">prof_id (PK)</text>
    </g>

    <g class="er-clickable" onclick="inspectERNode('COURSE')">
      <rect x="465" y="190" width="130" height="70" rx="8" fill="#172038" stroke="#8b5cf6" stroke-width="2.5"/>
      <text x="530" y="222" fill="#fff" font-size="13" font-weight="700" text-anchor="middle">COURSE</text>
      <text x="530" y="242" fill="#a78bfa" font-size="10" text-anchor="middle" text-decoration="underline">course_code</text>
    </g>

    <!-- WEAK ENTITY (Double Rectangle) -->
    <g class="er-clickable" onclick="inspectERNode('SECTION')">
      <rect x="845" y="190" width="145" height="75" rx="8" fill="#1f1d36" stroke="#fbbf24" stroke-width="2.2"/>
      <rect x="851" y="196" width="133" height="63" rx="5" fill="none" stroke="#fbbf24" stroke-width="1.5"/>
      <text x="917" y="225" fill="#fde68a" font-size="13" font-weight="700" text-anchor="middle">SECTION</text>
      <text x="917" y="244" fill="#fbbf24" font-size="9.5" text-anchor="middle" stroke-dasharray="2">sec_letter, term</text>
    </g>

    <g class="er-clickable" onclick="inspectERNode('STUDENT')">
      <rect x="30" y="345" width="155" height="70" rx="8" fill="#172038" stroke="#38bdf8" stroke-width="2.5"/>
      <text x="107" y="377" fill="#fff" font-size="13" font-weight="700" text-anchor="middle">STUDENT</text>
      <text x="107" y="397" fill="#38bdf8" font-size="10" text-anchor="middle" text-decoration="underline">student_id • usn</text>
    </g>

    <g class="er-clickable" onclick="inspectERNode('CLASSROOM')">
      <rect x="848" y="398" width="138" height="58" rx="8" fill="#172038" stroke="#34d399" stroke-width="2.2"/>
      <text x="917" y="424" fill="#fff" font-size="12.5" font-weight="700" text-anchor="middle">CLASSROOM</text>
      <text x="917" y="442" fill="#34d399" font-size="10" text-anchor="middle" text-decoration="underline">room_id (PK)</text>
    </g>

    <g class="er-clickable" onclick="inspectERNode('FEE_ACCOUNT')">
      <rect x="455" y="410" width="150" height="48" rx="8" fill="#172038" stroke="#34d399" stroke-width="2.2"/>
      <text x="530" y="432" fill="#fff" font-size="12" font-weight="700" text-anchor="middle">FEE_ACCOUNT</text>
      <text x="530" y="447" fill="#34d399" font-size="9.5" text-anchor="middle">wallet • tuition</text>
    </g>

    <!-- RELATIONSHIPS (Diamonds) -->
    <g class="er-clickable" onclick="inspectERNode('DEPARTMENT')">
      <polygon points="360,68 408,95 360,122 312,95" fill="#0f172a" stroke="#38bdf8" stroke-width="1.8"/>
      <text x="360" y="99" fill="#e2e8f0" font-size="10" text-anchor="middle">EMPLOYS</text>
    </g>
    <g class="er-clickable" onclick="inspectERNode('STUDENT')">
      <polygon points="105,215 152,245 105,275 58,245" fill="#0f172a" stroke="#38bdf8" stroke-width="1.8"/>
      <text x="105" y="249" fill="#e2e8f0" font-size="9.5" text-anchor="middle">BELONGS</text>
    </g>
    <g class="er-clickable" onclick="inspectERNode('COURSE')">
      <polygon points="325,198 370,225 325,252 280,225" fill="#0f172a" stroke="#38bdf8" stroke-width="1.8"/>
      <text x="325" y="229" fill="#e2e8f0" font-size="10" text-anchor="middle">OFFERS</text>
    </g>
    <!-- Identifying Relationship (Double Diamond) -->
    <g class="er-clickable" onclick="inspectERNode('SECTION')">
      <polygon points="715,194 766,225 715,256 664,225" fill="#0f172a" stroke="#fbbf24" stroke-width="2"/>
      <polygon points="715,200 758,225 715,250 672,225" fill="none" stroke="#fbbf24" stroke-width="1.2"/>
      <text x="715" y="229" fill="#fde68a" font-size="9.5" text-anchor="middle">HAS_SEC</text>
    </g>
    <g class="er-clickable" onclick="inspectERNode('PROFESSOR')">
      <polygon points="810,70 855,95 810,120 765,95" fill="#0f172a" stroke="#38bdf8" stroke-width="1.8"/>
      <text x="810" y="99" fill="#e2e8f0" font-size="10" text-anchor="middle">TEACHES</text>
    </g>
    <g class="er-clickable" onclick="inspectERNode('CLASSROOM')">
      <polygon points="915,315 960,340 915,365 870,340" fill="#0f172a" stroke="#34d399" stroke-width="1.8"/>
      <text x="915" y="344" fill="#e2e8f0" font-size="9.5" text-anchor="middle">HELD_IN</text>
    </g>
    <g class="er-clickable" onclick="inspectERNode('ENROLLS_IN')">
      <polygon points="515,346 580,380 515,414 450,380" fill="#1e1b4b" stroke="#c084fc" stroke-width="2.2"/>
      <text x="515" y="378" fill="#f5d0fe" font-size="10.5" font-weight="700" text-anchor="middle">ENROLLS</text>
      <text x="515" y="392" fill="#c4b5fd" font-size="8.5" text-anchor="middle">marks, att%</text>
    </g>
    <g class="er-clickable" onclick="inspectERNode('FEE_ACCOUNT')">
      <polygon points="330,412 368,432 330,452 292,432" fill="#0f172a" stroke="#34d399" stroke-width="1.6"/>
      <text x="330" y="436" fill="#a7f3d0" font-size="9" text-anchor="middle">HAS_ACC</text>
    </g>
    <g class="er-clickable" onclick="inspectERNode('REQUIRES')">
      <polygon points="532,126 575,150 532,174 489,150" fill="#0f172a" stroke="#a78bfa" stroke-width="1.8"/>
      <text x="532" y="154" fill="#ddd6fe" font-size="9" text-anchor="middle">PREREQ</text>
    </g>

    <!-- Derived Attribute Oval Example -->
    <line x1="30" y1="362" x2="10" y2="305" stroke="#94a3b8" stroke-dasharray="3 3"/>
    <ellipse cx="48" cy="295" rx="44" ry="16" fill="#0b1120" stroke="#34d399" stroke-width="1.5" stroke-dasharray="4 3"/>
    <text x="48" y="299" fill="#34d399" font-size="9" text-anchor="middle">att_pct (Derived)</text>
  </svg>`;
  document.getElementById("er-svg-container").innerHTML = svg;
}

function inspectERNode(key) {
  const info = ER_NODES[key];
  if (!info) return;
  let liveCount = 0;
  try {
    liveCount = AppState.db.exec(`SELECT COUNT(*) FROM ${info.table}`)[0].values[0][0];
  } catch (e) {}

  document.getElementById("er-inspector-title").textContent = `${key} → Table: \`${info.table}\` (${liveCount} Live Rows)`;
  document.getElementById("er-inspector-badge").textContent = info.type;
  document.getElementById("er-inspector-body").innerHTML = `
    <div style="display:grid;gap:8px;font-size:13px;">
      <div><strong class="text-violet">Keys:</strong> <code>${escapeHTML(info.pk)}</code></div>
      <div><strong class="text-cyan">Attributes:</strong> ${escapeHTML(info.attrs)}</div>
      <div><strong class="text-amber">Structural Constraints:</strong> ${escapeHTML(info.constraints)}</div>
      <div><strong class="text-emerald">Design Note:</strong> ${escapeHTML(info.notes)}</div>
    </div>
  `;
}

// Three-Schema Explorer
function selectSchemaLayer(level, el) {
  document.querySelectorAll(".schema-layer").forEach(x => x.classList.remove("active"));
  if (el) el.classList.add("active");
  const title = document.getElementById("schema-detail-title");
  const out = document.getElementById("schema-detail-output");

  if (level === "external") {
    title.textContent = "External Schema — Live View `v_attendance_eligibility` (Top 5 Rows)";
    const rows = queryObjects("SELECT usn, student_name, course_code, attendance_pct, eligibility_status, classes_needed_for_75 FROM v_attendance_eligibility WHERE attendance_pct < 78 LIMIT 5");
    out.textContent = "-- Student/Exam Coordinator External View (hides salaries, budgets, internal IDs)\n" +
      "SELECT usn, student_name, course_code, attendance_pct, eligibility_status, classes_needed_for_75\nFROM v_attendance_eligibility LIMIT 5;\n\n" +
      JSON.stringify(rows, null, 2);
  } else if (level === "conceptual") {
    title.textContent = "Conceptual Schema — Live `sqlite_master` Table Definitions";
    const rows = queryObjects("SELECT name, sql FROM sqlite_master WHERE type='table' AND name IN ('students','enrollments','sections')");
    out.textContent = rows.map(r => `-- TABLE: ${r.name}\n${r.sql};`).join("\n\n");
  } else {
    title.textContent = "Internal Schema — Physical Indexes & SQLite Page Storage";
    const idxs = queryObjects("SELECT name, tbl_name, sql FROM sqlite_master WHERE type='index' AND sql IS NOT NULL");
    const pageCnt = AppState.db.exec("PRAGMA page_count")[0].values[0][0];
    const pageSz = AppState.db.exec("PRAGMA page_size")[0].values[0][0];
    out.textContent = `Physical Page Size : ${pageSz} bytes\nAllocated Pages    : ${pageCnt} pages (${((pageCnt*pageSz)/1024).toFixed(1)} KB total)\nB-Tree Storage     : SQLite B-Tree Pages for Tables + Secondary Indexes\n\nActive Secondary Indexes:\n` +
      idxs.map(i => `• ${i.name} ON ${i.tbl_name}\n  ${i.sql};`).join("\n\n");
  }
}

function demoDataIndependence(kind) {
  const title = document.getElementById("schema-detail-title");
  const out = document.getElementById("schema-detail-output");
  if (kind === "physical") {
    title.textContent = "Physical Data Independence Test (Live Engine)";
    const p1 = queryObjects("EXPLAIN QUERY PLAN SELECT * FROM students WHERE city='Hubballi'");
    out.textContent = "✅ PHYSICAL DATA INDEPENDENCE:\n" +
      "We can add, drop, or rebuild physical storage indexes (e.g., idx_students_city) or change page sizes without modifying ANY conceptual table or external view query!\n\n" +
      "Current Query Plan for `SELECT * FROM students WHERE city='Hubballi'`:\n" +
      JSON.stringify(p1, null, 2);
  } else {
    title.textContent = "Logical Data Independence Test (Why It Is Harder)";
    out.textContent = "✅ LOGICAL DATA INDEPENDENCE (Harder to Achieve):\n" +
      "Adding a new column (e.g., `students.github_url`) or splitting a conceptual table does NOT break External Views like `v_honors_roll` or `v_attendance_eligibility` because the View Mapping translates external queries onto the updated conceptual schema.\n\n" +
      "Why harder? Applications heavily depend on the logical structure (attribute names, keys, joins), whereas physical storage structures are completely invisible to SQL.";
  }
}

// =========================================================
// CHAPTER 2: RELATIONAL ALGEBRA, 7-STEP MAPPING & INTEGRITY
// =========================================================

const RA_PRESETS = [
  {
    label: "σ Selection",
    ra: "σ_{dept_id = 1 ∧ cgpa ≥ 9.2} (STUDENTS)",
    explain: "Unary Selection (σ) filters horizontal tuples satisfying a predicate.",
    sql: "SELECT student_id, usn, full_name, semester, cgpa FROM students WHERE dept_id = 1 AND cgpa >= 9.2 ORDER BY cgpa DESC;"
  },
  {
    label: "π Projection",
    ra: "π_{dept_code, dept_name, building} (DEPARTMENTS)",
    explain: "Unary Projection (π) selects specific vertical attributes and eliminates duplicates.",
    sql: "SELECT DISTINCT dept_code, dept_name, building FROM departments;"
  },
  {
    label: "⋈ Natural Join",
    ra: "π_{usn, full_name, dept_code, cgpa} (STUDENTS ⋈ DEPARTMENTS)",
    explain: "Binary Natural Join (⋈) matches tuples with equal values on common attribute `dept_id`.",
    sql: "SELECT s.usn, s.full_name, d.dept_code, s.cgpa FROM students s NATURAL JOIN departments d ORDER BY s.cgpa DESC LIMIT 20;"
  },
  {
    label: "⟕ Left Outer Join",
    ra: "COURSES ⟕_{course_code = course_code} PREREQUISITES",
    explain: "Left Outer Join (⟕) retains ALL courses, inserting NULL for foundation courses that have no prerequisites.",
    sql: "SELECT c.course_code, c.title, p.prereq_code FROM courses c LEFT OUTER JOIN prerequisites p ON c.course_code = p.course_code ORDER BY p.prereq_code IS NOT NULL, c.course_code LIMIT 25;"
  },
  {
    label: "∪ Set Union",
    ra: "π_{full_name, email}(σ_{cgpa ≥ 9.5}(STUDENTS))  ∪  π_{full_name, email}(σ_{designation='Professor & HOD'}(PROFESSORS))",
    explain: "Union (∪) combines two union-compatible relations (same arity & domains) removing duplicates.",
    sql: "SELECT full_name, email, 'Top Student' AS role FROM students WHERE cgpa >= 9.5\nUNION\nSELECT full_name, email, 'Dept HOD' AS role FROM professors WHERE designation = 'Professor & HOD';"
  },
  {
    label: "− Set Difference",
    ra: "π_{course_code}(COURSES)  −  π_{course_code}(PREREQUISITES)",
    explain: "Set Difference (−) finds foundational courses that require ZERO prerequisites.",
    sql: "SELECT course_code FROM courses\nEXCEPT\nSELECT course_code FROM prerequisites;"
  },
  {
    label: "∩ Intersection",
    ra: "π_{student_id}(σ_{cgpa ≥ 9.0}(STUDENTS))  ∩  π_{student_id}(σ_{grade = 'S'}(ENROLLMENTS))",
    explain: "Intersection (∩) returns student IDs appearing in BOTH high-CGPA and S-grade sets.",
    sql: "SELECT student_id FROM students WHERE cgpa >= 9.0\nINTERSECT\nSELECT student_id FROM enrollments WHERE grade = 'S';"
  },
  {
    label: "÷ Division (Universal)",
    ra: "π_{student_id, course_code}(ENROLLS_COURSE)  ÷  π_{course_code}(σ_{course_code ∈ {'26ECSC201','26ECSC202'}}(COURSES))",
    explain: "Relational Division (÷) answers 'FOR ALL' queries: Find students enrolled in BOTH DBMS (26ECSC201) AND OS (26ECSC202).",
    sql: "SELECT s.usn, s.full_name, s.cgpa FROM students s\nWHERE NOT EXISTS (\n  SELECT c.course_code FROM courses c WHERE c.course_code IN ('26ECSC201', '26ECSC202')\n  EXCEPT\n  SELECT sec.course_code FROM enrollments e JOIN sections sec ON e.section_id = sec.section_id WHERE e.student_id = s.student_id\n);"
  },
  {
    label: "γ Aggregate",
    ra: "_{dept_code} ℑ _{COUNT(student_id), AVG(cgpa)} (STUDENTS ⋈ DEPARTMENTS)",
    explain: "Extended Grouping & Aggregation operator (ℑ / γ) computes per-department statistics.",
    sql: "SELECT d.dept_code, COUNT(s.student_id) AS students, ROUND(AVG(s.cgpa), 2) AS avg_cgpa, MAX(s.cgpa) AS max_cgpa FROM students s JOIN departments d ON s.dept_id = d.dept_id GROUP BY d.dept_code;"
  }
];

function runRAPreset(idx, btn) {
  document.querySelectorAll("#ra-preset-chips .chip").forEach(c => c.classList.remove("active"));
  if (btn) btn.classList.add("active");
  const p = RA_PRESETS[idx];
  document.getElementById("ra-formula-box").textContent = `RELATIONAL ALGEBRA:\n${p.ra}\n\nEXPLANATION:\n${p.explain}`;
  document.getElementById("ra-sql-box").textContent = `EQUIVALENT SQL:\n${p.sql}`;
  const t0 = performance.now();
  const res = AppState.db.exec(p.sql);
  const dt = (performance.now() - t0).toFixed(2);
  if (res.length) {
    document.getElementById("ra-meta-bar").innerHTML = `<span class="badge badge-green">${res[0].values.length} tuples returned</span> in ${dt} ms`;
    document.getElementById("ra-result-table").innerHTML = renderResultTable(res[0].columns, res[0].values, 40);
  } else {
    document.getElementById("ra-meta-bar").textContent = `0 tuples returned (${dt} ms)`;
    document.getElementById("ra-result-table").innerHTML = "";
  }
}

const MAPPING_STEPS = [
  { step: "Step 1: Regular (Strong) Entities", text: "Create a relation R for each strong entity type with all simple attributes and choose a Primary Key.\n\nApplied to UniversityDB:\n• DEPARTMENTS(dept_id [PK], dept_code [UK], dept_name, building, annual_budget, established_year)\n• CLASSROOMS(room_id [PK], building, room_number, capacity, room_type)\n• PROFESSORS(prof_id [PK], full_name, designation, salary, hire_year, email [UK], research_area)\n• COURSES(course_code [PK], title, credits, recommended_sem)\n• STUDENTS(student_id [PK], usn [UK], full_name, gender, semester, admission_year, cgpa, email [UK], city, residence_type, scholarship_tier)" },
  { step: "Step 2: Weak Entities", text: "For weak entity SECTION owned by COURSE, include owner's PK (`course_code`) as Foreign Key + Partial Key (`section_letter`, `term`).\n\nApplied to UniversityDB:\n• SECTIONS(section_id [PK], course_code [FK → courses], section_letter, term, prof_id [FK], room_id [FK], time_slot, max_capacity)\n  with UNIQUE(course_code, section_letter, term)." },
  { step: "Step 3: Binary 1:1 Relationships", text: "Foreign Key approach: place PK of STUDENT (`student_id`) into the total-participation side FEE_ACCOUNT with a UNIQUE constraint.\n\nApplied to UniversityDB:\n• FEE_ACCOUNTS(account_id [PK], student_id [UNIQUE FK → students ON DELETE CASCADE], wallet_balance, tuition_due, scholarship_credit, account_status)." },
  { step: "Step 4: Binary 1:N Relationships", text: "Include PK of the 1-side entity as a Foreign Key on the N-side entity.\n\nApplied to UniversityDB:\n• BELONGS_TO (1 Dept : N Students) → `students.dept_id FK → departments(dept_id)`\n• EMPLOYS (1 Dept : N Professors) → `professors.dept_id FK → departments(dept_id)`\n• OFFERS (1 Dept : N Courses) → `courses.dept_id FK → departments(dept_id)`\n• TEACHES (1 Prof : N Sections) → `sections.prof_id FK → professors(prof_id)`\n• HELD_IN (1 Classroom : N Sections) → `sections.room_id FK → classrooms(room_id)`" },
  { step: "Step 5: Binary M:N Relationships", text: "Create a new junction relation containing the PKs of both participating entities plus any descriptive relationship attributes.\n\nApplied to UniversityDB:\n• ENROLLS_IN (M Students : N Sections) → ENROLLMENTS(enrollment_id [PK], student_id [FK], section_id [FK], classes_held, classes_attended, isa1, isa2, tw_sl, esa, total_marks, grade, grade_points, status) with UNIQUE(student_id, section_id).\n• PREREQUISITE (Recursive M:N on Courses) → PREREQUISITES(course_code [FK], prereq_code [FK], PRIMARY KEY(course_code, prereq_code))." },
  { step: "Step 6: Multivalued Attributes", text: "Create a separate relation for any multivalued attribute (e.g., STUDENT_PHONES(student_id [FK], phone_no) with composite PK) so every table stays in First Normal Form (1NF — atomic values only)." },
  { step: "Step 7: N-ary & Derived Attributes", text: "• Derived attributes like `attendance_pct`, `eligibility_status`, and `classes_needed_for_75` are NOT stored physically (preventing stale data); instead they are exposed via SQL View `v_attendance_eligibility`.\n• Result: 9 clean BCNF relations + 4 dynamic views." }
];

const CONSTRAINT_TESTS = [
  {
    name: "1. Entity Integrity (NULL PK)",
    sql: "INSERT INTO departments VALUES (NULL, 'TEST', 'Test Dept', 'Block Z', 100000, 2026);",
    expected: "Entity Integrity Rule: Primary Key cannot be NULL (SQLite INTEGER PRIMARY KEY auto-assigns unless prevented, so let's test explicit NULL on `courses.course_code`).",
    realSql: "INSERT INTO courses (course_code, title, dept_id, credits, recommended_sem) VALUES (NULL, 'Ghost Course', 1, 4, 3);",
    rule: "Entity Integrity Violation — Primary Key `course_code` cannot be NULL."
  },
  {
    name: "2. Key Constraint (Duplicate PK)",
    realSql: "INSERT INTO departments VALUES (1, 'DUP', 'Duplicate CSE', 'Block X', 500000, 2026);",
    rule: "Key Uniqueness Violation — `dept_id = 1` already exists in `departments`."
  },
  {
    name: "3. Referential Integrity (Invalid FK Insert)",
    realSql: "INSERT INTO students VALUES (9999, '01FE26BCS999', 'Test Student', 'M', 99, 3, 2026, 8.5, 'test99@unidb.edu.in', 'Hubballi', 'Hosteller', 'Standard');",
    rule: "Referential Integrity Violation — Foreign Key `dept_id = 99` does not exist in parent table `departments`!"
  },
  {
    name: "4. Referential Integrity (Parent Delete Block)",
    realSql: "DELETE FROM departments WHERE dept_id = 1;",
    rule: "Referential Integrity Violation — Cannot delete CSE (`dept_id = 1`) because child rows in `students`, `professors`, and `courses` reference it!"
  },
  {
    name: "5. Domain / CHECK Constraint (CGPA > 10)",
    realSql: "INSERT INTO students VALUES (9998, '01FE26BCS998', 'Over Achiever', 'F', 1, 3, 2026, 11.5, 'over@unidb.edu.in', 'Hubballi', 'Day Scholar', 'Standard');",
    rule: "Domain/CHECK Constraint Violation — `cgpa` must be BETWEEN 0.0 AND 10.0."
  },
  {
    name: "6. Trigger Constraint (Attended > Held)",
    realSql: "INSERT INTO enrollments VALUES (9999, 1001, 510, 40, 45, 18, 18, 9, 44, 89, 'A', 9, 'Completed');",
    rule: "Engine CHECK / Trigger Violation — `classes_attended (45)` cannot exceed `classes_held (40)`!"
  }
];

function runConstraintTest(idx) {
  const t = CONSTRAINT_TESTS[idx];
  const out = document.getElementById("constraint-test-result");
  try {
    AppState.db.run("BEGIN TRANSACTION;");
    AppState.db.run(t.realSql);
    AppState.db.run("ROLLBACK;");
    out.innerHTML = `<div class="alert alert-warn">Unexpectedly succeeded (rolled back).</div>`;
  } catch (err) {
    try { AppState.db.run("ROLLBACK;"); } catch (e) {}
    out.innerHTML = `
      <div class="alert alert-error">
        <strong>🚫 BLOCKED BY SQLITE ENGINE!</strong><br/>
        <strong>Attempted SQL:</strong> <code>${escapeHTML(t.realSql)}</code><br/>
        <strong>Engine Error:</strong> <code>${escapeHTML(err.message)}</code><br/>
        <strong>DBMS Principle:</strong> ${escapeHTML(t.rule)}
      </div>
    `;
  }
}

function initCh1Ch2() {
  renderERDiagram();
  inspectERNode("STUDENT");
  selectSchemaLayer("external", document.querySelector(".schema-layer"));

  // RA chips
  const raDiv = document.getElementById("ra-preset-chips");
  raDiv.innerHTML = RA_PRESETS.map((p, i) =>
    `<button class="chip ${i===0?'active':''}" onclick="runRAPreset(${i}, this)">${p.label}</button>`
  ).join("");
  runRAPreset(0, raDiv.children[0]);

  // 7-step mapping
  const mapDiv = document.getElementById("mapping-step-buttons");
  mapDiv.innerHTML = MAPPING_STEPS.map((s, i) =>
    `<button class="chip ${i===0?'active':''}" onclick="showMappingStep(${i}, this)">${s.step}</button>`
  ).join("");
  showMappingStep(0, mapDiv.children[0]);

  // Constraint tests
  const cDiv = document.getElementById("constraint-test-buttons");
  cDiv.innerHTML = CONSTRAINT_TESTS.map((t, i) =>
    `<button class="btn btn-rose btn-sm" onclick="runConstraintTest(${i})">${t.name}</button>`
  ).join("");
  runConstraintTest(2);
}

function showMappingStep(i, btn) {
  document.querySelectorAll("#mapping-step-buttons .chip").forEach(c => c.classList.remove("active"));
  if (btn) btn.classList.add("active");
  document.getElementById("mapping-step-content").textContent = `${MAPPING_STEPS[i].step}\n${"=".repeat(55)}\n${MAPPING_STEPS[i].text}`;
}
