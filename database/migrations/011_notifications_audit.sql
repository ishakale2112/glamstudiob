BEGIN;
CREATE TABLE notifications (
    notification_id BIGSERIAL PRIMARY KEY,

    user_id BIGINT NOT NULL
        REFERENCES users(user_id)
        ON DELETE CASCADE,

    notification_type VARCHAR(50) NOT NULL,

    title VARCHAR(150) NOT NULL,
    message TEXT NOT NULL,

    priority VARCHAR(20) NOT NULL DEFAULT 'normal'
        CHECK (priority IN (
            'low',
            'normal',
            'high',
            'urgent'
        )),

    reference_type VARCHAR(50),
    reference_id BIGINT,

    action_url TEXT,

    deduplication_key VARCHAR(255),

    is_read BOOLEAN NOT NULL DEFAULT FALSE,

    scheduled_at TIMESTAMPTZ DEFAULT NOW(),
    read_at TIMESTAMPTZ,
    expires_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ DEFAULT NOW(),

    UNIQUE (user_id, deduplication_key),

    CHECK (
        NOT is_read OR read_at IS NOT NULL
    )
);

CREATE TABLE audit_logs (
    audit_id BIGSERIAL PRIMARY KEY,

    user_id BIGINT
        REFERENCES users(user_id)
        ON DELETE SET NULL,

    action_type VARCHAR(30) NOT NULL
        CHECK (action_type IN (
            'create',
            'update',
            'delete',
            'login',
            'logout',
            'export',
            'publish',
            'unpublish',
            'approve',
            'reject',
            'other'
        )),

    module_name VARCHAR(100) NOT NULL,

    table_name VARCHAR(100),
    record_id BIGINT,

    old_data JSONB,
    new_data JSONB,

    description TEXT,

    request_id VARCHAR(100),
    user_agent TEXT,

    action_status VARCHAR(20) NOT NULL DEFAULT 'success'
        CHECK (action_status IN (
            'success',
            'failed'
        )),

    created_at TIMESTAMPTZ DEFAULT NOW()
);
COMMIT;