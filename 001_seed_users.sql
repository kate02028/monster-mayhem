-- Seed Data: Default users for each role
-- All passwords are 'password123' (hashed using bcrypt)

INSERT INTO users (username, email, password_hash, role) VALUES
('free_player', 'free@example.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj/RK8V1.2Qm', 'FREE'),
('paid_player', 'paid@example.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj/RK8V1.2Qm', 'PAID'),
('mod_player', 'mod@example.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj/RK8V1.2Qm', 'MODERATOR');

INSERT INTO statistics (user_id, games_played, wins, losses, draws) VALUES
((SELECT id FROM users WHERE username = 'free_player'), 0, 0, 0, 0),
((SELECT id FROM users WHERE username = 'paid_player'), 0, 0, 0, 0),
((SELECT id FROM users WHERE username = 'mod_player'), 0, 0, 0, 0);