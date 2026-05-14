CALL CancelAppointment(105);
-- Do câu lệnh UPDATE thiếu điều kiện kiểm tra trạng thái (status = 'Pending'), dẫn đến việc hệ thống ghi đè cả những lịch khám đã hoàn tất thành "Đã hủy".

USE RikkeiClinicDB;

-- 1. Xóa thủ tục cũ bị lỗi
DROP PROCEDURE IF EXISTS CancelAppointment;

-- 2. Khởi tạo lại thủ tục với logic đã được sửa
DELIMITER //
CREATE PROCEDURE CancelAppointment(IN p_appointment_id INT)
BEGIN
    UPDATE Appointments
    SET status = 'Cancelled'
    WHERE appointment_id = p_appointment_id 
      AND status = 'Pending';
END //
DELIMITER ;

-- 3. Chạy thử các Test Case để kiểm chứng logic mới

-- Test Case 1: Cố gắng hủy lịch khám 105 (đã Completed) -> Sẽ KHÔNG bị đổi thành Cancelled
CALL CancelAppointment(105);
SELECT * FROM Appointments WHERE appointment_id = 105; -- Kì vọng: status vẫn là 'Completed'

-- Test Case 2: Hủy lịch khám 104 (đang Pending) -> Sẽ thành công đổi thành Cancelled
CALL CancelAppointment(104);
SELECT * FROM Appointments WHERE appointment_id = 104; -- Kì vọng: status chuyển thành 'Cancelled'