-- Migration 001: Initial Schema
-- Creates all tables required for Monster Mayhem

CREATE TABLE users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(32) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('FREE', 'PAID', 'MODERATOR') NOT NULL DEFAULT 'FREE',
    is_suspended BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE statistics (
    user_id BIGINT PRIMARY KEY,
    games_played INT NOT NULL DEFAULT 0,
    wins INT NOT NULL DEFAULT 0,
    losses INT NOT NULL DEFAULT 0,
    draws INT NOT NULL DEFAULT 0,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE games (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    status ENUM('WAITING', 'IN_PROGRESS', 'FINISHED') NOT NULL DEFAULT 'WAITING',
    capacity TINYINT NOT NULL,
    is_private BOOLEAN NOT NULL DEFAULT FALSE,
    invite_code CHAR(8) UNIQUE,
    round_number INT NOT NULL DEFAULT 1,
    turn_order JSON NOT NULL,
    current_turn_index INT NOT NULL DEFAULT 0,
    turn_started_at DATETIME,
    winner_id BIGINT,
    created_by_id BIGINT NOT NULL,
    version INT NOT NULL DEFAULT 1,
    ended_reason VARCHAR(32),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    finished_at DATETIME,
    FOREIGN KEY (winner_id) REFERENCES users(id) ON DELETE SET NULL,
    FOREIGN KEY (created_by_id) REFERENCES users(id)
);

CREATE TABLE game_players (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    game_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    seat ENUM('NORTH', 'EAST', 'SOUTH', 'WEST') NOT NULL,
    pieces_removed TINYINT NOT NULL DEFAULT 0,
    is_eliminated BOOLEAN NOT NULL DEFAULT FALSE,
    has_placed_this_turn BOOLEAN NOT NULL DEFAULT FALSE,
    joined_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE (game_id, user_id),
    UNIQUE (game_id, seat)
);

CREATE TABLE pieces (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    game_id BIGINT NOT NULL,
    game_player_id BIGINT NOT NULL,
    type ENUM('VAMPIRE', 'WEREWOLF', 'GHOST') NOT NULL,
    x TINYINT NOT NULL,
    y TINYINT NOT NULL,
    can_move BOOLEAN NOT NULL DEFAULT TRUE,
    ability_used BOOLEAN NOT NULL DEFAULT FALSE,
    is_on_board BOOLEAN NOT NULL DEFAULT TRUE,
    removed_at_round INT,
    FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE,
    FOREIGN KEY (game_player_id) REFERENCES game_players(id) ON DELETE CASCADE,
    INDEX idx_active_pieces (game_id, x, y, is_on_board)
);

CREATE TABLE moves (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    game_id BIGINT NOT NULL,
    game_player_id BIGINT NOT NULL,
    round_number INT NOT NULL,
    sequence_number INT NOT NULL,
    type ENUM('PLACE', 'MOVE', 'REMOVE', 'END_TURN', 'FORFEIT') NOT NULL,
    piece_id BIGINT,
    piece_type ENUM('VAMPIRE', 'WEREWOLF', 'GHOST'),
    from_x TINYINT,
    from_y TINYINT,
    to_x TINYINT,
    to_y TINYINT,
    ability_used BOOLEAN DEFAULT FALSE,
    target_piece_id BIGINT,
    result ENUM('NONE', 'CAPTURED', 'MUTUAL_DESTRUCTION') NOT NULL DEFAULT 'NONE',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE,
    FOREIGN KEY (game_player_id) REFERENCES game_players(id),
    FOREIGN KEY (piece_id) REFERENCES pieces(id) ON DELETE SET NULL,
    FOREIGN KEY (target_piece_id) REFERENCES pieces(id) ON DELETE SET NULL,
    INDEX idx_game_history (game_id, sequence_number)
);