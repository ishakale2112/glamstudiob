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

CREATE INDEX idx_quotations_booking
ON quotations(booking_id);

CREATE INDEX idx_quotations_status
ON quotations(quotation_status);

CREATE INDEX idx_payments_booking
ON payments(booking_id);

CREATE INDEX idx_payments_quotation
ON payments(quotation_id);

CREATE INDEX idx_payments_date
ON payments(payment_date);

CREATE INDEX idx_payments_status
ON payments(payment_status);

CREATE INDEX idx_payments_method
ON payments(payment_method);

CREATE INDEX idx_payments_original
ON payments(original_payment_id);

CREATE INDEX idx_invoices_date
ON invoices(invoice_date);

CREATE INDEX idx_invoices_status
ON invoices(invoice_status);

CREATE INDEX idx_reference_images_booking
ON reference_images(booking_id);

CREATE INDEX idx_products_category
ON products(category);

CREATE INDEX idx_products_brand
ON products(brand_name);

CREATE INDEX idx_products_active
ON products(is_active);

CREATE INDEX idx_products_published
ON products(is_published);

CREATE INDEX idx_product_batches_product
ON product_batches(product_id);

CREATE INDEX idx_product_batches_expiry
ON product_batches(expiry_date);

CREATE INDEX idx_inventory_batch
ON inventory_transactions(batch_id);

CREATE INDEX idx_inventory_booking
ON inventory_transactions(booking_id);

CREATE INDEX idx_inventory_date
ON inventory_transactions(transaction_date);

CREATE INDEX idx_inventory_type
ON inventory_transactions(transaction_type);

CREATE INDEX IF NOT EXISTS idx_expenses_booking
ON expenses(booking_id);

CREATE INDEX IF NOT EXISTS idx_expenses_batch
ON expenses(batch_id);

CREATE INDEX IF NOT EXISTS idx_expenses_date
ON expenses(expense_date);

CREATE INDEX IF NOT EXISTS idx_expenses_category
ON expenses(expense_category);

CREATE INDEX IF NOT EXISTS idx_reviews_rating
ON reviews(rating);

CREATE INDEX IF NOT EXISTS idx_reviews_published
ON reviews(is_published);

CREATE INDEX IF NOT EXISTS idx_reviews_moderation
ON reviews(moderation_status);

CREATE INDEX IF NOT EXISTS idx_content_page
ON website_content(page_name);

CREATE INDEX IF NOT EXISTS idx_content_published
ON website_content(is_published);

CREATE INDEX IF NOT EXISTS idx_media_type
ON media_assets(asset_type);

CREATE INDEX IF NOT EXISTS idx_media_visibility
ON media_assets(visibility);

CREATE INDEX IF NOT EXISTS idx_chatbot_category
ON chatbot_intents(intent_category);

CREATE INDEX IF NOT EXISTS idx_chatbot_active
ON chatbot_intents(is_active);

CREATE INDEX IF NOT EXISTS idx_notifications_user
ON notifications(user_id);

CREATE INDEX IF NOT EXISTS idx_notifications_read
ON notifications(user_id, is_read);

CREATE INDEX IF NOT EXISTS idx_notifications_type
ON notifications(notification_type);

CREATE INDEX IF NOT EXISTS idx_audit_user
ON audit_logs(user_id);

CREATE INDEX IF NOT EXISTS idx_audit_module
ON audit_logs(module_name);

CREATE INDEX IF NOT EXISTS idx_audit_date
ON audit_logs(created_at);
COMMIT;