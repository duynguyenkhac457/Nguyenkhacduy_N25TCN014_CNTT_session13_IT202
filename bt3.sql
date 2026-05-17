use Rikkeiclinicdb;

CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(10,2) NOT NULL,
    new_price DECIMAL(10,2) NOT NULL,
    change_type VARCHAR(20) NOT NULL,
    price_difference DECIMAL(10,2) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);


-- Chặn được giá nhập vào <= 0
DELIMITER $$
drop trigger if exists PreventInvalidMedicinePrice;

create trigger PreventInvalidMedicinePrice
before update on Medicines
for each row
begin
if new.price <= 0 THEN
	signal sqlstate '45000' 
    Set message_text = 'Lỗi: Giá thuốc mới không hợp lệ';
end if;
end $$
DELIMITER ;

DELIMITER $$
drop trigger if exists LogMedicinePriceChanges;

create trigger LogMedicinePriceChanges 
after update on Medicines
for each row
begin

If New.price > OLD.price Then
	insert into Price_Changes_Log (medicine_id, old_price, new_price, change_type, price_difference)
    values
    (old.medicine_id, old.price, new.price, 'Tăng giá', new.price - old.price);
    
elseif New.price < OLD.price Then
	insert into Price_Changes_Log (medicine_id, old_price, new_price, change_type, price_difference)
    values
    (old.medicine_id, old.price, new.price, 'Giảm giá', old.price - new.price);
    
end if;
end $$
DELIMITER ;

update Medicines
set price = -10000
where medicine_id = 1;