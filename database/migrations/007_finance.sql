BEGIN;
CREATE TABLE quotations (
    quotation_id BIGSERIAL PRIMARY KEY,

    booking_id BIGINT NOT NULL
        REFERENCES bookings(booking_id)
        ON DELETE RESTRICT,

    quotation_number VARCHAR(30) NOT NULL UNIQUE,

    version_number INTEGER NOT NULL DEFAULT 1
        CHECK (version_number > 0),

    subtotal NUMERIC(14,2) NOT NULL
        CHECK (subtotal >= 0),

    travel_charge NUMERIC(10,2) NOT NULL DEFAULT 0
        CHECK (travel_charge >= 0),

    additional_charge NUMERIC(10,2) NOT NULL DEFAULT 0
        CHECK (additional_charge >= 0),

    discount_amount NUMERIC(14,2) NOT NULL DEFAULT 0
        CHECK (discount_amount >= 0),

    total_amount NUMERIC(14,2)
        GENERATED ALWAYS AS (
            subtotal + travel_charge
            + additional_charge - discount_amount
        ) STORED,

    advance_required NUMERIC(14,2) NOT NULL DEFAULT 0
        CHECK (advance_required >= 0),

    quotation_status VARCHAR(20) NOT NULL DEFAULT 'draft'
        CHECK (quotation_status IN (
            'draft',
            'sent',
            'accepted',
            'rejected',
            'expired',
            'superseded'
        )),

    valid_until TIMESTAMPTZ,
    accepted_at TIMESTAMPTZ,

    notes TEXT,
    terms_and_conditions TEXT,
    pdf_url TEXT,

    created_by BIGINT REFERENCES users(user_id),
    updated_by BIGINT REFERENCES users(user_id),

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),

    UNIQUE (booking_id, version_number),
    UNIQUE (quotation_id, booking_id),

    CHECK (
        discount_amount <=
        subtotal + travel_charge + additional_charge
    ),

    CHECK (
        advance_required <=
        subtotal + travel_charge
        + additional_charge - discount_amount
    ),

    CHECK (
        quotation_status <> 'accepted'
        OR accepted_at IS NOT NULL
    )
);

CREATE UNIQUE INDEX idx_one_accepted_quotation
ON quotations(booking_id)
WHERE quotation_status = 'accepted';

CREATE TABLE payments (
    payment_id BIGSERIAL PRIMARY KEY,

    booking_id BIGINT NOT NULL
        REFERENCES bookings(booking_id)
        ON DELETE RESTRICT,

    quotation_id BIGINT NOT NULL,

    payment_number VARCHAR(30) NOT NULL UNIQUE,

    amount NUMERIC(14,2) NOT NULL
        CHECK (amount > 0),

    payment_type VARCHAR(20) NOT NULL
        CHECK (payment_type IN (
            'advance',
            'balance',
            'full_payment',
            'refund'
        )),

    payment_method VARCHAR(30) NOT NULL
        CHECK (payment_method IN (
            'cash',
            'upi',
            'bank_transfer',
            'card',
            'payment_gateway'
        )),

    transaction_reference VARCHAR(150) UNIQUE,

    payment_status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (payment_status IN (
            'pending',
            'verified',
            'failed',
            'cancelled'
        )),

    original_payment_id BIGINT,

    payment_date TIMESTAMPTZ,
    payment_proof_url TEXT,
    remarks TEXT,

    recorded_by BIGINT REFERENCES users(user_id),
    verified_by BIGINT REFERENCES users(user_id),
    verified_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),

    UNIQUE (payment_id, booking_id),

    FOREIGN KEY (quotation_id, booking_id)
        REFERENCES quotations(quotation_id, booking_id),

    FOREIGN KEY (original_payment_id, booking_id)
        REFERENCES payments(payment_id, booking_id),

    CHECK (
        (payment_type = 'refund'
         AND original_payment_id IS NOT NULL)
        OR
        (payment_type <> 'refund'
         AND original_payment_id IS NULL)
    ),

    CHECK (
        original_payment_id IS NULL
        OR original_payment_id <> payment_id
    ),

    CHECK (
        payment_status <> 'verified'
        OR (
            payment_date IS NOT NULL
            AND verified_at IS NOT NULL
        )
    )
);

CREATE TABLE invoices (
    invoice_id BIGSERIAL PRIMARY KEY,

    booking_id BIGINT NOT NULL UNIQUE
        REFERENCES bookings(booking_id)
        ON DELETE RESTRICT,

    quotation_id BIGINT NOT NULL,

    invoice_number VARCHAR(30) NOT NULL UNIQUE,

    invoice_date DATE NOT NULL DEFAULT CURRENT_DATE,
    due_date DATE,

    business_name VARCHAR(150) NOT NULL,
    business_address TEXT,
    business_phone VARCHAR(15),

    customer_name VARCHAR(100) NOT NULL,
    customer_phone VARCHAR(15),
    customer_address TEXT,

    subtotal NUMERIC(14,2) NOT NULL
        CHECK (subtotal >= 0),

    travel_charge NUMERIC(10,2) NOT NULL DEFAULT 0
        CHECK (travel_charge >= 0),

    additional_charge NUMERIC(10,2) NOT NULL DEFAULT 0
        CHECK (additional_charge >= 0),

    discount_amount NUMERIC(14,2) NOT NULL DEFAULT 0
        CHECK (discount_amount >= 0),

    total_amount NUMERIC(14,2)
        GENERATED ALWAYS AS (
            subtotal + travel_charge
            + additional_charge - discount_amount
        ) STORED,

    invoice_status VARCHAR(20) NOT NULL DEFAULT 'draft'
        CHECK (invoice_status IN (
            'draft',
            'issued',
            'cancelled'
        )),

    invoice_pdf_url TEXT,
    notes TEXT,
    issued_at TIMESTAMPTZ,

    generated_by BIGINT REFERENCES users(user_id),

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),

    FOREIGN KEY (quotation_id, booking_id)
        REFERENCES quotations(quotation_id, booking_id),

    CHECK (
        discount_amount <=
        subtotal + travel_charge + additional_charge
    ),

    CHECK (
        due_date IS NULL OR due_date >= invoice_date
    ),

    CHECK (
        invoice_status <> 'issued'
        OR issued_at IS NOT NULL
    )
);

CREATE TABLE expenses (
    expense_id BIGSERIAL PRIMARY KEY,

    booking_id BIGINT
        REFERENCES bookings(booking_id)
        ON DELETE RESTRICT,

    batch_id BIGINT
        REFERENCES product_batches(batch_id)
        ON DELETE RESTRICT,

    expense_category VARCHAR(100) NOT NULL,
    expense_title VARCHAR(150) NOT NULL,
    description TEXT,

    amount NUMERIC(14,2) NOT NULL
        CHECK (amount > 0),

    expense_date DATE NOT NULL DEFAULT CURRENT_DATE,

    payment_method VARCHAR(30)
        CHECK (payment_method IN (
            'cash',
            'upi',
            'card',
            'bank_transfer',
            'other'
        )),

    vendor_name VARCHAR(150),
    receipt_url TEXT,
    notes TEXT,

    recorded_by BIGINT REFERENCES users(user_id),
    updated_by BIGINT REFERENCES users(user_id),

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);
COMMIT;
