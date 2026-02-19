-- Database initialization script for PostgreSQL
-- This file sets up the initial database schema

-- Create tables for the application
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS tasks (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    completed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for performance
CREATE INDEX idx_tasks_user_id ON tasks(user_id);
CREATE INDEX idx_tasks_completed ON tasks(completed);

-- Seed initial data
INSERT INTO users (name, email) VALUES 
    ('Alice Johnson', 'alice@example.com'),
    ('Bob Smith', 'bob@example.com'),
    ('Carol Williams', 'carol@example.com')
ON CONFLICT (email) DO NOTHING;

INSERT INTO tasks (user_id, title, completed) VALUES 
    (1, 'Deploy to AWS', false),
    (1, 'Learn Docker', true),
    (2, 'Setup CI/CD', false),
    (2, 'Configure monitoring', true),
    (3, 'Deploy to Azure', false)
ON CONFLICT DO NOTHING;

-- Create a view for task statistics
CREATE OR REPLACE VIEW task_stats AS
SELECT 
    u.id,
    u.name,
    COUNT(t.id) as total_tasks,
    SUM(CASE WHEN t.completed THEN 1 ELSE 0 END) as completed_tasks,
    ROUND(100.0 * SUM(CASE WHEN t.completed THEN 1 ELSE 0 END) / NULLIF(COUNT(t.id), 0), 2) as completion_percent
FROM users u
LEFT JOIN tasks t ON u.id = t.user_id
GROUP BY u.id, u.name;

-- Grant permissions (if using a separate database user)
-- GRANT SELECT, INSERT, UPDATE, DELETE ON users, tasks TO app_user;
-- GRANT SELECT ON task_stats TO app_user;
