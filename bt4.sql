-- =========================================================
-- PHẦN 1: TẠO MÔI TRƯỜNG (DATABASE & TABLE)
-- =========================================================
CREATE DATABASE IF NOT EXISTS QuanLyPhongKham;
USE QuanLyPhongKham;

-- Xóa bảng nếu đã tồn tại để làm mới hoàn toàn
DROP TABLE IF EXISTS LichKham;

-- Tạo bảng lưu trữ lịch khám
CREATE TABLE LichKham (
    id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_id VARCHAR(20) NOT NULL,
    appointment_time DATETIME NOT NULL,
    status VARCHAR(20) DEFAULT 'Pending' -- Các trạng thái: 'Pending', 'Completed', 'Cancelled'
);

-- Thêm 2 dữ liệu mẫu ban đầu của Bác sĩ 01 vào ngày 20/05/2026
INSERT INTO LichKham (doctor_id, appointment_time, status) 
VALUES 
('BS01', '2026-05-20 08:00:00', 'Pending'),   -- Ca số 1: Đang chờ khám
('BS01', '2026-05-20 09:00:00', 'Cancelled'); -- Ca số 2: Khách đã hủy

-- =========================================================
-- PHẦN 2: TẠO CÁC TRIGGER KIỂM SOÁT DOUBLE-BOOKING
-- =========================================================

-- Xóa trigger cũ nếu có trước khi tạo mới
DROP TRIGGER IF EXISTS trg_prevent_double_booking_insert;
DROP TRIGGER IF EXISTS trg_prevent_double_booking_update;

-- ---------------------------------------------------------
-- TRIGGER 1: KIỂM SOÁT KHI THÊM LỊCH MỚI (INSERT)
-- ---------------------------------------------------------
DELIMITER $$
CREATE TRIGGER trg_prevent_double_booking_insert
BEFORE INSERT ON LichKham
FOR EACH ROW
BEGIN
    DECLARE v_conflict_count INT;
    
    SELECT COUNT(*) INTO v_conflict_count
    FROM LichKham
    WHERE doctor_id = NEW.doctor_id
      AND appointment_time = NEW.appointment_time
      AND status != 'Cancelled'; 
      
    IF v_conflict_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'LỖI: Bác sĩ đã có lịch hẹn vào khung giờ này!';
    END IF;
END$$
DELIMITER ;

-- ---------------------------------------------------------
-- TRIGGER 2: KIỂM SOÁT KHI DỜI HOẶC CẬP NHẬT LỊCH (UPDATE)
-- ---------------------------------------------------------
DELIMITER $$
CREATE TRIGGER trg_prevent_double_booking_update
BEFORE UPDATE ON LichKham
FOR EACH ROW
BEGIN
    DECLARE v_conflict_count INT;
    
    SELECT COUNT(*) INTO v_conflict_count
    FROM LichKham
    WHERE doctor_id = NEW.doctor_id
      AND appointment_time = NEW.appointment_time
      AND status != 'Cancelled' 
      AND id != NEW.id; 
      
    IF v_conflict_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'LỖI: Bác sĩ đã có lịch hẹn vào khung giờ này!';
    END IF;
END$$
DELIMITER ;

-- =========================================================
-- PHẦN 3: KIỂM THỬ (TESTING 4 KỊCH BẢN)
-- =========================================================

-- Kịch bản 1: Giờ trống (10h00) -> THÀNH CÔNG
INSERT INTO LichKham (doctor_id, appointment_time, status) 
VALUES ('BS01', '2026-05-20 10:00:00', 'Pending');

-- Kịch bản 2: Trùng giờ đang Pending (08h00) -> BÁO LỖI (Bị chặn lại)
-- Bạn chạy thử dòng này sẽ thấy MySQL báo lỗi màu đỏ.
INSERT INTO LichKham (doctor_id, appointment_time, status) 
VALUES ('BS01', '2026-05-20 08:00:00', 'Pending');

-- Kịch bản 3: Chèn vào giờ đã Cancelled (09h00) -> THÀNH CÔNG
INSERT INTO LichKham (doctor_id, appointment_time, status) 
VALUES ('BS01', '2026-05-20 09:00:00', 'Pending');

-- Kịch bản 4: Cập nhật trạng thái ca khám số 1 -> THÀNH CÔNG
UPDATE LichKham 
SET status = 'Completed' 
WHERE id = 1;

-- Xem lại thành quả cuối cùng:
SELECT * FROM LichKham;