CREATE DATABASE ClinicDB;
USE ClinicDB;

CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(100),
    price DECIMAL(10,2),
    stock INT
);

INSERT INTO Medicines VALUES
(1,'Paracetamol',15000,100),
(2,'Amoxicillin',20000,50);

CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT,
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    status_change VARCHAR(20),
    difference_amount DECIMAL(10,2),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //

CREATE TRIGGER trg_price_change
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN

    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Gia thuoc moi khong hop le';
    END IF;

END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER trg_log_price_change
AFTER UPDATE ON Medicines
FOR EACH ROW
BEGIN

    IF OLD.price <> NEW.price THEN

        IF NEW.price > OLD.price THEN

            INSERT INTO Price_Changes_Log
            (medicine_id, old_price, new_price, status_change, difference_amount)
            VALUES
            (
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'TANG GIA',
                NEW.price - OLD.price
            );

        ELSE

            INSERT INTO Price_Changes_Log
            (medicine_id, old_price, new_price, status_change, difference_amount)
            VALUES
            (
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'GIAM GIA',
                OLD.price - NEW.price
            );

        END IF;

    END IF;

END //

DELIMITER ;

UPDATE Medicines
SET price = 18000
WHERE medicine_id = 1;

UPDATE Medicines
SET price = 12000
WHERE medicine_id = 1;

UPDATE Medicines
SET stock = 200
WHERE medicine_id = 1;

UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;

SELECT * FROM Medicines;

SELECT * FROM Price_Changes_Log;