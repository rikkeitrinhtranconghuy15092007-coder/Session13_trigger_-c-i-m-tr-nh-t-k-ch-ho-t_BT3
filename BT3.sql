CREATE TABLE IF NOT EXISTS Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(18,2) NOT NULL,
    new_price DECIMAL(18,2) NOT NULL,
    change_type VARCHAR(20) NOT NULL,
    difference DECIMAL(18,2) NOT NULL,
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id)
);

DELIMITER //

CREATE TRIGGER trg_Medicine_Price_Change
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
    END IF;

    IF NEW.price != OLD.price THEN
        IF NEW.price > OLD.price THEN
            INSERT INTO Price_Changes_Log 
            VALUES (NULL, NEW.medicine_id, OLD.price, NEW.price, 'TĂNG GIÁ', NEW.price - OLD.price, DEFAULT);
        ELSE
            INSERT INTO Price_Changes_Log 
            VALUES (NULL, NEW.medicine_id, OLD.price, NEW.price, 'GIẢM GIÁ', OLD.price - NEW.price, DEFAULT);
        END IF;
    END IF;
END //

DELIMITER ;

-- 1. Tăng giá
UPDATE Medicines SET price = 18000 WHERE medicine_id = 1;

-- 2. Giảm giá
UPDATE Medicines SET price = 12000 WHERE medicine_id = 1;

-- 3. Chỉ sửa tồn kho (không sinh log)
UPDATE Medicines SET stock = 999 WHERE medicine_id = 1;

-- 4. Giá âm → Bị chặn
UPDATE Medicines SET price = -5000 WHERE medicine_id = 2;

-- Xem log
SELECT * FROM Price_Changes_Log ORDER BY log_id DESC;