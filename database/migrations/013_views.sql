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
commit;
