BEGIN;
CREATE TABLE website_visitors (
    visitor_id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) NOT NULL,
    privacy_consent BOOLEAN NOT NULL
        CHECK (privacy_consent = TRUE),
    marketing_consent BOOLEAN NOT NULL DEFAULT FALSE,
    consent_version VARCHAR(20) NOT NULL,
    visitor_source VARCHAR(50) DEFAULT 'website',
    visited_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE visitor_sessions (
    visitor_session_id BIGSERIAL PRIMARY KEY,

    visitor_id BIGINT NOT NULL
        REFERENCES website_visitors(visitor_id)
        ON DELETE CASCADE,

    session_token_hash TEXT NOT NULL UNIQUE,

    session_start TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    session_end TIMESTAMPTZ,
    last_activity TIMESTAMPTZ DEFAULT NOW(),
    expires_at TIMESTAMPTZ NOT NULL,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    CHECK (expires_at > session_start),
    CHECK (session_end IS NULL OR session_end >= session_start)
);

CREATE TABLE customers (
    customer_id BIGSERIAL PRIMARY KEY,

    visitor_id BIGINT
        REFERENCES website_visitors(visitor_id)
        ON DELETE SET NULL,

    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) NOT NULL,
    email VARCHAR(255),

    address TEXT,
    city VARCHAR(100),
    pincode VARCHAR(10),

    preferences TEXT,
    notes TEXT,

    customer_source VARCHAR(30) DEFAULT 'website'
        CHECK (customer_source IN (
            'website',
            'whatsapp',
            'instagram',
            'phone',
            'referral',
            'walk_in'
        )),

    created_by BIGINT
        REFERENCES users(user_id)
        ON DELETE SET NULL,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);
COMMIT;