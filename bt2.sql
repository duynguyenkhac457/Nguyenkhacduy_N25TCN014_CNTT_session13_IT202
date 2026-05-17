use RikkeiClinicDB;

DELIMITER $$

drop trigger if exists PreventPastAppointments;

create trigger PreventPastAppointments
before update on Appointments
for each row
begin
	If  OLD.status = 'Completed' AND NEW.status <> 'Completed' Then
		signal sqlstate '45000' set message_text ='Lỗi: Không thể đặt lịch khám vào thời điểm trong quá khứ!';
	end if;
end $$
DELIMITER ;

-- Chúng ta phải dùng OLD vì OLD chứa dữ liệu ban đầu, còn New là giá trị mới đang được yêu cầu cập nhật.