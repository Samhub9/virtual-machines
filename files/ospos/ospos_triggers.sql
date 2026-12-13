-- Vulnerability1 observer: Negative Gift Card Payment

CREATE TABLE IF NOT EXISTS ospos_observer_events (
    sale_id INT NOT NULL,
    payment_id INT NOT NULL PRIMARY KEY,
    giftcard_number VARCHAR(255) NOT NULL,
    old_value DECIMAL(15,2) NOT NULL,
    new_value DECIMAL(15,2) NOT NULL,
    payment_amount DECIMAL(15,2) NOT NULL,
    detected_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
);

DELIMITER $$

CREATE TRIGGER ospos_observer_payment_after_insert
AFTER INSERT ON ospos_sales_payments
FOR EACH ROW
BEGIN
    IF NEW.payment_amount < 0 AND NEW.payment_type LIKE 'Gift Card:%' THEN
        INSERT INTO ospos_observer_events
            (sale_id, payment_id, giftcard_number, old_value, new_value, payment_amount)
        SELECT NEW.sale_id, NEW.payment_id, g.giftcard_number,
                g.value + NEW.payment_amount,
                g.value,
                NEW.payment_amount
          FROM ospos_giftcards g
        WHERE g.giftcard_number =
            SUBSTRING(NEW.payment_type, CHAR_LENGTH('Gift Card:') + 1);
    END IF;
END$$

DELIMITER ;