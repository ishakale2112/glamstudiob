BEGIN;
CREATE TABLE chatbot_intents (
    intent_id BIGSERIAL PRIMARY KEY,

    intent_name VARCHAR(100) NOT NULL UNIQUE,

    intent_category VARCHAR(100) NOT NULL,

    description TEXT,

    training_patterns JSONB NOT NULL DEFAULT '[]',

    responses JSONB NOT NULL DEFAULT '[]',

    keywords TEXT[],

    language VARCHAR(20) NOT NULL DEFAULT 'en',

    confidence_threshold NUMERIC(4,3)
        NOT NULL DEFAULT 0.700
        CHECK (
            confidence_threshold BETWEEN 0 AND 1
        ),

    priority INTEGER DEFAULT 0,

    requires_professional_help BOOLEAN
        NOT NULL DEFAULT FALSE,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    is_approved BOOLEAN NOT NULL DEFAULT FALSE,

    created_by BIGINT REFERENCES users(user_id),
    updated_by BIGINT REFERENCES users(user_id),

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),

    CHECK (
        JSONB_TYPEOF(training_patterns) = 'array'
    ),

    CHECK (
        JSONB_TYPEOF(responses) = 'array'
    )
);


COMMIT;
