BEGIN;

-- Table 1: Roles
CREATE TABLE roles (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(30) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),

    CHECK (role_name IN ('owner', 'admin'))
);CREATE TABLE roles (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(30) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),

    CHECK (role_name IN ('owner', 'admin'))
);

-- Insert default roles
INSERT INTO roles (role_name, description)
VALUES
('owner', 'Complete business access'),
('admin', 'Authorized business management access');

-- Table 2: Users
CREATE TABLE users (
    user_id BIGSERIAL PRIMARY KEY,
    role_id INTEGER NOT NULL REFERENCES roles(role_id),

    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(15),

    password_hash TEXT,
    google_id VARCHAR(255) UNIQUE,
    profile_image TEXT,

    email_verified BOOLEAN NOT NULL DEFAULT FALSE,

    status VARCHAR(20) NOT NULL DEFAULT 'invited'
        CHECK (status IN ('invited', 'active', 'inactive')),

    created_by BIGINT REFERENCES users(user_id),

    last_login TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (
        status <> 'active'
        OR password_hash IS NOT NULL
        OR google_id IS NOT NULL
    )
);

CREATE UNIQUE INDEX idx_users_email
ON users(LOWER(email));

-- Email index
CREATE UNIQUE INDEX idx_users_email
ON users(LOWER(email));

-- Table 3: User Permissions
CREATE TABLE user_permissions (
    permission_id BIGSERIAL PRIMARY KEY,

    user_id BIGINT NOT NULL
        REFERENCES users(user_id)
        ON DELETE CASCADE,

    module_name VARCHAR(50) NOT NULL,

    can_view BOOLEAN NOT NULL DEFAULT FALSE,
    can_create BOOLEAN NOT NULL DEFAULT FALSE,
    can_edit BOOLEAN NOT NULL DEFAULT FALSE,
    can_delete BOOLEAN NOT NULL DEFAULT FALSE,
    can_export BOOLEAN NOT NULL DEFAULT FALSE,

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),

    UNIQUE (user_id, module_name)
);

-- Table 4: Password Reset Tokens
CREATE TABLE password_reset_tokens (
    reset_id BIGSERIAL PRIMARY KEY,

    user_id BIGINT NOT NULL
        REFERENCES users(user_id)
        ON DELETE CASCADE,

    token_hash TEXT NOT NULL UNIQUE,
    expires_at TIMESTAMPTZ NOT NULL,
    used_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (expires_at > created_at)
);

-- Table 5: User Sessions
CREATE TABLE user_sessions (
    session_id BIGSERIAL PRIMARY KEY,

    user_id BIGINT NOT NULL
        REFERENCES users(user_id)
        ON DELETE CASCADE,

    refresh_token_hash TEXT NOT NULL UNIQUE,

    user_agent TEXT,
    expires_at TIMESTAMPTZ NOT NULL,
    revoked_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (expires_at > created_at)
);

-- Table 6: Login History
CREATE TABLE login_history (
    login_id BIGSERIAL PRIMARY KEY,

    user_id BIGINT
        REFERENCES users(user_id)
        ON DELETE SET NULL,

    login_method VARCHAR(20) NOT NULL
        CHECK (login_method IN ('google', 'password')),

    login_status VARCHAR(20) NOT NULL
        CHECK (login_status IN ('success', 'failed')),

    failure_reason VARCHAR(100),
    user_agent TEXT,

    login_time TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMIT;