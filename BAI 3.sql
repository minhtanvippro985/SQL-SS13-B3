


CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(18,2),
    new_price DECIMAL(18,2),
    change_status VARCHAR(20),
    difference_price DECIMAL(18,2),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id)
);


DELIMITER //  
CREATE TRIGGER pricechangelogs 
BEFORE UPDATE 
ON medicines
FOR EACH ROW 
BEGIN 
-- nếu giá mới > giá cũ thì sẽ  đặt trạng thái là tăng giá 
	IF OLD.price < NEW.price THEN
			INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, change_status, difference_price)
            VALUES (OLD.medicine_id, OLD.price, NEW.price, 'TĂNG GIÁ', NEW.price - OLD.price);
            -- nếu giá cũ cao hơn sẽ có status là giảm 
	ELSEIF OLD.price > NEW.price THEN
			INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, change_status, difference_price)
            VALUES (OLD.medicine_id, OLD.price, NEW.price, 'GIẢM GIÁ', OLD.price - NEW.price);
            -- đây là cho <0 , sql sẽ báo lỗi và không ghi log
	ELSEIF NEW.price < 0 THEN 
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'KHONG HOP LE!';
	END IF;
END //

DELIMITER ;
DROP TRIGGER pricechangelogs;
SELECT * FROM medicines;
SELECT * FROM Price_Changes_Log;

UPDATE medicines
SET price = price + 69
WHERE name = 'Amoxicillin 500mg';
