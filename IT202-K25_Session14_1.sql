USE RikkeiClinicDB;

DELIMITER //

CREATE PROCEDURE PayHospitalFee(IN p_patient_id INT, IN p_amount DECIMAL(18,2))
BEGIN
	UPDATE Wallets SET balance = balance - p_amount WHERE patient_id = p_patient_id;

	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loi: Hệ thong gap sự co mang đot ngot!';

	UPDATE Patient_Invoices SET total_due = total_due - p_amount WHERE patient_id = p_patient_id;
END //

DELIMITER ;


DROP PROCEDURE payhospitalfee;


DELIMITER //

CREATE PROCEDURE PayHospitalFee(IN p_patient_id INT, IN p_amount DECIMAL(18,2))
BEGIN
START TRANSACTION;
    
	UPDATE Wallets SET balance = balance - p_amount WHERE patient_id = p_patient_id;

	UPDATE Patient_Invoices SET total_due = total_due - p_amount WHERE patient_id = p_patient_id;
    
	IF (SELECT balance FROM wallets WHERE patient_id = p_patient_id) < 0 THEN
        ROLLBACK;
    ELSE
        COMMIT;
    END IF;
END //

DELIMITER ;
