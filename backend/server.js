require('dotenv').config();
const express = require('express');
const cors = require('cors');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 5000;
const ENV = process.env.NODE_ENV || 'development';

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, '../frontend')));

// In-memory database (dummy data)
let users = [
  { id: 1, name: 'Alice', email: 'alice@example.com', created: new Date() },
  { id: 2, name: 'Bob', email: 'bob@example.com', created: new Date() }
];

let tasks = [
  { id: 1, userId: 1, title: 'Deploy to Cloud', completed: false },
  { id: 2, userId: 1, title: 'Learn Docker', completed: true },
  { id: 3, userId: 2, title: 'Setup CI/CD', completed: false }
];

// Health check endpoint
app.get('/api/health', (req, res) => {
  res.json({
    status: 'healthy',
    environment: ENV,
    timestamp: new Date().toISOString(),
    version: '1.0.0'
  });
});

// Users endpoints
app.get('/api/users', (req, res) => {
  res.json({ success: true, data: users, count: users.length });
});

app.get('/api/users/:id', (req, res) => {
  const user = users.find(u => u.id === parseInt(req.params.id));
  if (!user) {
    return res.status(404).json({ success: false, error: 'User not found' });
  }
  res.json({ success: true, data: user });
});

app.post('/api/users', (req, res) => {
  const newUser = {
    id: Math.max(...users.map(u => u.id), 0) + 1,
    name: req.body.name || 'New User',
    email: req.body.email || 'user@example.com',
    created: new Date()
  };
  users.push(newUser);
  res.status(201).json({ success: true, data: newUser });
});

// Tasks endpoints
app.get('/api/tasks', (req, res) => {
  res.json({ success: true, data: tasks, count: tasks.length });
});

app.post('/api/tasks', (req, res) => {
  const newTask = {
    id: Math.max(...tasks.map(t => t.id), 0) + 1,
    userId: req.body.userId || 1,
    title: req.body.title || 'New Task',
    completed: false
  };
  tasks.push(newTask);
  res.status(201).json({ success: true, data: newTask });
});

app.put('/api/tasks/:id', (req, res) => {
  const task = tasks.find(t => t.id === parseInt(req.params.id));
  if (!task) {
    return res.status(404).json({ success: false, error: 'Task not found' });
  }
  if (req.body.completed !== undefined) task.completed = req.body.completed;
  if (req.body.title !== undefined) task.title = req.body.title;
  res.json({ success: true, data: task });
});

// Serve frontend
app.get('/', (req, res) => {
  res.sendFile(path.join(__dirname, '../frontend/index.html'));
});

// Error handling
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ success: false, error: 'Internal server error' });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`✅ Server running on port ${PORT} in ${ENV} mode`);
  console.log(`📊 Health check: http://localhost:${PORT}/api/health`);
});
