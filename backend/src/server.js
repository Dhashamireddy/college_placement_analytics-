const express = require('express');
const path = require('path');
const db = require('./db');
const analyticsRoutes = require('./routes/analytics');
const managementRoutes = require('./routes/management');

const app = express();
const PORT = Number(process.env.PORT) || 3000;

app.use(express.json());

// Health check verifying live PostgreSQL connectivity
app.get('/api/health', async (req, res, next) => {
  try {
    const result = await db.query('SELECT current_database() AS database, NOW() AS server_time');
    res.json({ status: 'ok', ...result.rows[0] });
  } catch (err) {
    next(err);
  }
});

app.use('/api', analyticsRoutes);
app.use('/api', managementRoutes);

// Serve static frontend files
const frontendDir = path.join(__dirname, '..', '..', 'frontend');
app.use(express.static(frontendDir));

app.get('*', (req, res, next) => {
  if (req.path.startsWith('/api/')) {
    return res.status(404).json({ error: 'API endpoint not found.' });
  }
  res.sendFile(path.join(frontendDir, 'index.html'));
});

// Centralized PostgreSQL and application error handler
app.use((err, req, res, next) => {
  console.error(err);
  if (err.code === '23505') {
    return res.status(409).json({ error: 'Duplicate record violates a UNIQUE constraint.', detail: err.detail });
  }
  if (err.code === '23503') {
    return res.status(400).json({ error: 'Invalid foreign key reference.', detail: err.detail });
  }
  if (err.code === '23514') {
    return res.status(400).json({ error: 'Value violates a CHECK constraint.', detail: err.message });
  }
  res.status(500).json({ error: err.message || 'Internal server error' });
});

app.listen(PORT, () => {
  console.log(`College Placement Analytics server running at http://localhost:${PORT}`);
});
