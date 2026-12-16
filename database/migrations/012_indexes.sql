BEGIN;
CREATE INDEX idx_visitors_phone
ON website_visitors(phone);

CREATE INDEX idx_visitors_date
ON website_visitors(visited_at);

CREATE INDEX idx_visitor_sessions_visitor
ON visitor_sessions(visitor_id);

CREATE INDEX idx_customers_phone
ON customers(phone);

CREATE INDEX idx_customers_visitor
ON customers(visitor_id);

CREATE INDEX idx_customers_source
ON customers(customer_source);
CREATE INDEX idx_services_category
ON services(category_id);

CREATE INDEX idx_services_active
ON services(is_active);

CREATE INDEX idx_services_price
ON services(price);

CREATE INDEX idx_packages_active
ON packages(is_active);

CREATE INDEX idx_package_items_service
ON package_items(service_id);
COMMIT;