BEGIN;
CREATE TABLE reference_images (
    reference_id BIGSERIAL PRIMARY KEY,

    booking_id BIGINT NOT NULL
        REFERENCES bookings(booking_id)
        ON DELETE CASCADE,

    image_url TEXT NOT NULL,

    reference_type VARCHAR(30) NOT NULL
        CHECK (reference_type IN (
            'makeup',
            'hairstyle',
            'outfit',
            'jewellery',
            'other'
        )),

    description TEXT,
    file_name VARCHAR(255),

    file_size_bytes BIGINT
        CHECK (file_size_bytes > 0),

    uploaded_by BIGINT REFERENCES users(user_id),

    uploaded_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE products (
    product_id BIGSERIAL PRIMARY KEY,

    product_name VARCHAR(150) NOT NULL,
    brand_name VARCHAR(100) NOT NULL,
    category VARCHAR(100) NOT NULL,

    description TEXT,
    ingredients TEXT,
    usage_instructions TEXT,

    unit VARCHAR(20) NOT NULL
        CHECK (unit IN (
            'ml',
            'g',
            'pcs'
        )),

    reorder_level NUMERIC(12,3) NOT NULL DEFAULT 0
        CHECK (reorder_level >= 0),

    image_url TEXT,
    model_3d_url TEXT,
    product_website_url TEXT,

    is_featured BOOLEAN NOT NULL DEFAULT FALSE,
    is_published BOOLEAN NOT NULL DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    display_order INTEGER DEFAULT 0,

    created_by BIGINT REFERENCES users(user_id),
    updated_by BIGINT REFERENCES users(user_id),

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE product_batches (
    batch_id BIGSERIAL PRIMARY KEY,

    product_id BIGINT NOT NULL
        REFERENCES products(product_id)
        ON DELETE RESTRICT,

    batch_number VARCHAR(100) NOT NULL,

    supplier_name VARCHAR(150),

    purchase_date DATE NOT NULL,

    manufacturing_date DATE,
    expiry_date DATE,
    opened_date DATE,

    pao_months INTEGER
        CHECK (pao_months > 0),

    purchase_cost NUMERIC(12,2) NOT NULL
        CHECK (purchase_cost >= 0),

    invoice_url TEXT,

    storage_location VARCHAR(150),
    notes TEXT,

    created_by BIGINT REFERENCES users(user_id),
    updated_by BIGINT REFERENCES users(user_id),

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),

    UNIQUE (product_id, batch_number),

    CHECK (
        manufacturing_date IS NULL
        OR manufacturing_date <= purchase_date
    ),

    CHECK (
        expiry_date IS NULL
        OR expiry_date >= purchase_date
    ),

    CHECK (
        opened_date IS NULL
        OR opened_date >= purchase_date
    )
);

CREATE TABLE inventory_transactions (
    transaction_id BIGSERIAL PRIMARY KEY,

    batch_id BIGINT NOT NULL
        REFERENCES product_batches(batch_id)
        ON DELETE RESTRICT,

    booking_id BIGINT
        REFERENCES bookings(booking_id)
        ON DELETE RESTRICT,

    transaction_type VARCHAR(30) NOT NULL
        CHECK (transaction_type IN (
            'purchase',
            'usage',
            'wastage',
            'adjustment_in',
            'adjustment_out'
        )),

    quantity NUMERIC(12,3) NOT NULL
        CHECK (quantity > 0),

    transaction_date TIMESTAMPTZ NOT NULL
        DEFAULT NOW(),

    reason TEXT,
    notes TEXT,

    recorded_by BIGINT NOT NULL
        REFERENCES users(user_id),

    created_at TIMESTAMPTZ DEFAULT NOW()
);

COMMIT;
