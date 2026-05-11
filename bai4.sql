/*
Phần A: Phân tích & Đề xuất giải pháp
1. Định nghĩa Input / Output
Input
p_patient_id	INT	Mã bệnh nhân
p_amount	DECIMAL(18,2)	Số tiền thanh toán
Output
Tham số	Kiểu dữ liệu	Ý nghĩa
p_message	VARCHAR(255)	Thông báo trạng thái
-- 2. Đề xuất 2 chiến lược xử lý
Chiến lược 1
Chạy thẳng UPDATE + chỉ dùng Exception Handler
Ý tưởng
Thực hiện UPDATE trực tiếp
Nếu có lỗi hệ thống thì ROLLBACK
Không kiểm tra dữ liệu trước
Chiến lược 2
Kiểm tra dữ liệu trước rồi mới cập nhật
Kiểm tra dữ liệu trước rồi mới cập nhật
Ý tưởng
Truy xuất số dư ví trước
Kiểm tra:
tiền thanh toán > 0
số dư đủ hay không
Nếu sai:
chủ động ROLLBACK
báo lỗi
Nếu hợp lệ mới UPDATE



*/
-- Phần B: Thiết kế & Triển khai
/*
1. Thiết kế luồng xử lý
Bước 1

Bắt đầu transaction

START TRANSACTION;
Bước 2
Lấy số dư ví hiện tại
Bước 3
Kiểm tra dữ liệu:
số tiền phải > 0
số dư phải đủ
Nếu sai:
rollback
báo lỗi
Bước 4
Trừ tiền ví
Bước 5
Giảm công nợ
Bước 6
Commit transaction
COMMIT;
Bước 7
Nếu có lỗi SQL:

rollback toàn bộ

*/
USE RikkeiClinicDB;

DELIMITER //

CREATE PROCEDURE PayHospitalFeeSafe(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2),
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_balance DECIMAL(18,2);

    -- Bắt lỗi hệ thống
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;

        SET p_message = 'Loi: He thong gap su co';
    END;

    START TRANSACTION;

    -- Lấy số dư ví
    SELECT balance
    INTO v_balance
    FROM Wallets
    WHERE patient_id = p_patient_id;

    -- Kiểm tra số tiền âm hoặc bằng 0
    IF p_amount <= 0 THEN

        ROLLBACK;

        SET p_message = 'Loi: So tien thanh toan phai lon hon 0';

    -- Kiểm tra đủ số dư hay không
    ELSEIF v_balance < p_amount THEN

        ROLLBACK;

        SET p_message = 'Loi: So du vi khong du';

    ELSE

        -- Trừ tiền ví
        UPDATE Wallets
        SET balance = balance - p_amount
        WHERE patient_id = p_patient_id;

        -- Giảm công nợ
        UPDATE Patient_Invoices
        SET total_due = total_due - p_amount
        WHERE patient_id = p_patient_id;

        COMMIT;

        SET p_message = 'Thanh toan thanh cong';

    END IF;

END //

DELIMITER ;