CREATE DATABASE IF NOT EXISTS car_agency_management
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE car_agency_management;

CREATE TABLE branches (
  branch_id INT NOT NULL AUTO_INCREMENT,
  branch_name VARCHAR(80) NOT NULL,
  city VARCHAR(60) NOT NULL,
  address VARCHAR(160) NOT NULL,
  phone VARCHAR(30) NOT NULL,
  capacity INT NOT NULL,
  PRIMARY KEY (branch_id),
  UNIQUE KEY uk_branch_name (branch_name),
  UNIQUE KEY uk_branch_address (address),
  CONSTRAINT chk_branch_capacity CHECK (capacity > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE employees (
  employee_id INT NOT NULL AUTO_INCREMENT,
  branch_id INT NOT NULL,
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(120) NOT NULL,
  role ENUM('MANAGER', 'AGENT', 'MECHANIC', 'ADMIN') NOT NULL,
  active TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (employee_id),
  UNIQUE KEY uk_employee_email (email),
  KEY idx_employee_branch (branch_id),
  CONSTRAINT fk_employee_branch FOREIGN KEY (branch_id)
    REFERENCES branches (branch_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_employee_active CHECK (active IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE customers (
  customer_id INT NOT NULL AUTO_INCREMENT,
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(120) NOT NULL,
  phone VARCHAR(30) NOT NULL,
  driver_license_no VARCHAR(40) NOT NULL,
  loyalty_tier ENUM('STANDARD', 'SILVER', 'GOLD') NOT NULL DEFAULT 'STANDARD',
  active TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (customer_id),
  UNIQUE KEY uk_customer_email (email),
  UNIQUE KEY uk_customer_license (driver_license_no),
  CONSTRAINT chk_customer_active CHECK (active IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE vehicle_categories (
  category_id INT NOT NULL AUTO_INCREMENT,
  category_name VARCHAR(60) NOT NULL,
  description VARCHAR(200) NOT NULL,
  default_daily_rate DECIMAL(10, 2) NOT NULL,
  PRIMARY KEY (category_id),
  UNIQUE KEY uk_category_name (category_name),
  CONSTRAINT chk_category_rate CHECK (default_daily_rate > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE vehicles (
  vehicle_id INT NOT NULL AUTO_INCREMENT,
  category_id INT NOT NULL,
  branch_id INT NOT NULL,
  plate_number VARCHAR(20) NOT NULL,
  vin VARCHAR(20) NOT NULL,
  make VARCHAR(50) NOT NULL,
  model VARCHAR(60) NOT NULL,
  model_year SMALLINT NOT NULL,
  daily_rate DECIMAL(10, 2) NOT NULL,
  mileage_km INT NOT NULL DEFAULT 0,
  condition_grade ENUM('EXCELLENT', 'GOOD', 'FAIR') NOT NULL DEFAULT 'GOOD',
  status ENUM('AVAILABLE', 'MAINTENANCE', 'RETIRED') NOT NULL DEFAULT 'AVAILABLE',
  PRIMARY KEY (vehicle_id),
  UNIQUE KEY uk_vehicle_plate (plate_number),
  UNIQUE KEY uk_vehicle_vin (vin),
  KEY idx_vehicle_category (category_id),
  KEY idx_vehicle_branch (branch_id),
  CONSTRAINT fk_vehicle_category FOREIGN KEY (category_id)
    REFERENCES vehicle_categories (category_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_vehicle_branch FOREIGN KEY (branch_id)
    REFERENCES branches (branch_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_vehicle_year CHECK (model_year >= 2000 AND model_year <= 2030),
  CONSTRAINT chk_vehicle_rate CHECK (daily_rate > 0),
  CONSTRAINT chk_vehicle_mileage CHECK (mileage_km >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE rentals (
  rental_id INT NOT NULL AUTO_INCREMENT,
  customer_id INT NOT NULL,
  handled_by INT NOT NULL,
  pickup_branch_id INT NOT NULL,
  return_branch_id INT NOT NULL,
  booked_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  start_at DATETIME NOT NULL,
  end_at DATETIME NOT NULL,
  status ENUM('PENDING', 'CONFIRMED', 'ACTIVE', 'COMPLETED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
  purpose VARCHAR(120) NOT NULL,
  PRIMARY KEY (rental_id),
  KEY idx_rental_customer (customer_id),
  KEY idx_rental_handler (handled_by),
  KEY idx_rental_pickup (pickup_branch_id),
  KEY idx_rental_return (return_branch_id),
  KEY idx_rental_window (status, start_at, end_at),
  CONSTRAINT fk_rental_customer FOREIGN KEY (customer_id)
    REFERENCES customers (customer_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_rental_handler FOREIGN KEY (handled_by)
    REFERENCES employees (employee_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_rental_pickup FOREIGN KEY (pickup_branch_id)
    REFERENCES branches (branch_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_rental_return FOREIGN KEY (return_branch_id)
    REFERENCES branches (branch_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_rental_interval CHECK (end_at > start_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE rental_items (
  rental_id INT NOT NULL,
  vehicle_id INT NOT NULL,
  daily_rate_agreed DECIMAL(10, 2) NOT NULL,
  notes VARCHAR(160) NULL,
  PRIMARY KEY (rental_id, vehicle_id),
  KEY idx_rental_item_vehicle (vehicle_id, rental_id),
  CONSTRAINT fk_item_rental FOREIGN KEY (rental_id)
    REFERENCES rentals (rental_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_item_vehicle FOREIGN KEY (vehicle_id)
    REFERENCES vehicles (vehicle_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT chk_item_rate CHECK (daily_rate_agreed > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE maintenance_records (
  maintenance_id INT NOT NULL AUTO_INCREMENT,
  vehicle_id INT NOT NULL,
  reported_by INT NOT NULL,
  assigned_to INT NULL,
  opened_at DATETIME NOT NULL,
  closed_at DATETIME NULL,
  repair_status ENUM('OPEN', 'IN_PROGRESS', 'RESOLVED') NOT NULL DEFAULT 'OPEN',
  cost DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
  problem_description VARCHAR(240) NOT NULL,
  PRIMARY KEY (maintenance_id),
  KEY idx_maint_vehicle (vehicle_id),
  KEY idx_maint_reporter (reported_by),
  KEY idx_maint_assignee (assigned_to),
  CONSTRAINT fk_maint_vehicle FOREIGN KEY (vehicle_id)
    REFERENCES vehicles (vehicle_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_maint_reporter FOREIGN KEY (reported_by)
    REFERENCES employees (employee_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_maint_assignee FOREIGN KEY (assigned_to)
    REFERENCES employees (employee_id)
    ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT chk_maint_cost CHECK (cost >= 0),
  CONSTRAINT chk_maint_closed CHECK (
    (repair_status = 'RESOLVED' AND closed_at IS NOT NULL AND closed_at >= opened_at)
    OR (repair_status IN ('OPEN', 'IN_PROGRESS') AND (closed_at IS NULL OR closed_at >= opened_at))
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DELIMITER $$

CREATE TRIGGER trg_rental_items_bi
BEFORE INSERT ON rental_items
FOR EACH ROW
BEGIN
  DECLARE v_start DATETIME;
  DECLARE v_end DATETIME;
  DECLARE v_status VARCHAR(20);
  DECLARE v_customer_active TINYINT(1);
  DECLARE v_vehicle_status VARCHAR(20);
  DECLARE v_conflict_count INT DEFAULT 0;

  SELECT r.start_at, r.end_at, r.status, c.active
    INTO v_start, v_end, v_status, v_customer_active
    FROM rentals r
    JOIN customers c ON c.customer_id = r.customer_id
   WHERE r.rental_id = NEW.rental_id
     FOR UPDATE;

  SELECT v.status
    INTO v_vehicle_status
    FROM vehicles v
   WHERE v.vehicle_id = NEW.vehicle_id
     FOR UPDATE;

  IF v_status IN ('PENDING', 'CONFIRMED', 'ACTIVE') THEN
    IF v_customer_active <> 1 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Inactive customer cannot hold an active rental.';
    END IF;

    IF v_vehicle_status IN ('MAINTENANCE', 'RETIRED') THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Vehicle in maintenance or retired cannot be booked.';
    END IF;

    SELECT COUNT(*)
      INTO v_conflict_count
      FROM rental_items ri
      JOIN rentals r ON r.rental_id = ri.rental_id
     WHERE ri.vehicle_id = NEW.vehicle_id
       AND ri.rental_id <> NEW.rental_id
       AND r.status IN ('PENDING', 'CONFIRMED', 'ACTIVE')
       AND r.start_at < v_end
       AND v_start < r.end_at
       FOR SHARE;

    IF v_conflict_count > 0 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Overlapping active rental detected for this vehicle.';
    END IF;
  END IF;
END$$

CREATE TRIGGER trg_rental_items_bu
BEFORE UPDATE ON rental_items
FOR EACH ROW
BEGIN
  DECLARE v_start DATETIME;
  DECLARE v_end DATETIME;
  DECLARE v_status VARCHAR(20);
  DECLARE v_customer_active TINYINT(1);
  DECLARE v_vehicle_status VARCHAR(20);
  DECLARE v_conflict_count INT DEFAULT 0;

  SELECT r.start_at, r.end_at, r.status, c.active
    INTO v_start, v_end, v_status, v_customer_active
    FROM rentals r
    JOIN customers c ON c.customer_id = r.customer_id
   WHERE r.rental_id = NEW.rental_id
     FOR UPDATE;

  SELECT v.status
    INTO v_vehicle_status
    FROM vehicles v
   WHERE v.vehicle_id = NEW.vehicle_id
     FOR UPDATE;

  IF v_status IN ('PENDING', 'CONFIRMED', 'ACTIVE') THEN
    IF v_customer_active <> 1 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Inactive customer cannot hold an active rental.';
    END IF;

    IF v_vehicle_status IN ('MAINTENANCE', 'RETIRED') THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Vehicle in maintenance or retired cannot be assigned.';
    END IF;

    SELECT COUNT(*)
      INTO v_conflict_count
      FROM rental_items ri
      JOIN rentals r ON r.rental_id = ri.rental_id
     WHERE ri.vehicle_id = NEW.vehicle_id
       AND ri.rental_id <> OLD.rental_id
       AND ri.rental_id <> NEW.rental_id
       AND r.status IN ('PENDING', 'CONFIRMED', 'ACTIVE')
       AND r.start_at < v_end
       AND v_start < r.end_at
       FOR SHARE;

    IF v_conflict_count > 0 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Overlapping active rental detected on item update.';
    END IF;
  END IF;
END$$

CREATE TRIGGER trg_rentals_bu
BEFORE UPDATE ON rentals
FOR EACH ROW
BEGIN
  DECLARE v_customer_active TINYINT(1);
  DECLARE v_bad_vehicle INT DEFAULT 0;
  DECLARE v_conflict_count INT DEFAULT 0;
  DECLARE v_vehicle_id INT;
  DECLARE v_done INT DEFAULT 0;

  DECLARE cur_vehicles CURSOR FOR
    SELECT vehicle_id
      FROM rental_items
     WHERE rental_id = NEW.rental_id
     ORDER BY vehicle_id;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

  IF NEW.status IN ('PENDING', 'CONFIRMED', 'ACTIVE') THEN
    SELECT active INTO v_customer_active
      FROM customers
     WHERE customer_id = NEW.customer_id
       FOR SHARE;

    IF v_customer_active <> 1 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Inactive customer cannot hold an active rental.';
    END IF;

    OPEN cur_vehicles;
    lock_loop: LOOP
      FETCH cur_vehicles INTO v_vehicle_id;
      IF v_done = 1 THEN
        LEAVE lock_loop;
      END IF;

      SELECT COUNT(*) INTO v_bad_vehicle
        FROM vehicles
       WHERE vehicle_id = v_vehicle_id
         AND status IN ('MAINTENANCE', 'RETIRED')
         FOR UPDATE;

      IF v_bad_vehicle > 0 THEN
        CLOSE cur_vehicles;
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'Assigned vehicle is in maintenance or retired.';
      END IF;

      SELECT COUNT(*) INTO v_conflict_count
        FROM rental_items ri
        JOIN rentals r ON r.rental_id = ri.rental_id
       WHERE ri.vehicle_id = v_vehicle_id
         AND ri.rental_id <> NEW.rental_id
         AND r.status IN ('PENDING', 'CONFIRMED', 'ACTIVE')
         AND r.start_at < NEW.end_at
         AND NEW.start_at < r.end_at
         FOR SHARE;

      IF v_conflict_count > 0 THEN
        CLOSE cur_vehicles;
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'Rescheduling or reactivation causes an overlapping rental.';
      END IF;
    END LOOP;
    CLOSE cur_vehicles;
  END IF;
END$$

CREATE PROCEDURE sp_monthly_vehicle_utilization(IN p_month_date DATE)
BEGIN
  DECLARE v_month_start DATETIME;
  DECLARE v_month_end DATETIME;

  SET v_month_start = CAST(DATE_FORMAT(p_month_date, '%Y-%m-01') AS DATETIME);
  SET v_month_end = DATE_ADD(v_month_start, INTERVAL 1 MONTH);

  SELECT v.plate_number,
         CONCAT(v.make, ' ', v.model) AS vehicle_name,
         b.branch_name,
         COUNT(ri.rental_id) AS rentals,
         ROUND(
           SUM(
             TIMESTAMPDIFF(
               MINUTE,
               GREATEST(r.start_at, v_month_start),
               LEAST(r.end_at, v_month_end)
             )
           ) / 60.0,
           2
         ) AS booked_hours,
         ROUND(
           SUM(
             (TIMESTAMPDIFF(
               MINUTE,
               GREATEST(r.start_at, v_month_start),
               LEAST(r.end_at, v_month_end)
             ) / 1440.0) * ri.daily_rate_agreed
           ),
           2
         ) AS estimated_revenue
    FROM rental_items ri
    JOIN rentals r ON r.rental_id = ri.rental_id
    JOIN vehicles v ON v.vehicle_id = ri.vehicle_id
    JOIN branches b ON b.branch_id = v.branch_id
   WHERE r.status IN ('CONFIRMED', 'ACTIVE', 'COMPLETED')
     AND r.start_at < v_month_end
     AND r.end_at > v_month_start
   GROUP BY v.vehicle_id, v.plate_number, v.make, v.model, b.branch_name
   ORDER BY booked_hours DESC, v.plate_number ASC;
END$$

CREATE PROCEDURE sp_create_rental(
  IN p_customer_id INT,
  IN p_handled_by INT,
  IN p_pickup_branch_id INT,
  IN p_return_branch_id INT,
  IN p_start_at DATETIME,
  IN p_end_at DATETIME,
  IN p_status ENUM('PENDING', 'CONFIRMED', 'ACTIVE', 'COMPLETED', 'CANCELLED'),
  IN p_purpose VARCHAR(120),
  IN p_vehicle_ids_json JSON,
  OUT p_rental_id INT
)
BEGIN
  DECLARE v_count INT;
  DECLARE v_idx INT DEFAULT 0;
  DECLARE v_vehicle_id INT;
  DECLARE v_rate DECIMAL(10, 2);
  DECLARE v_lock_id INT;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  IF p_vehicle_ids_json IS NULL OR JSON_TYPE(p_vehicle_ids_json) <> 'ARRAY' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Vehicle list must be a valid JSON array.';
  END IF;

  SET v_count = JSON_LENGTH(p_vehicle_ids_json);
  IF v_count IS NULL OR v_count = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'At least one vehicle must be supplied.';
  END IF;

  START TRANSACTION;

  WHILE v_idx < v_count DO
    SET v_vehicle_id = CAST(JSON_UNQUOTE(JSON_EXTRACT(p_vehicle_ids_json, CONCAT('$[', v_idx, ']'))) AS SIGNED);
    IF v_vehicle_id IS NULL OR v_vehicle_id <= 0 THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid vehicle identifier in JSON array.';
    END IF;
    SELECT vehicle_id INTO v_lock_id
      FROM vehicles
     WHERE vehicle_id = v_vehicle_id
       FOR UPDATE;
    SET v_idx = v_idx + 1;
  END WHILE;

  INSERT INTO rentals (
    customer_id, handled_by, pickup_branch_id, return_branch_id,
    start_at, end_at, status, purpose
  ) VALUES (
    p_customer_id, p_handled_by, p_pickup_branch_id, p_return_branch_id,
    p_start_at, p_end_at, p_status, p_purpose
  );

  SET p_rental_id = LAST_INSERT_ID();
  SET v_idx = 0;

  WHILE v_idx < v_count DO
    SET v_vehicle_id = CAST(JSON_UNQUOTE(JSON_EXTRACT(p_vehicle_ids_json, CONCAT('$[', v_idx, ']'))) AS SIGNED);
    SELECT daily_rate INTO v_rate
      FROM vehicles
     WHERE vehicle_id = v_vehicle_id;

    INSERT INTO rental_items (rental_id, vehicle_id, daily_rate_agreed, notes)
    VALUES (p_rental_id, v_vehicle_id, v_rate, p_purpose);

    SET v_idx = v_idx + 1;
  END WHILE;

  COMMIT;
END$$

DELIMITER ;

INSERT INTO branches (branch_name, city, address, phone, capacity) VALUES
('Downtown Hub', 'Los Angeles', '410 S Grand Ave, Los Angeles, CA', '213-555-0101', 45),
('Airport Express', 'Los Angeles', '9200 W Century Blvd, Los Angeles, CA', '310-555-0142', 80),
('Pasadena Branch', 'Pasadena', '185 E Colorado Blvd, Pasadena, CA', '626-555-0188', 30);

INSERT INTO employees (branch_id, full_name, email, role, active) VALUES
(1, 'Daniel Morales', 'd.morales@apexcar.example', 'MANAGER', 1),
(1, 'Hannah Brooks', 'h.brooks@apexcar.example', 'AGENT', 1),
(1, 'Kevin Patel', 'k.patel@apexcar.example', 'MECHANIC', 1),
(2, 'Sofia Alvarez', 's.alvarez@apexcar.example', 'MANAGER', 1),
(2, 'Liam Carter', 'l.carter@apexcar.example', 'AGENT', 1),
(2, 'Noah Bennett', 'n.bennett@apexcar.example', 'MECHANIC', 1),
(3, 'Grace Lin', 'g.lin@apexcar.example', 'AGENT', 1),
(3, 'Marcus Hill', 'm.hill@apexcar.example', 'ADMIN', 0);

INSERT INTO customers (full_name, email, phone, driver_license_no, loyalty_tier, active) VALUES
('Rachel Kim', 'r.kim@mail.example', '213-555-0201', 'CA-D841201', 'GOLD', 1),
('David Thompson', 'd.thompson@mail.example', '310-555-0202', 'CA-D841202', 'SILVER', 1),
('Maya Rivera', 'm.rivera@mail.example', '626-555-0203', 'CA-D841203', 'STANDARD', 1),
('Omar Hassan', 'o.hassan@mail.example', '213-555-0204', 'CA-D841204', 'GOLD', 1),
('Emily Foster', 'e.foster@mail.example', '310-555-0205', 'CA-D841205', 'SILVER', 1),
('Lucas Nguyen', 'l.nguyen@mail.example', '626-555-0206', 'CA-D841206', 'STANDARD', 1),
('Chloe Martin', 'c.martin@mail.example', '213-555-0207', 'CA-D841207', 'STANDARD', 1),
('Ethan Reed', 'e.reed@mail.example', '310-555-0208', 'CA-D841208', 'STANDARD', 0);

INSERT INTO vehicle_categories (category_name, description, default_daily_rate) VALUES
('Compact', 'Fuel-efficient city hatchbacks and sedans', 48.00),
('Sedan', 'Midsize four-door passenger vehicles', 68.00),
('SUV', 'Spacious utility vehicles for family and highway travel', 95.00),
('Electric', 'Battery-electric zero-emission passenger cars', 110.00),
('Van', 'Multi-passenger and cargo transport vans', 125.00);

INSERT INTO vehicles (category_id, branch_id, plate_number, vin, make, model, model_year, daily_rate, mileage_km, condition_grade, status) VALUES
(1, 1, 'CA-7KLM101', '1HGCM82633A004301', 'Toyota', 'Corolla', 2024, 49.00, 18200, 'EXCELLENT', 'AVAILABLE'),
(1, 2, 'CA-7KLM102', '1HGCM82633A004302', 'Honda', 'Civic', 2023, 52.00, 26400, 'GOOD', 'AVAILABLE'),
(2, 1, 'CA-8PQR201', '1HGCM82633A004303', 'Toyota', 'Camry', 2024, 70.00, 14900, 'EXCELLENT', 'AVAILABLE'),
(2, 3, 'CA-8PQR202', '1HGCM82633A004304', 'Honda', 'Accord', 2023, 68.00, 31200, 'GOOD', 'AVAILABLE'),
(3, 2, 'CA-9SUV301', '1HGCM82633A004305', 'Toyota', 'RAV4', 2024, 96.00, 21500, 'EXCELLENT', 'AVAILABLE'),
(3, 2, 'CA-9SUV302', '1HGCM82633A004306', 'Ford', 'Explorer', 2023, 105.00, 38900, 'GOOD', 'AVAILABLE'),
(4, 1, 'CA-EV401', '5YJ3E1EA1NF004307', 'Tesla', 'Model 3', 2025, 115.00, 9400, 'EXCELLENT', 'AVAILABLE'),
(4, 3, 'CA-EV402', '5YJ3E1EA1NF004308', 'Hyundai', 'Ioniq 5', 2024, 108.00, 12800, 'EXCELLENT', 'AVAILABLE'),
(5, 1, 'CA-VAN501', '1FBSS3BL4DDA04309', 'Mercedes', 'Sprinter', 2022, 130.00, 54600, 'FAIR', 'MAINTENANCE'),
(3, 3, 'CA-9SUV303', '1HGCM82633A004310', 'Subaru', 'Outback', 2021, 88.00, 79200, 'FAIR', 'RETIRED');

INSERT INTO rentals (customer_id, handled_by, pickup_branch_id, return_branch_id, booked_at, start_at, end_at, status, purpose) VALUES
(1, 2, 1, 1, '2026-10-28 09:15:00', '2026-11-02 09:00:00', '2026-11-04 09:00:00', 'COMPLETED', 'Client site visits'),
(2, 5, 2, 2, '2026-10-30 14:20:00', '2026-11-03 10:00:00', '2026-11-06 10:00:00', 'COMPLETED', 'Airport business trip'),
(3, 7, 3, 3, '2026-11-01 11:00:00', '2026-11-05 08:00:00', '2026-11-05 20:00:00', 'COMPLETED', 'Day trip'),
(4, 2, 1, 2, '2026-11-04 16:40:00', '2026-11-08 09:00:00', '2026-11-11 09:00:00', 'COMPLETED', 'Regional conference'),
(5, 5, 2, 2, '2026-11-07 10:10:00', '2026-11-12 09:00:00', '2026-11-14 09:00:00', 'COMPLETED', 'Weekend family travel'),
(1, 2, 1, 1, '2026-11-10 09:00:00', '2026-11-15 09:00:00', '2026-11-17 09:00:00', 'COMPLETED', 'Executive airport run'),
(6, 7, 3, 1, '2026-11-14 13:30:00', '2026-11-18 10:00:00', '2026-11-20 10:00:00', 'CANCELLED', 'Schedule changed'),
(2, 5, 2, 2, '2026-11-17 15:00:00', '2026-11-21 09:00:00', '2026-11-23 09:00:00', 'CONFIRMED', 'Equipment transport'),
(4, 2, 1, 3, '2026-11-20 12:00:00', '2026-11-25 09:00:00', '2026-11-28 09:00:00', 'CONFIRMED', 'Holiday visit'),
(7, 5, 2, 1, '2026-11-24 08:45:00', '2026-11-30 12:00:00', '2026-12-02 12:00:00', 'ACTIVE', 'Cross-month business rental'),
(3, 7, 3, 3, '2026-11-26 17:00:00', '2026-12-05 09:00:00', '2026-12-07 09:00:00', 'PENDING', 'Weekend getaway');

INSERT INTO rental_items (rental_id, vehicle_id, daily_rate_agreed, notes) VALUES
(1, 7, 115.00, 'Full charge requested'),
(2, 5, 96.00, 'Airport terminal pickup'),
(2, 2, 52.00, 'Secondary team vehicle'),
(3, 8, 108.00, 'City range confirmed'),
(4, 3, 70.00, 'One-way dropoff'),
(4, 7, 115.00, 'Executive EV booking'),
(5, 6, 105.00, 'Child seat requested'),
(6, 1, 49.00, 'Standard compact'),
(7, 4, 68.00, 'Cancelled prior to pickup'),
(8, 5, 96.00, 'Repeat SUV customer'),
(9, 8, 108.00, 'Holiday multi-day'),
(10, 3, 70.00, 'Crosses Nov-Dec boundary'),
(11, 2, 52.00, 'Pending confirmation');

INSERT INTO maintenance_records (vehicle_id, reported_by, assigned_to, opened_at, closed_at, repair_status, cost, problem_description) VALUES
(9, 2, 3, '2026-11-12 09:00:00', NULL, 'IN_PROGRESS', 640.00, 'Transmission fluid leak and brake pad replacement'),
(6, 5, 6, '2026-10-20 08:30:00', '2026-10-22 16:00:00', 'RESOLVED', 285.50, 'Tire rotation and front wheel alignment'),
(1, 2, NULL, '2026-11-28 14:00:00', NULL, 'OPEN', 0.00, 'Windshield wiper replacement requested');
