const state = {
  currentView: 'dashboard',
  departments: [],
  companies: [],
  students: [],
  jobs: [],
  applications: [],
};

const viewMeta = {
  dashboard: ['Placement Dashboard', 'Real-time placement metrics queried directly from PostgreSQL'],
  analytics: ['Placement Analytics Reports', 'All 12 core analytical reports with distinct student counting'],
  students: ['Student Management', 'View, filter, register, and manage student placement records'],
  companies: ['Company Management', 'Manage recruiting partners and hiring summaries'],
  jobs: ['Job Openings', 'Manage job roles, CGPA cutoffs, packages, and status'],
  applications: ['Student Applications', 'Track and update student applications across job roles'],
  interviews: ['Interview Rounds', 'Schedule interview stages and track round outcomes'],
  offers: ['Placement Offers', 'Issue offers and manage atomic acceptance/rejection workflows'],
};

async function api(url, options = {}) {
  const res = await fetch(url, {
    headers: { 'Content-Type': 'application/json' },
    ...options,
  });
  const data = await res.json();
  if (!res.ok) {
    throw new Error(data.error || data.detail || 'Request failed');
  }
  return data;
}

function showToast(message, isError = false) {
  const toast = document.getElementById('toast');
  toast.textContent = message;
  toast.className = `toast ${isError ? 'error' : ''}`;
  setTimeout(() => toast.classList.add('hidden'), 4000);
}

function escapeHtml(val) {
  if (val === null || val === undefined) return '';
  return String(val)
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');
}

function statusPill(status) {
  const s = String(status || '').toLowerCase();
  let cls = 'pill-gray';
  if (['placed', 'accepted', 'selected', 'cleared', 'open'].includes(s)) cls = 'pill-green';
  else if (['shortlisted', 'offered', 'pending', 'applied'].includes(s)) cls = 'pill-blue';
  else if (['on hold', 'withdrawn'].includes(s)) cls = 'pill-amber';
  else if (['rejected', 'closed', 'unplaced'].includes(s)) cls = 'pill-red';
  return `<span class="pill ${cls}">${escapeHtml(status)}</span>`;
}

function renderBars(containerId, items, labelKey, valueKey, maxVal, suffix = '', colorClass = '') {
  const el = document.getElementById(containerId);
  if (!items || items.length === 0) {
    el.innerHTML = '<p class="muted">No data available.</p>';
    return;
  }
  const ceiling = maxVal || Math.max(...items.map((i) => Number(i[valueKey]) || 0), 1);
  el.innerHTML = items
    .map((item) => {
      const val = Number(item[valueKey]) || 0;
      const pct = Math.min(100, Math.max(0, (val / ceiling) * 100));
      return `
        <div class="bar-row">
          <div class="bar-label" title="${escapeHtml(item[labelKey])}">${escapeHtml(item[labelKey])}</div>
          <div class="bar-track"><div class="bar-fill ${colorClass}" style="width:${pct}%"></div></div>
          <div class="bar-val">${val}${suffix}</div>
        </div>
      `;
    })
    .join('');
}

function renderTable(containerId, columns, rows) {
  const el = document.getElementById(containerId);
  if (!rows || rows.length === 0) {
    el.innerHTML = '<p class="muted">No matching records found.</p>';
    return;
  }
  const thead = columns.map((c) => `<th>${escapeHtml(c.label)}</th>`).join('');
  const tbody = rows
    .map((row) => {
      const tds = columns
        .map((c) => {
          const val = c.render ? c.render(row) : escapeHtml(row[c.key] ?? '—');
          return `<td class="${c.wrap ? 'wrap-cell' : ''}">${val}</td>`;
        })
        .join('');
      return `<tr>${tds}</tr>`;
    })
    .join('');
  el.innerHTML = `<table><thead><tr>${thead}</tr></thead><tbody>${tbody}</tbody></table>`;
}

async function checkHealth() {
  const badge = document.getElementById('dbStatusBadge');
  try {
    const h = await api('/api/health');
    badge.classList.remove('error');
    badge.innerHTML = `<span class="status-dot"></span><span>PostgreSQL: ${escapeHtml(h.database)}</span>`;
  } catch (err) {
    badge.classList.add('error');
    badge.innerHTML = `<span class="status-dot"></span><span>DB Disconnected</span>`;
  }
}

async function loadLookups() {
  const [depts, companies, students, jobs, apps] = await Promise.all([
    api('/api/departments'),
    api('/api/companies'),
    api('/api/students'),
    api('/api/jobs'),
    api('/api/applications'),
  ]);
  state.departments = depts;
  state.companies = companies;
  state.students = students;
  state.jobs = jobs;
  state.applications = apps;

  const deptOpts = depts.map((d) => `<option value="${d.department_id}">${escapeHtml(d.department_code)} - ${escapeHtml(d.department_name)}</option>`).join('');
  document.getElementById('studentDeptFilter').innerHTML = `<option value="">All Departments</option>${deptOpts}`;
  document.getElementById('studentFormDept').innerHTML = deptOpts;

  const industries = [...new Set(companies.map((c) => c.industry))];
  document.getElementById('companyIndustryFilter').innerHTML =
    `<option value="">All Industries</option>` + industries.map((i) => `<option value="${escapeHtml(i)}">${escapeHtml(i)}</option>`).join('');

  document.getElementById('jobFormCompany').innerHTML = companies
    .map((c) => `<option value="${c.company_id}">${escapeHtml(c.company_name)}</option>`)
    .join('');

  document.getElementById('appFormStudent').innerHTML = students
    .map((s) => `<option value="${s.student_id}">${escapeHtml(s.usn)} - ${escapeHtml(s.student_name)} (${s.cgpa})</option>`)
    .join('');

  document.getElementById('appFormJob').innerHTML = jobs
    .map((j) => `<option value="${j.job_id}">${escapeHtml(j.company_name)} - ${escapeHtml(j.job_title)} (${j.package_lpa} LPA)</option>`)
    .join('');

  const appOpts = apps
    .map((a) => `<option value="${a.application_id}">#${a.application_id} ${escapeHtml(a.usn)} -> ${escapeHtml(a.company_name)} (${escapeHtml(a.job_title)})</option>`)
    .join('');
  document.getElementById('interviewFormApp').innerHTML = appOpts;
  document.getElementById('offerFormApp').innerHTML = appOpts;
}

async function loadDashboard() {
  const data = await api('/api/dashboard');
  const k = data.kpis;
  const kpiCards = [
    { label: 'Total Students', value: k.total_students, sub: 'Across all batches' },
    { label: 'Total Companies', value: k.total_companies, sub: 'Recruiting partners' },
    { label: 'Job Openings', value: k.total_job_openings, sub: 'Active & historical roles' },
    { label: 'Total Applications', value: k.total_applications, sub: 'Submitted by students' },
    { label: 'Placed Students', value: k.total_placed_students, sub: `${k.accepted_offers} accepted offers` },
    { label: 'Placement Rate', value: `${k.overall_placement_percentage}%`, sub: 'Distinct placed / total' },
    { label: 'Avg Salary Package', value: `${k.average_salary_lpa} LPA`, sub: `Range: ${k.min_salary_lpa} - ${k.max_salary_lpa} LPA` },
  ];

  document.getElementById('dashboardKpis').innerHTML = kpiCards
    .map(
      (c) => `
      <div class="kpi-card">
        <div class="kpi-label">${escapeHtml(c.label)}</div>
        <div class="kpi-value">${escapeHtml(c.value)}</div>
        <div class="kpi-sub">${escapeHtml(c.sub)}</div>
      </div>`
    )
    .join('');

  renderBars('chartDeptPlacement', data.departmentPlacement, 'department_code', 'placement_percentage', 100, '%', '');
  renderBars('chartCompanyHiring', data.companyHiring.slice(0, 8), 'company_name', 'accepted_offers', null, ' hires', 'teal');
  renderBars('chartSalaryDist', data.salaryDistribution, 'tier_label', 'offer_count', null, ' offers', 'indigo');
  renderBars('chartAppStatus', data.applicationStatusDistribution, 'application_status', 'total_applications', null, ' apps', 'amber');
}

async function loadAnalytics() {
  const a = await api('/api/analytics');
  const conv = a.conversionRate || {};
  const acceptedSalary = (a.salarySummary || []).find((r) => r.scope.includes('Accepted')) || {};

  document.getElementById('analyticsSummaryCards').innerHTML = [
    { label: 'Application -> Selection Rate', value: `${conv.application_to_selection_rate_pct ?? 0}%`, sub: `${conv.selected_applications ?? 0} of ${conv.total_applications ?? 0} apps` },
    { label: 'Application -> Placement Rate', value: `${conv.application_to_placement_rate_pct ?? 0}%`, sub: `${conv.accepted_offers ?? 0} accepted offers` },
    { label: 'Min / Avg / Max Accepted CTC', value: `${acceptedSalary.avg_package_lpa ?? 0} LPA`, sub: `Min ${acceptedSalary.min_package_lpa ?? 0} | Max ${acceptedSalary.max_package_lpa ?? 0} LPA` },
    { label: 'Students with Multi-Offers', value: a.multiOfferStudents.length, sub: `${a.unplacedStudents.length} students without offers` },
  ]
    .map(
      (c) => `<div class="kpi-card"><div class="kpi-label">${escapeHtml(c.label)}</div><div class="kpi-value">${escapeHtml(c.value)}</div><div class="kpi-sub">${escapeHtml(c.sub)}</div></div>`
    )
    .join('');

  const deptCombined = a.departmentPlacement.map((d) => {
    const sal = a.departmentAvgSalary.find((s) => s.department_code === d.department_code) || {};
    return { ...d, avg_package_lpa: sal.avg_package_lpa ?? 0, max_package_lpa: sal.max_package_lpa ?? 0 };
  });

  renderTable('tblAnalyticsDept', [
    { label: 'Code', key: 'department_code' },
    { label: 'Department', key: 'department_name' },
    { label: 'Students', key: 'total_students' },
    { label: 'Placed', key: 'placed_students' },
    { label: 'Placement %', render: (r) => `${r.placement_percentage}%` },
    { label: 'Avg CTC (LPA)', key: 'avg_package_lpa' },
    { label: 'Max CTC (LPA)', key: 'max_package_lpa' },
  ], deptCombined);

  renderTable('tblAnalyticsGradYear', [
    { label: 'Batch Year', key: 'graduation_year' },
    { label: 'Total Students', key: 'total_students' },
    { label: 'Placed', key: 'placed_students' },
    { label: 'Placement %', render: (r) => `${r.placement_percentage}%` },
    { label: 'Avg CTC (LPA)', key: 'avg_package_lpa' },
  ], a.graduationYearPlacements);

  renderTable('tblAnalyticsCompany', [
    { label: 'Company', key: 'company_name' },
    { label: 'Industry', key: 'industry' },
    { label: 'Jobs', key: 'job_openings_count' },
    { label: 'Applications', key: 'total_applications' },
    { label: 'Offers Extended', key: 'offers_extended' },
    { label: 'Accepted Hires', key: 'accepted_hires' },
    { label: 'Pending', key: 'pending_offers' },
    { label: 'Rejected', key: 'rejected_offers' },
    { label: 'Acceptance %', render: (r) => `${r.offer_acceptance_rate_pct}%` },
  ], a.companyHiring);

  renderTable('tblAnalyticsHighestPay', [
    { label: 'Rank', key: 'pay_rank' },
    { label: 'Company', key: 'company_name' },
    { label: 'Hires', key: 'accepted_hires' },
    { label: 'Highest LPA', key: 'highest_package_lpa' },
    { label: 'Average LPA', key: 'average_package_lpa' },
  ], a.highestPayingCompanies);

  renderTable('tblAnalyticsInterview', [
    { label: 'Round Type', key: 'round_type' },
    { label: 'Total', key: 'total_interviews' },
    { label: 'Cleared', key: 'cleared_count' },
    { label: 'Rejected', key: 'rejected_count' },
    { label: 'Pending', key: 'pending_count' },
    { label: 'Pass Rate %', render: (r) => `${r.completed_round_success_rate_pct}%` },
  ], a.interviewSuccess);

  renderTable('tblAnalyticsSkills', [
    { label: 'Skill', key: 'skill_name' },
    { label: 'Category', key: 'skill_category' },
    { label: 'Jobs Requiring', key: 'job_openings_requiring_skill' },
    { label: 'Students With Skill', key: 'students_possessing_skill' },
    { label: 'Placed Students With Skill', key: 'placed_students_with_skill' },
  ], a.demandedSkills);

  renderTable('tblAnalyticsMultiOffer', [
    { label: 'USN', key: 'usn' },
    { label: 'Student', key: 'student_name' },
    { label: 'Dept', key: 'department_code' },
    { label: 'Batch', key: 'graduation_year' },
    { label: 'Total Offers', key: 'total_offers_received' },
    { label: 'Highest LPA', key: 'highest_offered_lpa' },
    { label: 'Offer Details', key: 'offer_breakdown', wrap: true },
  ], a.multiOfferStudents);

  renderTable('tblAnalyticsUnplaced', [
    { label: 'USN', key: 'usn' },
    { label: 'Student', key: 'student_name' },
    { label: 'Dept', key: 'department_code' },
    { label: 'Batch', key: 'graduation_year' },
    { label: 'CGPA', key: 'cgpa' },
    { label: 'Backlogs', key: 'backlogs' },
    { label: 'Applications', key: 'applications_submitted' },
  ], a.unplacedStudents);
}

async function loadStudents() {
  const q = new URLSearchParams({
    search: document.getElementById('studentSearch').value,
    department_id: document.getElementById('studentDeptFilter').value,
    graduation_year: document.getElementById('studentYearFilter').value,
    placement_status: document.getElementById('studentStatusFilter').value,
  });
  const rows = await api(`/api/students?${q}`);
  renderTable('tblStudents', [
    { label: 'USN', key: 'usn' },
    { label: 'Name', key: 'student_name' },
    { label: 'Dept', key: 'department_code' },
    { label: 'Year', key: 'graduation_year' },
    { label: 'CGPA', key: 'cgpa' },
    { label: 'Backlogs', key: 'backlogs' },
    { label: 'Apps', key: 'total_applications' },
    { label: 'Offers', key: 'total_offers' },
    { label: 'Status', render: (r) => statusPill(r.placement_status) },
    { label: 'Skills', key: 'skills', wrap: true },
    {
      label: 'Action',
      render: (r) => `<button class="btn btn-danger" onclick="deleteEntity('students', ${r.student_id})">Delete</button>`,
    },
  ], rows);
}

async function loadCompanies() {
  const q = new URLSearchParams({
    search: document.getElementById('companySearch').value,
    industry: document.getElementById('companyIndustryFilter').value,
  });
  const rows = await api(`/api/companies?${q}`);
  renderTable('tblCompanies', [
    { label: 'Company', key: 'company_name' },
    { label: 'Industry', key: 'industry' },
    { label: 'Location', key: 'location' },
    { label: 'Size', key: 'company_size' },
    { label: 'Openings', key: 'job_openings_count' },
    { label: 'Applications', key: 'total_applications' },
    { label: 'Accepted Hires', key: 'accepted_hires' },
    {
      label: 'Action',
      render: (r) => `<button class="btn btn-danger" onclick="deleteEntity('companies', ${r.company_id})">Delete</button>`,
    },
  ], rows);
}

async function loadJobs() {
  const q = new URLSearchParams({
    search: document.getElementById('jobSearch').value,
    job_status: document.getElementById('jobStatusFilter').value,
    employment_type: document.getElementById('jobTypeFilter').value,
  });
  const rows = await api(`/api/jobs?${q}`);
  renderTable('tblJobs', [
    { label: 'Company', key: 'company_name' },
    { label: 'Job Title', key: 'job_title' },
    { label: 'Type', key: 'employment_type' },
    { label: 'Min CGPA', key: 'minimum_cgpa' },
    { label: 'Max Backlogs', key: 'maximum_backlogs' },
    { label: 'Package (LPA)', key: 'package_lpa' },
    { label: 'Eligible Depts', key: 'eligible_departments' },
    { label: 'Apps', key: 'total_applications' },
    {
      label: 'Status',
      render: (r) => `
        <select class="inline-select" onchange="updateStatus('jobs', ${r.job_id}, 'job_status', this.value)">
          ${['Open', 'Closed', 'On Hold'].map((s) => `<option value="${s}" ${r.job_status === s ? 'selected' : ''}>${s}</option>`).join('')}
        </select>
      `,
    },
  ], rows);
}

async function loadApplications() {
  const q = new URLSearchParams({
    search: document.getElementById('appSearch').value,
    application_status: document.getElementById('appStatusFilter').value,
  });
  const rows = await api(`/api/applications?${q}`);
  renderTable('tblApplications', [
    { label: 'ID', key: 'application_id' },
    { label: 'USN', key: 'usn' },
    { label: 'Student', key: 'student_name' },
    { label: 'Dept', key: 'department_code' },
    { label: 'Company', key: 'company_name' },
    { label: 'Job Role', key: 'job_title' },
    { label: 'Round', key: 'current_round' },
    { label: 'Date', render: (r) => String(r.application_date).slice(0, 10) },
    {
      label: 'Status',
      render: (r) => `
        <select class="inline-select" onchange="updateStatus('applications', ${r.application_id}, 'application_status', this.value)">
          ${['Applied', 'Shortlisted', 'Selected', 'Rejected', 'Withdrawn']
            .map((s) => `<option value="${s}" ${r.application_status === s ? 'selected' : ''}>${s}</option>`)
            .join('')}
        </select>
      `,
    },
  ], rows);
}

async function loadInterviews() {
  const q = new URLSearchParams({
    search: document.getElementById('interviewSearch').value,
    round_status: document.getElementById('interviewStatusFilter').value,
    round_type: document.getElementById('interviewTypeFilter').value,
  });
  const rows = await api(`/api/interviews?${q}`);
  renderTable('tblInterviews', [
    { label: 'USN', key: 'usn' },
    { label: 'Student', key: 'student_name' },
    { label: 'Company', key: 'company_name' },
    { label: 'Job Role', key: 'job_title' },
    { label: 'Round #', key: 'round_number' },
    { label: 'Round Name', key: 'round_name' },
    { label: 'Type', key: 'round_type' },
    { label: 'Date', render: (r) => (r.interview_date ? String(r.interview_date).slice(0, 10) : 'TBD') },
    {
      label: 'Result',
      render: (r) => `
        <select class="inline-select" onchange="updateStatus('interviews', ${r.round_id}, 'round_status', this.value)">
          ${['Pending', 'Cleared', 'Rejected'].map((s) => `<option value="${s}" ${r.round_status === s ? 'selected' : ''}>${s}</option>`).join('')}
        </select>
      `,
    },
  ], rows);
}

async function loadOffers() {
  const q = new URLSearchParams({
    search: document.getElementById('offerSearch').value,
    offer_status: document.getElementById('offerStatusFilter').value,
  });
  const rows = await api(`/api/offers?${q}`);
  renderTable('tblOffers', [
    { label: 'USN', key: 'usn' },
    { label: 'Student', key: 'student_name' },
    { label: 'Dept', key: 'department_code' },
    { label: 'Company', key: 'company_name' },
    { label: 'Role', key: 'job_title' },
    { label: 'Package (LPA)', key: 'offered_package_lpa' },
    { label: 'Offer Date', render: (r) => String(r.offer_date).slice(0, 10) },
    {
      label: 'Status',
      render: (r) => `
        <select class="inline-select" onchange="updateStatus('offers', ${r.offer_id}, 'offer_status', this.value)">
          ${['Offered', 'Accepted', 'Rejected', 'Withdrawn']
            .map((s) => `<option value="${s}" ${r.offer_status === s ? 'selected' : ''}>${s}</option>`)
            .join('')}
        </select>
      `,
    },
  ], rows);
}

window.updateStatus = async function updateStatus(resource, id, field, value) {
  try {
    await api(`/api/${resource}/${id}/status`, {
      method: 'PATCH',
      body: JSON.stringify({ [field]: value }),
    });
    showToast(`Updated ${resource} #${id} to ${value}`);
    await refreshActiveView();
  } catch (err) {
    showToast(err.message, true);
  }
};

window.deleteEntity = async function deleteEntity(resource, id) {
  if (!confirm(`Delete ${resource.slice(0, -1)} #${id}? Related records will cascade.`)) return;
  try {
    await api(`/api/${resource}/${id}`, { method: 'DELETE' });
    showToast(`Deleted record #${id}`);
    await loadLookups();
    await refreshActiveView();
  } catch (err) {
    showToast(err.message, true);
  }
};

async function refreshActiveView() {
  const loaders = {
    dashboard: loadDashboard,
    analytics: loadAnalytics,
    students: loadStudents,
    companies: loadCompanies,
    jobs: loadJobs,
    applications: loadApplications,
    interviews: loadInterviews,
    offers: loadOffers,
  };
  await loaders[state.currentView]();
}

function switchView(view) {
  state.currentView = view;
  document.querySelectorAll('.nav-btn').forEach((b) => b.classList.toggle('active', b.dataset.view === view));
  document.querySelectorAll('.view').forEach((v) => v.classList.toggle('active', v.id === `view-${view}`));
  const [title, subtitle] = viewMeta[view];
  document.getElementById('pageTitle').textContent = title;
  document.getElementById('pageSubtitle').textContent = subtitle;
  refreshActiveView().catch((err) => showToast(err.message, true));
}

function wireForm(formId, toggleBtnId, endpoint, onSuccess) {
  const form = document.getElementById(formId);
  document.getElementById(toggleBtnId).addEventListener('click', () => form.classList.toggle('hidden'));
  form.addEventListener('submit', async (e) => {
    e.preventDefault();
    const payload = Object.fromEntries(new FormData(form).entries());
    try {
      await api(endpoint, { method: 'POST', body: JSON.stringify(payload) });
      form.reset();
      form.classList.add('hidden');
      showToast('Record saved successfully.');
      await loadLookups();
      await onSuccess();
    } catch (err) {
      showToast(err.message, true);
    }
  });
}

document.addEventListener('DOMContentLoaded', async () => {
  document.querySelectorAll('.nav-btn').forEach((btn) => {
    btn.addEventListener('click', () => switchView(btn.dataset.view));
  });

  document.querySelectorAll('[data-close-form]').forEach((btn) => {
    btn.addEventListener('click', () => {
      document.getElementById(btn.dataset.closeForm).classList.add('hidden');
    });
  });

  document.getElementById('refreshBtn').addEventListener('click', () => {
    refreshActiveView().catch((err) => showToast(err.message, true));
  });

  ['studentSearch', 'studentDeptFilter', 'studentYearFilter', 'studentStatusFilter'].forEach((id) => {
    document.getElementById(id).addEventListener('input', () => loadStudents().catch((e) => showToast(e.message, true)));
  });
  ['companySearch', 'companyIndustryFilter'].forEach((id) => {
    document.getElementById(id).addEventListener('input', () => loadCompanies().catch((e) => showToast(e.message, true)));
  });
  ['jobSearch', 'jobStatusFilter', 'jobTypeFilter'].forEach((id) => {
    document.getElementById(id).addEventListener('input', () => loadJobs().catch((e) => showToast(e.message, true)));
  });
  ['appSearch', 'appStatusFilter'].forEach((id) => {
    document.getElementById(id).addEventListener('input', () => loadApplications().catch((e) => showToast(e.message, true)));
  });
  ['interviewSearch', 'interviewStatusFilter', 'interviewTypeFilter'].forEach((id) => {
    document.getElementById(id).addEventListener('input', () => loadInterviews().catch((e) => showToast(e.message, true)));
  });
  ['offerSearch', 'offerStatusFilter'].forEach((id) => {
    document.getElementById(id).addEventListener('input', () => loadOffers().catch((e) => showToast(e.message, true)));
  });

  wireForm('studentForm', 'toggleStudentFormBtn', '/api/students', loadStudents);
  wireForm('companyForm', 'toggleCompanyFormBtn', '/api/companies', loadCompanies);
  wireForm('jobForm', 'toggleJobFormBtn', '/api/jobs', loadJobs);
  wireForm('appForm', 'toggleAppFormBtn', '/api/applications', loadApplications);
  wireForm('interviewForm', 'toggleInterviewFormBtn', '/api/interviews', loadInterviews);
  wireForm('offerForm', 'toggleOfferFormBtn', '/api/offers', loadOffers);

  await checkHealth();
  await loadLookups();
  await loadDashboard();
});
