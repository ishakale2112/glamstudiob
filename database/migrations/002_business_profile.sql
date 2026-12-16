BEGIN;
CREATE TABLE business_profile (
    business_id BIGSERIAL PRIMARY KEY,
    owner_id BIGINT NOT NULL UNIQUE
        REFERENCES users(user_id),

    business_name VARCHAR(150) NOT NULL,
    owner_name VARCHAR(100) NOT NULL,
    tagline VARCHAR(255),
    about_business TEXT,
    experience_years INTEGER DEFAULT 0
        CHECK (experience_years >= 0),

    logo_url TEXT,
    profile_image_url TEXT,
    cover_image_url TEXT,

    business_email VARCHAR(255),
    business_phone VARCHAR(15),
    whatsapp_number VARCHAR(15),
    studio_address TEXT,
    city VARCHAR(100),
    pincode VARCHAR(10),

    instagram_url TEXT,
    facebook_url TEXT,
    youtube_url TEXT,

    advance_percentage NUMERIC(5,2) DEFAULT 0
        CHECK (advance_percentage BETWEEN 0 AND 100),

    cancellation_policy TEXT,
    privacy_policy TEXT,
    terms_and_conditions TEXT,
    timezone VARCHAR(50) DEFAULT 'Asia/Kolkata',

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

COMMIT;