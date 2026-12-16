BEGIN;

CREATE TABLE makeup_looks (
    look_id BIGSERIAL PRIMARY KEY,

    category_id BIGINT
        REFERENCES categories(category_id)
        ON DELETE RESTRICT,

    service_id BIGINT
        REFERENCES services(service_id)
        ON DELETE SET NULL,

    look_name VARCHAR(150) NOT NULL,
    description TEXT,

    makeup_style VARCHAR(100),
    occasion VARCHAR(100),

    cover_image_url TEXT,
    model_3d_url TEXT,

    is_featured BOOLEAN NOT NULL DEFAULT FALSE,
    is_published BOOLEAN NOT NULL DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    display_order INTEGER DEFAULT 0,

    created_by BIGINT REFERENCES users(user_id),
    updated_by BIGINT REFERENCES users(user_id),

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE look_images (
    image_id BIGSERIAL PRIMARY KEY,

    look_id BIGINT NOT NULL
        REFERENCES makeup_looks(look_id)
        ON DELETE CASCADE,

    media_url TEXT NOT NULL,

    media_type VARCHAR(20) NOT NULL DEFAULT 'image'
        CHECK (media_type IN (
            'image',
            'video',
            '3d_model'
        )),

    caption TEXT,
    alt_text VARCHAR(255),

    consent_confirmed BOOLEAN NOT NULL DEFAULT FALSE,
    is_published BOOLEAN NOT NULL DEFAULT FALSE,

    display_order INTEGER DEFAULT 0,

    uploaded_by BIGINT REFERENCES users(user_id),
    uploaded_at TIMESTAMPTZ DEFAULT NOW(),

    CHECK (NOT is_published OR consent_confirmed)
);

CREATE TABLE portfolio (
    portfolio_id BIGSERIAL PRIMARY KEY,

    business_id BIGINT NOT NULL
        REFERENCES business_profile(business_id)
        ON DELETE RESTRICT,

    category_id BIGINT
        REFERENCES categories(category_id)
        ON DELETE SET NULL,

    look_id BIGINT
        REFERENCES makeup_looks(look_id)
        ON DELETE SET NULL,

    title VARCHAR(150) NOT NULL,
    description TEXT,

    event_type VARCHAR(100),
    event_date DATE,
    location VARCHAR(150),

    cover_image_url TEXT,

    consent_confirmed BOOLEAN NOT NULL DEFAULT FALSE,
    is_featured BOOLEAN NOT NULL DEFAULT FALSE,
    is_published BOOLEAN NOT NULL DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    display_order INTEGER DEFAULT 0,

    created_by BIGINT REFERENCES users(user_id),
    updated_by BIGINT REFERENCES users(user_id),

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),

    CHECK (NOT is_published OR consent_confirmed)
);

CREATE TABLE portfolio_media (
    media_id BIGSERIAL PRIMARY KEY,

    portfolio_id BIGINT NOT NULL
        REFERENCES portfolio(portfolio_id)
        ON DELETE CASCADE,

    media_type VARCHAR(20) NOT NULL
        CHECK (media_type IN (
            'image',
            'video',
            '3d_model'
        )),

    media_url TEXT NOT NULL,
    thumbnail_url TEXT,

    file_name VARCHAR(255),
    file_format VARCHAR(20),

    caption TEXT,
    alt_text VARCHAR(255),

    file_size_bytes BIGINT
        CHECK (file_size_bytes >= 0),

    consent_confirmed BOOLEAN NOT NULL DEFAULT FALSE,
    is_published BOOLEAN NOT NULL DEFAULT FALSE,

    display_order INTEGER DEFAULT 0,

    uploaded_by BIGINT REFERENCES users(user_id),
    uploaded_at TIMESTAMPTZ DEFAULT NOW(),

    CHECK (NOT is_published OR consent_confirmed)
);


COMMIT;
