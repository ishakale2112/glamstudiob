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
commit;
