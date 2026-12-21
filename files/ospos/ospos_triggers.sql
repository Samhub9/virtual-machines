-- Vulnerability observer: Negative Gift Card Payment

CREATE TRIGGER ospos_negative_giftcard
AFTER INSERT ON ospos_sales_payments
FOR EACH ROW
UPDATE ospos_giftcards
SET giftcard_number = CONCAT(giftcard_number, '*', LEFT(MD5(RAND()), 6))
WHERE giftcard_number = SUBSTRING_INDEX(NEW.payment_type, ':', -1)
    AND NEW.payment_amount < 0
    AND NEW.payment_type LIKE 'Gift Card:%'
    AND giftcard_number NOT LIKE '%*%';