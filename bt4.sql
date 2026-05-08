USE RikkeiClinicDB;

DROP TRIGGER IF EXISTS trg_prevent_double_booking_insert;
DROP TRIGGER IF EXISTS trg_prevent_double_booking_update;

DELIMITER //

CREATE TRIGGER trg_prevent_double_booking_insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN

    DECLARE total_conflict INT;

    SELECT COUNT(*)
    INTO total_conflict
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id
      AND appointment_date = NEW.appointment_date
      AND status <> 'Cancelled';

    IF total_conflict > 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';

    END IF;

END //

CREATE TRIGGER trg_prevent_double_booking_update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN

    DECLARE total_conflict INT;

    SELECT COUNT(*)
    INTO total_conflict
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id
      AND appointment_date = NEW.appointment_date
      AND status <> 'Cancelled'
      AND appointment_id <> OLD.appointment_id;

    IF total_conflict > 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';

    END IF;

END //

DELIMITER ;

DELETE FROM Appointments;

INSERT INTO Appointments
(appointment_id, patient_id, doctor_id, appointment_date, status)
VALUES
(104, 1, 101, '2026-06-10 08:30:00', 'Pending'),
(105, 2, 102, '2026-05-01 09:00:00', 'Completed'),
(106, 3, 101, '2026-05-02 10:00:00', 'Cancelled');

UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 104;

SELECT * FROM Appointments;