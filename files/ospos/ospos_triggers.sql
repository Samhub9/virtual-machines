-- Vulnerability observer: Negative Gift Card Payment

CREATE TRIGGER ospos_negative_giftcard
AFTER INSERT ON ospos_sales_payments
FOR EACH ROW
UPDATE ospos_giftcards
SET giftcard_number = CONCAT(giftcard_number, '*', 'FLAG')
WHERE giftcard_number = SUBSTRING_INDEX(NEW.payment_type, ':', -1)
    AND NEW.payment_amount < 0
    AND NEW.payment_type LIKE 'Gift Card:%'
    AND giftcard_number NOT LIKE '%*%';


-- Vulnerability observer: Bulk Edit Mass Assignment

CREATE TRIGGER ospos_bulk_edit
BEFORE UPDATE ON ospos_items
FOR EACH ROW
SET NEW.item_number = IF(NEW.deleted = 1 AND OLD.deleted = 0
                AND NEW.low_sell_item_id = 0
                AND (SELECT SUM(quantity) FROM ospos_item_quantities WHERE item_id = NEW.item_id) > 0,
                CONCAT(IFNULL(NEW.item_number, ''), '_FLAG'),
                NEW.item_number),
    NEW.low_sell_item_id = IF(NEW.deleted = 1 AND OLD.deleted = 0, NEW.low_sell_item_id, 0);

UPDATE ospos_items SET low_sell_item_id = 0;


-- Vulnerability observer: Empty Password

CREATE TRIGGER ospos_empty_password
AFTER UPDATE ON ospos_employees
FOR EACH ROW
UPDATE ospos_people
SET last_name = CONCAT(last_name, "FLAG")
WHERE person_id = NEW.person_id
    AND NEW.password <> OLD.password
    AND ENCRYPT(CHAR(0), NEW.password) = NEW.password
    AND last_name NOT LIKE CONCAT('%', "FLAG");

-- Vulnerabilty observer: IDOR
 CREATE TRIGGER ospos_password_change
 AFTER UPDATE ON ospos_employees
 FOR EACH ROW
 UPDATE ospos_people
 SET last_name = CONCAT(last_name, "CTF{536b7f6f6974}")
WHERE person_id = NEW.person_id
    AND NEW.person_id = 124
    AND NEW.password <> OLD.password
    AND ENCRYPT('AliceHuang', NEW.password) = NEW.password
AND last_name NOT LIKE CONCAT('%',"CTF{536b7f6f6974}");

-- vulnerability observer: Bonus IDOR

CREATE TRIGGER ospos_password_change_bonus
AFTER UPDATE ON ospos_employees
FOR EACH ROW 
UPDATE ospos_people
SET last_name = CONCAT(last_name, "CTF{Bonus19pointofsalejansenxEKJho.XvncmnxkBtyAgA.}")
WHERE person_id = NEW.person_id
    AND NEW.person_id = 119
    AND NEW.password <> OLD.password
    AND ENCRYPT('AliceHuang', NEW.password) = NEW.password
    AND last_name NOT LIKE CONCAT('%', "CTF{Bonus19pointofsalejansenxEKJho.XvncmnxkBtyAgA.}");