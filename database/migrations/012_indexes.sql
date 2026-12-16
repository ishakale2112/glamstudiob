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

CREATE INDEX idx_looks_category
ON makeup_looks(category_id);

CREATE INDEX idx_looks_service
ON makeup_looks(service_id);

CREATE INDEX idx_looks_published
ON makeup_looks(is_published);

CREATE INDEX idx_look_images_look
ON look_images(look_id);

CREATE INDEX idx_portfolio_business
ON portfolio(business_id);

CREATE INDEX idx_portfolio_category
ON portfolio(category_id);

CREATE INDEX idx_portfolio_look
ON portfolio(look_id);

CREATE INDEX idx_portfolio_published
ON portfolio(is_published);

CREATE INDEX idx_portfolio_media
ON portfolio_media(portfolio_id);

CREATE INDEX idx_bookings_customer
ON bookings(customer_id);

CREATE INDEX idx_bookings_package
ON bookings(package_id);

CREATE INDEX idx_bookings_date
ON bookings(event_date);

CREATE INDEX idx_bookings_status
ON bookings(booking_status);

CREATE INDEX idx_bookings_start_time
ON bookings(start_time);

CREATE INDEX idx_bookings_source
ON bookings(booking_source);

CREATE INDEX idx_booking_items_booking
ON booking_items(booking_id);

CREATE INDEX idx_booking_items_service
ON booking_items(service_id);

CREATE INDEX idx_booking_items_look
ON booking_items(look_id);

CREATE INDEX idx_booking_history_booking
ON booking_history(booking_id);

CREATE INDEX idx_availability_business
ON availability(business_id);

CREATE INDEX idx_availability_date
ON availability(specific_date);

CREATE INDEX idx_availability_day
ON availability(day_of_week);
COMMIT;