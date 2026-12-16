BEGIN;
CREATE TABLE bookings (
    booking_id BIGSERIAL PRIMARY KEY,

    booking_number VARCHAR(30) NOT NULL UNIQUE,

    customer_id BIGINT NOT NULL
        REFERENCES customers(customer_id)
        ON DELETE RESTRICT,

    package_id BIGINT
        REFERENCES packages(package_id)
        ON DELETE SET NULL,

    event_type VARCHAR(100) NOT NULL,
    event_date DATE NOT NULL,

    start_time TIMESTAMPTZ,
    end_time TIMESTAMPTZ,
    ready_by TIMESTAMPTZ,

    number_of_people INTEGER NOT NULL DEFAULT 1
        CHECK (number_of_people > 0),

    location_type VARCHAR(20) NOT NULL
        CHECK (location_type IN (
            'studio',
            'doorstep'
        )),

    venue_address TEXT,
    city VARCHAR(100),
    pincode VARCHAR(10),

    travel_minutes INTEGER NOT NULL DEFAULT 0
        CHECK (travel_minutes >= 0),

    buffer_minutes INTEGER NOT NULL DEFAULT 0
        CHECK (buffer_minutes >= 0),

    special_requests TEXT,
    owner_notes TEXT,

    booking_source VARCHAR(30) NOT NULL DEFAULT 'website'
        CHECK (booking_source IN (
            'website',
            'whatsapp',
            'instagram',
            'phone',
            'walk_in',
            'referral'
        )),

    booking_status VARCHAR(30) NOT NULL DEFAULT 'requested'
        CHECK (booking_status IN (
            'requested',
            'approved',
            'awaiting_advance',
            'confirmed',
            'in_progress',
            'completed',
            'cancelled',
            'rejected',
            'expired'
        )),

    reservation_expires_at TIMESTAMPTZ,
    cancellation_reason TEXT,

    created_by BIGINT REFERENCES users(user_id),
    updated_by BIGINT REFERENCES users(user_id),

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),

    CHECK (
        (start_time IS NULL AND end_time IS NULL)
        OR
        (start_time IS NOT NULL
         AND end_time IS NOT NULL
         AND end_time > start_time)
    ),

    CHECK (
        ready_by IS NULL
        OR end_time IS NULL
        OR end_time <= ready_by
    ),

    CHECK (
        booking_status NOT IN (
            'approved',
            'awaiting_advance',
            'confirmed',
            'in_progress',
            'completed'
        )
        OR
        (start_time IS NOT NULL AND end_time IS NOT NULL)
    )
);

CREATE TABLE booking_items (
    booking_item_id BIGSERIAL PRIMARY KEY,

    booking_id BIGINT NOT NULL
        REFERENCES bookings(booking_id)
        ON DELETE CASCADE,

    service_id BIGINT NOT NULL
        REFERENCES services(service_id)
        ON DELETE RESTRICT,

    look_id BIGINT
        REFERENCES makeup_looks(look_id)
        ON DELETE SET NULL,

    service_name VARCHAR(150) NOT NULL,
    recipient_name VARCHAR(100),

    quantity INTEGER NOT NULL DEFAULT 1
        CHECK (quantity > 0),

    unit_price NUMERIC(10,2) NOT NULL
        CHECK (unit_price >= 0),

    duration_minutes INTEGER NOT NULL
        CHECK (duration_minutes > 0),

    total_price NUMERIC(14,2)
        GENERATED ALWAYS AS (
            quantity * unit_price
        ) STORED,

    sequence_number INTEGER NOT NULL DEFAULT 1
        CHECK (sequence_number > 0),

    special_instructions TEXT,

    created_at TIMESTAMPTZ DEFAULT NOW(),

    UNIQUE (booking_id, sequence_number)
);

CREATE TABLE booking_history (
    history_id BIGSERIAL PRIMARY KEY,

    booking_id BIGINT NOT NULL
        REFERENCES bookings(booking_id)
        ON DELETE RESTRICT,

    action_type VARCHAR(30) NOT NULL
        CHECK (action_type IN (
            'created',
            'status_changed',
            'rescheduled',
            'updated',
            'cancelled'
        )),

    old_status VARCHAR(30),
    new_status VARCHAR(30),

    old_start_time TIMESTAMPTZ,
    new_start_time TIMESTAMPTZ,

    old_end_time TIMESTAMPTZ,
    new_end_time TIMESTAMPTZ,

    old_data JSONB,
    new_data JSONB,

    remarks TEXT,

    changed_by BIGINT
        REFERENCES users(user_id)
        ON DELETE SET NULL,

    changed_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE availability (
    availability_id BIGSERIAL PRIMARY KEY,

    business_id BIGINT NOT NULL
        REFERENCES business_profile(business_id)
        ON DELETE RESTRICT,

    entry_type VARCHAR(20) NOT NULL
        CHECK (entry_type IN (
            'working',
            'blocked'
        )),

    day_of_week INTEGER
        CHECK (day_of_week BETWEEN 0 AND 6),

    specific_date DATE,

    start_time TIME NOT NULL,
    end_time TIME NOT NULL,

    reason TEXT,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_by BIGINT REFERENCES users(user_id),
    updated_by BIGINT REFERENCES users(user_id),

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),

    CHECK (end_time > start_time),

    CHECK (
        (day_of_week IS NOT NULL AND specific_date IS NULL)
        OR
        (day_of_week IS NULL AND specific_date IS NOT NULL)
    )
);
ALTER TABLE bookings
ADD CONSTRAINT prevent_overlapping_bookings

EXCLUDE USING GIST (
    tstzrange(start_time, end_time, '[)') WITH &&
)

WHERE (
    booking_status IN (
        'approved',
        'awaiting_advance',
        'confirmed',
        'in_progress'
    )
);
COMMIT;
