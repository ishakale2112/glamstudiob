BEGIN;
CREATE TABLE reviews (
    review_id BIGSERIAL PRIMARY KEY,

    booking_id BIGINT NOT NULL UNIQUE
        REFERENCES bookings(booking_id)
        ON DELETE RESTRICT,

    rating INTEGER NOT NULL
        CHECK (rating BETWEEN 1 AND 5),

    review_title VARCHAR(150),
    review_text TEXT,

    customer_display_name VARCHAR(100),
    customer_image_url TEXT,

    owner_response TEXT,
    responded_at TIMESTAMPTZ,

    consent_confirmed BOOLEAN NOT NULL DEFAULT FALSE,
    is_featured BOOLEAN NOT NULL DEFAULT FALSE,
    is_published BOOLEAN NOT NULL DEFAULT FALSE,

    moderation_status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (moderation_status IN (
            'pending',
            'approved',
            'rejected'
        )),

    moderated_by BIGINT REFERENCES users(user_id),

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),

    CHECK (
        NOT is_published
        OR (
            consent_confirmed = TRUE
            AND moderation_status = 'approved'
        )
    )
);

CREATE TABLE website_content (
    content_id BIGSERIAL PRIMARY KEY,

    page_name VARCHAR(100) NOT NULL,
    section_name VARCHAR(100) NOT NULL,
    content_key VARCHAR(100) NOT NULL,

    title VARCHAR(255),
    subtitle VARCHAR(255),
    description TEXT,

    image_url TEXT,
    video_url TEXT,
    model_3d_url TEXT,

    button_text VARCHAR(100),
    button_link TEXT,

    content_data JSONB NOT NULL DEFAULT '{}',
    animation_settings JSONB NOT NULL DEFAULT '{}',
    style_settings JSONB NOT NULL DEFAULT '{}',

    display_order INTEGER DEFAULT 0,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    is_published BOOLEAN NOT NULL DEFAULT FALSE,

    published_at TIMESTAMPTZ,

    created_by BIGINT REFERENCES users(user_id),
    updated_by BIGINT REFERENCES users(user_id),

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),

    UNIQUE (
        page_name,
        section_name,
        content_key
    )
);

CREATE TABLE media_assets (
    asset_id BIGSERIAL PRIMARY KEY,

    asset_name VARCHAR(255) NOT NULL,
    original_file_name VARCHAR(255),

    asset_type VARCHAR(30) NOT NULL
        CHECK (asset_type IN (
            'image',
            'video',
            '3d_model',
            'pdf',
            'document',
            'other'
        )),

    file_url TEXT NOT NULL,
    storage_key TEXT NOT NULL UNIQUE,
    thumbnail_url TEXT,

    file_format VARCHAR(30),
    mime_type VARCHAR(100),

    file_size_bytes BIGINT
        CHECK (file_size_bytes > 0),

    width INTEGER CHECK (width > 0),
    height INTEGER CHECK (height > 0),

    alt_text VARCHAR(255),
    description TEXT,

    visibility VARCHAR(20) NOT NULL DEFAULT 'private'
        CHECK (visibility IN (
            'public',
            'private'
        )),

    consent_confirmed BOOLEAN NOT NULL DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    uploaded_by BIGINT REFERENCES users(user_id),

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),

    CHECK (
        visibility <> 'public'
        OR consent_confirmed = TRUE
    )
);
COMMIT;
