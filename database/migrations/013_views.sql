BEGIN;
CREATE VIEW vw_package_details AS
SELECT
    p.package_id,
    p.package_name,
    p.description,
    p.discount_percentage,
    p.image_url,
    p.model_3d_url,
    p.is_active,

    COUNT(pi.package_item_id) AS total_services,

    SUM(s.price * pi.quantity) AS original_price,

    ROUND(
        SUM(s.price * pi.quantity)
        * (1 - p.discount_percentage / 100),
        2
    ) AS final_price,

    SUM(
        s.duration_minutes * pi.quantity
    ) AS total_duration_minutes

FROM packages p

JOIN package_items pi
    ON p.package_id = pi.package_id

JOIN services s
    ON pi.service_id = s.service_id

WHERE pi.is_optional = FALSE

GROUP BY p.package_id

HAVING BOOL_AND(s.is_active);

CREATE VIEW vw_available_looks AS
SELECT
    ml.look_id,
    ml.look_name,
    ml.description,
    ml.makeup_style,
    ml.occasion,
    ml.cover_image_url,
    ml.model_3d_url,
    ml.is_featured,
    ml.display_order,
    c.category_name,
    s.service_name,
    s.price,
    s.duration_minutes

FROM makeup_looks ml

LEFT JOIN categories c
    ON ml.category_id = c.category_id

LEFT JOIN services s
    ON ml.service_id = s.service_id

WHERE ml.is_active = TRUE
AND ml.is_published = TRUE
AND (ml.category_id IS NULL OR c.is_active = TRUE)
AND (ml.service_id IS NULL OR s.is_active = TRUE);

CREATE VIEW vw_published_portfolio AS
SELECT
    p.portfolio_id,
    p.title,
    p.description,
    p.event_type,
    p.event_date,
    p.location,
    p.cover_image_url,
    p.is_featured,
    p.display_order,
    c.category_name,
    ml.look_name,

    COUNT(pm.media_id) AS total_media

FROM portfolio p

LEFT JOIN categories c
    ON p.category_id = c.category_id

LEFT JOIN makeup_looks ml
    ON p.look_id = ml.look_id

LEFT JOIN portfolio_media pm
    ON p.portfolio_id = pm.portfolio_id
    AND pm.is_published = TRUE
    AND pm.consent_confirmed = TRUE

WHERE p.is_active = TRUE
AND p.is_published = TRUE
AND p.consent_confirmed = TRUE

GROUP BY
    p.portfolio_id,
    c.category_name,
    ml.look_name;

CREATE VIEW vw_booking_details AS
SELECT
    b.booking_id,
    b.booking_number,
    c.customer_id,
    c.full_name AS customer_name,
    c.phone,
    c.email,
    p.package_name,
    b.event_type,
    b.event_date,
    b.start_time,
    b.end_time,
    b.ready_by,
    b.number_of_people,
    b.location_type,
    b.venue_address,
    b.booking_source,
    b.booking_status,

    COUNT(bi.booking_item_id) AS total_services,

    COALESCE(
        SUM(bi.total_price), 0
    ) AS service_subtotal,

    COALESCE(
        SUM(bi.duration_minutes * bi.quantity), 0
    ) AS total_service_duration,

    b.created_at

FROM bookings b

JOIN customers c
    ON b.customer_id = c.customer_id

LEFT JOIN packages p
    ON b.package_id = p.package_id

LEFT JOIN booking_items bi
    ON b.booking_id = bi.booking_id

GROUP BY
    b.booking_id,
    c.customer_id,
    p.package_name;

CREATE VIEW vw_monthly_bookings AS
SELECT
    DATE_TRUNC(
        'month', event_date::timestamp
    )::date AS booking_month,

    COUNT(*) AS total_bookings,

    COUNT(*) FILTER (
        WHERE booking_status = 'requested'
    ) AS requested_bookings,

    COUNT(*) FILTER (
        WHERE booking_status = 'confirmed'
    ) AS confirmed_bookings,

    COUNT(*) FILTER (
        WHERE booking_status = 'completed'
    ) AS completed_bookings,

    COUNT(*) FILTER (
        WHERE booking_status = 'cancelled'
    ) AS cancelled_bookings,

    COUNT(*) FILTER (
        WHERE booking_status = 'rejected'
    ) AS rejected_bookings,

    SUM(number_of_people) FILTER (
        WHERE booking_status = 'completed'
    ) AS total_people_served

FROM bookings

GROUP BY 1;
CREATE VIEW vw_upcoming_bookings AS
SELECT
    b.booking_id,
    b.booking_number,
    c.full_name AS customer_name,
    c.phone,
    b.event_type,
    b.event_date,
    b.start_time,
    b.end_time,
    b.venue_address,
    b.booking_status

FROM bookings b

JOIN customers c
    ON b.customer_id = c.customer_id

WHERE b.end_time > NOW()

AND b.booking_status IN (
    'approved',
    'awaiting_advance',
    'confirmed'
);

CREATE VIEW vw_booking_payments AS
SELECT
    b.booking_id,
    b.booking_number,
    c.full_name AS customer_name,
    q.quotation_id,
    q.total_amount,
    q.advance_required,

    COALESCE(SUM(p.amount) FILTER (
        WHERE p.payment_status = 'verified'
        AND p.payment_type <> 'refund'
    ), 0) AS total_received,

    COALESCE(SUM(p.amount) FILTER (
        WHERE p.payment_status = 'verified'
        AND p.payment_type = 'refund'
    ), 0) AS total_refunded,

    q.total_amount -

    COALESCE(SUM(
        CASE
            WHEN p.payment_status = 'verified'
            AND p.payment_type = 'refund'
                THEN -p.amount

            WHEN p.payment_status = 'verified'
                THEN p.amount

            ELSE 0
        END
    ), 0) AS remaining_balance

FROM bookings b

JOIN customers c
    ON b.customer_id = c.customer_id

JOIN quotations q
    ON b.booking_id = q.booking_id
    AND q.quotation_status = 'accepted'

LEFT JOIN payments p
    ON b.booking_id = p.booking_id

GROUP BY
    b.booking_id,
    c.customer_id,
    q.quotation_id;

CREATE VIEW vw_monthly_revenue AS
SELECT
    DATE_TRUNC(
        'month',
        payment_date AT TIME ZONE 'Asia/Kolkata'
    )::date AS revenue_month,

    COUNT(*) AS total_transactions,

    COALESCE(SUM(amount) FILTER (
        WHERE payment_type = 'advance'
    ), 0) AS advance_received,

    COALESCE(SUM(amount) FILTER (
        WHERE payment_type = 'balance'
    ), 0) AS balance_received,

    COALESCE(SUM(amount) FILTER (
        WHERE payment_type = 'full_payment'
    ), 0) AS full_payments_received,

    COALESCE(SUM(amount) FILTER (
        WHERE payment_type = 'refund'
    ), 0) AS total_refunds,

    SUM(
        CASE
            WHEN payment_type = 'refund'
                THEN -amount
            ELSE amount
        END
    ) AS net_revenue

FROM payments

WHERE payment_status = 'verified'

GROUP BY 1;
CREATE VIEW vw_pending_payments AS
SELECT *
FROM vw_booking_payments
WHERE remaining_balance > 0;

CREATE VIEW vw_invoice_details AS
SELECT
    i.invoice_id,
    i.invoice_number,
    i.invoice_date,
    i.due_date,
    b.booking_number,
    i.customer_name,
    i.customer_phone,
    i.total_amount,
    i.invoice_status,
    i.invoice_pdf_url,

    COALESCE(SUM(
        CASE
            WHEN p.payment_status = 'verified'
            AND p.payment_type = 'refund'
                THEN -p.amount

            WHEN p.payment_status = 'verified'
                THEN p.amount

            ELSE 0
        END
    ), 0) AS amount_paid,

    i.total_amount - COALESCE(SUM(
        CASE
            WHEN p.payment_status = 'verified'
            AND p.payment_type = 'refund'
                THEN -p.amount

            WHEN p.payment_status = 'verified'
                THEN p.amount

            ELSE 0
        END
    ), 0) AS remaining_balance

FROM invoices i

JOIN bookings b
    ON i.booking_id = b.booking_id

LEFT JOIN payments p
    ON i.booking_id = p.booking_id

GROUP BY
    i.invoice_id,
    b.booking_number;

CREATE VIEW vw_batch_stock AS
SELECT
    pb.batch_id,
    pb.product_id,
    p.product_name,
    p.brand_name,
    p.unit,

    pb.batch_number,
    pb.purchase_date,
    pb.expiry_date,
    pb.opened_date,
    pb.pao_months,
    pb.purchase_cost,

    LEAST(
        pb.expiry_date,
        (
            pb.opened_date +
            MAKE_INTERVAL(months => pb.pao_months)
        )::date
    ) AS effective_expiry_date,

    COALESCE(SUM(
        CASE
            WHEN it.transaction_type IN (
                'purchase',
                'adjustment_in'
            )
                THEN it.quantity

            WHEN it.transaction_type IN (
                'usage',
                'wastage',
                'adjustment_out'
            )
                THEN -it.quantity

            ELSE 0
        END
    ), 0) AS current_stock

FROM product_batches pb

JOIN products p
    ON pb.product_id = p.product_id

LEFT JOIN inventory_transactions it
    ON pb.batch_id = it.batch_id

GROUP BY
    pb.batch_id,
    p.product_id;

CREATE VIEW vw_expiry_alerts AS
SELECT
    batch_id,
    product_id,
    product_name,
    brand_name,
    batch_number,
    current_stock,
    expiry_date,
    effective_expiry_date,

    effective_expiry_date -
    (NOW() AT TIME ZONE 'Asia/Kolkata')::date
        AS days_remaining,

    CASE
        WHEN effective_expiry_date IS NULL
            THEN 'unknown'

        WHEN effective_expiry_date <=
            (NOW() AT TIME ZONE 'Asia/Kolkata')::date
            THEN 'expired'

        WHEN effective_expiry_date <=
            (NOW() AT TIME ZONE 'Asia/Kolkata')::date + 30
            THEN 'expiring_soon'

        ELSE 'available'
    END AS expiry_status

FROM vw_batch_stock

WHERE current_stock > 0;

CREATE VIEW vw_product_stock AS
SELECT
    p.product_id,
    p.product_name,
    p.brand_name,
    p.category,
    p.unit,
    p.reorder_level,

    COALESCE(SUM(bs.current_stock), 0)
        AS total_stock,

    COALESCE(SUM(bs.current_stock) FILTER (
        WHERE bs.effective_expiry_date >
            (NOW() AT TIME ZONE 'Asia/Kolkata')::date
        AND bs.current_stock > 0
    ), 0) AS usable_stock,

    COALESCE(SUM(bs.current_stock) FILTER (
        WHERE bs.effective_expiry_date <=
            (NOW() AT TIME ZONE 'Asia/Kolkata')::date
        AND bs.current_stock > 0
    ), 0) AS expired_stock,

    COALESCE(SUM(bs.current_stock) FILTER (
        WHERE bs.effective_expiry_date IS NULL
        AND bs.current_stock > 0
    ), 0) AS unknown_expiry_stock

FROM products p

LEFT JOIN vw_batch_stock bs
    ON p.product_id = bs.product_id

GROUP BY p.product_id;

CREATE VIEW vw_low_stock_alerts AS
SELECT
    product_id,
    product_name,
    brand_name,
    category,
    unit,
    usable_stock,
    reorder_level,

    CASE
        WHEN usable_stock <= 0
            THEN 'out_of_stock'

        ELSE 'low_stock'
    END AS stock_status

FROM vw_product_stock

WHERE usable_stock <= reorder_level;

CREATE VIEW vw_public_products AS
SELECT
    product_id,
    product_name,
    brand_name,
    category,
    description,
    ingredients,
    usage_instructions,
    image_url,
    model_3d_url,
    product_website_url,
    is_featured,
    display_order

FROM products

WHERE is_active = TRUE
AND is_published = TRUE;

CREATE VIEW vw_monthly_product_usage AS
SELECT
    DATE_TRUNC(
        'month',
        it.transaction_date AT TIME ZONE 'Asia/Kolkata'
    )::date AS usage_month,

    p.product_id,
    p.product_name,
    p.brand_name,
    p.category,
    p.unit,

    COALESCE(SUM(it.quantity) FILTER (
        WHERE it.transaction_type = 'purchase'
    ), 0) AS purchased_quantity,

    COALESCE(SUM(it.quantity) FILTER (
        WHERE it.transaction_type = 'usage'
    ), 0) AS used_quantity,

    COALESCE(SUM(it.quantity) FILTER (
        WHERE it.transaction_type = 'wastage'
    ), 0) AS wasted_quantity

FROM inventory_transactions it

JOIN product_batches pb
    ON it.batch_id = pb.batch_id

JOIN products p
    ON pb.product_id = p.product_id

GROUP BY
    1,
    p.product_id;

CREATE VIEW vw_monthly_expenses AS
SELECT
    DATE_TRUNC(
        'month', expense_date::timestamp
    )::date AS expense_month,

    COUNT(*) AS total_expenses,
    SUM(amount) AS total_expense_amount

FROM expenses

GROUP BY 1;

CREATE VIEW vw_monthly_finance AS
SELECT
    COALESCE(
        r.revenue_month,
        e.expense_month
    ) AS finance_month,

    COALESCE(r.net_revenue, 0) AS total_revenue,

    COALESCE(e.total_expense_amount, 0)
        AS total_expenses,

    COALESCE(r.net_revenue, 0) -
    COALESCE(e.total_expense_amount, 0)
        AS net_earnings

FROM vw_monthly_revenue r

FULL OUTER JOIN vw_monthly_expenses e
    ON r.revenue_month = e.expense_month;

CREATE VIEW vw_expense_categories AS
SELECT
    DATE_TRUNC(
        'month', expense_date::timestamp
    )::date AS expense_month,

    expense_category,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_amount

FROM expenses

GROUP BY 1, expense_category;

CREATE VIEW vw_public_reviews AS
SELECT
    review_id,
    customer_display_name,
    customer_image_url,
    rating,
    review_title,
    review_text,
    owner_response,
    is_featured,
    created_at

FROM reviews

WHERE is_published = TRUE
AND consent_confirmed = TRUE
AND moderation_status = 'approved';

CREATE VIEW vw_rating_summary AS
SELECT
    COUNT(*) AS total_reviews,

    ROUND(AVG(rating), 2) AS average_rating,

    COUNT(*) FILTER (
        WHERE rating = 5
    ) AS five_star,

    COUNT(*) FILTER (
        WHERE rating = 4
    ) AS four_star,

    COUNT(*) FILTER (
        WHERE rating = 3
    ) AS three_star,

    COUNT(*) FILTER (
        WHERE rating = 2
    ) AS two_star,

    COUNT(*) FILTER (
        WHERE rating = 1
    ) AS one_star

FROM reviews

WHERE moderation_status = 'approved';

CREATE VIEW vw_public_website_content AS
SELECT
    content_id,
    page_name,
    section_name,
    content_key,
    title,
    subtitle,
    description,
    image_url,
    video_url,
    model_3d_url,
    button_text,
    button_link,
    content_data,
    animation_settings,
    style_settings,
    display_order

FROM website_content

WHERE is_active = TRUE
AND is_published = TRUE;

CREATE VIEW vw_public_media AS
SELECT
    asset_id,
    asset_name,
    asset_type,
    file_url,
    thumbnail_url,
    file_format,
    alt_text,
    description

FROM media_assets

WHERE is_active = TRUE
AND visibility = 'public'
AND consent_confirmed = TRUE;

CREATE VIEW vw_chatbot_training_data AS
SELECT
    intent_id,
    intent_name,
    intent_category,
    training_patterns,
    responses,
    keywords,
    language,
    confidence_threshold,
    requires_professional_help

FROM chatbot_intents

WHERE is_active = TRUE
AND is_approved = TRUE;

CREATE VIEW vw_unread_notifications AS
SELECT
    notification_id,
    user_id,
    notification_type,
    title,
    message,
    priority,
    reference_type,
    reference_id,
    action_url,
    created_at

FROM notifications

WHERE is_read = FALSE
AND scheduled_at <= NOW()
AND (
    expires_at IS NULL
    OR expires_at > NOW()
);

CREATE VIEW vw_user_activity AS
SELECT
    a.audit_id,
    u.full_name,
    r.role_name,
    a.action_type,
    a.module_name,
    a.table_name,
    a.record_id,
    a.description,
    a.action_status,
    a.created_at

FROM audit_logs a

LEFT JOIN users u
    ON a.user_id = u.user_id

LEFT JOIN roles r
    ON u.role_id = r.role_id;

CREATE VIEW vw_monthly_visitors AS
SELECT
    DATE_TRUNC(
        'month',
        visited_at AT TIME ZONE 'Asia/Kolkata'
    )::date AS visitor_month,

    COUNT(*) AS total_visits,

    COUNT(DISTINCT phone) AS unique_phone_numbers

FROM website_visitors

GROUP BY 1;

CREATE VIEW vw_popular_services AS
SELECT
    s.service_id,
    s.service_name,

    COUNT(DISTINCT b.booking_id)
        AS total_bookings,

    SUM(bi.quantity) AS total_services,

    SUM(bi.total_price) AS gross_service_value

FROM booking_items bi

JOIN services s
    ON bi.service_id = s.service_id

JOIN bookings b
    ON bi.booking_id = b.booking_id

WHERE b.booking_status = 'completed'

GROUP BY s.service_id;

CREATE VIEW vw_popular_looks AS
SELECT
    ml.look_id,
    ml.look_name,

    COUNT(DISTINCT b.booking_id)
        AS total_bookings,

    SUM(bi.quantity) AS total_selections

FROM booking_items bi

JOIN makeup_looks ml
    ON bi.look_id = ml.look_id

JOIN bookings b
    ON bi.booking_id = b.booking_id

WHERE b.booking_status = 'completed'

GROUP BY ml.look_id;

CREATE VIEW vw_booking_sources AS
SELECT
    booking_source,
    COUNT(*) AS total_bookings,

    COUNT(*) FILTER (
        WHERE booking_status = 'completed'
    ) AS completed_bookings

FROM bookings

GROUP BY booking_source;

CREATE VIEW vw_customer_retention AS
SELECT
    c.customer_id,

    COUNT(b.booking_id) AS completed_bookings,

    MIN(b.event_date) AS first_booking,

    MAX(b.event_date) AS latest_booking,

    CASE
        WHEN COUNT(b.booking_id) > 1
            THEN 'returning_customer'
        ELSE 'new_customer'
    END AS customer_type

FROM customers c

JOIN bookings b
    ON c.customer_id = b.customer_id

WHERE b.booking_status = 'completed'

GROUP BY c.customer_id;

CREATE VIEW vw_visitor_export AS
SELECT
    visitor_id,
    full_name,
    phone,
    visitor_source,
    privacy_consent,
    marketing_consent,

    visited_at AT TIME ZONE 'Asia/Kolkata'
        AS visit_datetime

FROM website_visitors;
commit;
