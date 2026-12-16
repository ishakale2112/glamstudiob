BEGIN;

CREATE TABLE categories (
    category_id BIGSERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    image_url TEXT,
    display_order INTEGER DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_by BIGINT REFERENCES users(user_id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE services (
    service_id BIGSERIAL PRIMARY KEY,

    category_id BIGINT NOT NULL
        REFERENCES categories(category_id)
        ON DELETE RESTRICT,

    service_name VARCHAR(150) NOT NULL,
    description TEXT,

    price NUMERIC(10,2) NOT NULL
        CHECK (price >= 0),

    duration_minutes INTEGER NOT NULL
        CHECK (duration_minutes > 0),

    image_url TEXT,
    model_3d_url TEXT,
    video_url TEXT,

    is_featured BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    display_order INTEGER DEFAULT 0,

    created_by BIGINT REFERENCES users(user_id),
    updated_by BIGINT REFERENCES users(user_id),

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),

    UNIQUE (category_id, service_name)
);

CREATE TABLE packages (
    package_id BIGSERIAL PRIMARY KEY,

    package_name VARCHAR(150) NOT NULL UNIQUE,
    description TEXT,

    discount_percentage NUMERIC(5,2)
        NOT NULL DEFAULT 0
        CHECK (discount_percentage BETWEEN 0 AND 100),

    image_url TEXT,
    model_3d_url TEXT,
    video_url TEXT,

    is_customizable BOOLEAN DEFAULT TRUE,
    is_featured BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    display_order INTEGER DEFAULT 0,

    created_by BIGINT REFERENCES users(user_id),
    updated_by BIGINT REFERENCES users(user_id),

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE package_items (
    package_item_id BIGSERIAL PRIMARY KEY,

    package_id BIGINT NOT NULL
        REFERENCES packages(package_id)
        ON DELETE CASCADE,

    service_id BIGINT NOT NULL
        REFERENCES services(service_id)
        ON DELETE RESTRICT,

    quantity INTEGER NOT NULL DEFAULT 1
        CHECK (quantity > 0),

    is_optional BOOLEAN NOT NULL DEFAULT FALSE,
    display_order INTEGER DEFAULT 0,

    created_at TIMESTAMPTZ DEFAULT NOW(),

    UNIQUE (package_id, service_id)
);

COMMIT;