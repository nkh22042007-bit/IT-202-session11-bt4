CREATE DATABASE ex4;
use ex4;

DELIMITER //

CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_debt DECIMAL(15, 2),
    OUT p_status_message VARCHAR(255)
)
BEGIN
    -- Khởi tạo giá trị mặc định
    SET p_total_debt = 0;

    -- Kịch bản 1: Chặn trường hợp để trống cả hai
    IF p_patient_id IS NULL AND p_phone IS NULL THEN
        SET p_status_message = 'Lỗi: Vui lòng nhập ID hoặc Số điện thoại để tra cứu';
    
    ELSE
        -- Thực hiện truy vấn dựa trên tham số đầu vào
        SELECT total_debt INTO p_total_debt
        FROM Patients
        WHERE (p_patient_id IS NOT NULL AND patient_id = p_patient_id)
           OR (p_patient_id IS NULL AND p_phone IS NOT NULL AND phone = p_phone)
        LIMIT 1;

        -- Kịch bản 2: Kiểm tra nếu không tìm thấy dữ liệu (FOUND_ROWS() trong MySQL)
        IF p_total_debt IS NULL OR ROW_COUNT() = 0 THEN
            SET p_total_debt = 0;
            SET p_status_message = 'Thông báo: Không tìm thấy bệnh nhân trong hệ thống';
        ELSE
            SET p_status_message = 'Tra cứu thành công';
        END IF;
    END IF;
END //

DELIMITER ;

SET @debt = 0;
SET @msg = '';

-- (1) Chỉ truyền ID (Ví dụ ID = 1)
CALL GetPatientDebt(1, NULL, @debt, @msg);
SELECT @debt, @msg;

-- (2) Chỉ truyền Phone
CALL GetPatientDebt(NULL, '0901234567', @debt, @msg);
SELECT @debt, @msg;

-- (3) Truyền NULL cả hai (Kịch bản 1)
CALL GetPatientDebt(NULL, NULL, @debt, @msg);
SELECT @debt, @msg;

-- (4) Truyền dữ liệu không tồn tại (Kịch bản 2)
CALL GetPatientDebt(9999, '0000000000', @debt, @msg);
SELECT @debt, @msg;
SELECT @debt, @msg;