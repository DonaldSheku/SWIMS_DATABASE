-- =====================================================
-- Smart Water Infrastructure Management System (SWIMS)
-- =====================================================


-- =====================================================
-- SECTION 1: TABLE CREATION
-- =====================================================

CREATE TABLE Communities (
    community_id SERIAL PRIMARY KEY,
    community_name VARCHAR(100) NOT NULL,
    household_count INT NOT NULL,
    location VARCHAR(100) NOT NULL
);

CREATE TABLE Water_Tanks (
    tank_id SERIAL PRIMARY KEY,
    community_id INT NOT NULL,
    tank_code VARCHAR(20) UNIQUE NOT NULL,
    capacity_litres DECIMAL(10,2) NOT NULL,
    current_level DECIMAL(10,2) NOT NULL,
    installation_date DATE,
    status VARCHAR(20) NOT NULL,

    CONSTRAINT fk_tank_community
    FOREIGN KEY (community_id)
    REFERENCES Communities(community_id)
);

CREATE TABLE Sensors (
    sensor_id SERIAL PRIMARY KEY,
    tank_id INT NOT NULL,
    sensor_code VARCHAR(20) UNIQUE NOT NULL,
    sensor_type VARCHAR(50) NOT NULL,
    installation_date DATE,
    status VARCHAR(20),

    CONSTRAINT fk_sensor_tank
    FOREIGN KEY (tank_id)
    REFERENCES Water_Tanks(tank_id)
);

CREATE TABLE Sensor_Readings (
    reading_id SERIAL PRIMARY KEY,
    sensor_id INT NOT NULL,
    reading_value DECIMAL(10,2) NOT NULL,
    reading_unit VARCHAR(20) NOT NULL,
    reading_time TIMESTAMP NOT NULL,
    status VARCHAR(20),

    CONSTRAINT fk_reading_sensor
    FOREIGN KEY (sensor_id)
    REFERENCES Sensors(sensor_id)
);

CREATE TABLE Valves (
    valve_id SERIAL PRIMARY KEY,
    tank_id INT UNIQUE NOT NULL,
    valve_code VARCHAR(20) UNIQUE NOT NULL,
    valve_status VARCHAR(10) NOT NULL
    CHECK (valve_status IN ('OPEN','CLOSED')),
    installation_date DATE,

    CONSTRAINT fk_valve_tank
    FOREIGN KEY (tank_id)
    REFERENCES Water_Tanks(tank_id)
);

CREATE TABLE Alerts (
    alert_id SERIAL PRIMARY KEY,
    tank_id INT NOT NULL,
    alert_type VARCHAR(50) NOT NULL,
    alert_message TEXT NOT NULL,
    alert_date TIMESTAMP NOT NULL,
    resolved BOOLEAN DEFAULT FALSE,

    CONSTRAINT fk_alert_tank
    FOREIGN KEY (tank_id)
    REFERENCES Water_Tanks(tank_id)
);

CREATE TABLE Water_Transactions (
    transaction_id SERIAL PRIMARY KEY,
    tank_id INT NOT NULL,
    transaction_type VARCHAR(20) NOT NULL
    CHECK (transaction_type IN ('INFLOW','USAGE')),
    litres DECIMAL(10,2) NOT NULL,
    transaction_date TIMESTAMP NOT NULL,
    level_after DECIMAL(10,2),

    CONSTRAINT fk_transaction_tank
    FOREIGN KEY (tank_id)
    REFERENCES Water_Tanks(tank_id)
);

CREATE TABLE Equipment (
    equipment_id SERIAL PRIMARY KEY,
    tank_id INT NOT NULL,
    equipment_name VARCHAR(100) NOT NULL,
    equipment_type VARCHAR(50) NOT NULL,
    installation_date DATE,
    status VARCHAR(20),

    CONSTRAINT fk_equipment_tank
    FOREIGN KEY (tank_id)
    REFERENCES Water_Tanks(tank_id)
);

CREATE TABLE Technicians (
    technician_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    phone_number VARCHAR(20),
    email VARCHAR(100),
    specialisation VARCHAR(50)
);

CREATE TABLE Maintenance (
    maintenance_id SERIAL PRIMARY KEY,
    technician_id INT NOT NULL,
    equipment_id INT NOT NULL,
    maintenance_type VARCHAR(50) NOT NULL,
    maintenance_date DATE NOT NULL,
    notes TEXT,

    CONSTRAINT fk_maintenance_technician
    FOREIGN KEY (technician_id)
    REFERENCES Technicians(technician_id),

    CONSTRAINT fk_maintenance_equipment
    FOREIGN KEY (equipment_id)
    REFERENCES Equipment(equipment_id)
);


-- =====================================================
-- SECTION 2: SAMPLE DATA
-- =====================================================

INSERT INTO Communities
(community_name, household_count, location)
VALUES
('New England Ville',950,'Western Area Rural'),
('Tengeh Town',800,'Western Area Rural'),
('Waterloo',1500,'Western Area Rural'),
('Wellington',1300,'Freetown East'),
('Calaba Town',1100,'Freetown East'),
('Kissy',1450,'Freetown East'),
('Aberdeen',1200,'Freetown West');

INSERT INTO Water_Tanks
(community_id,tank_code,capacity_litres,current_level,installation_date,status)
VALUES
(1,'NEV-T1',50000,42000,'2025-01-15','ACTIVE'),
(2,'TEN-T1',45000,18000,'2025-01-20','ACTIVE'),
(3,'WAT-T1',60000,51000,'2025-02-05','ACTIVE'),
(4,'WEL-T1',55000,30000,'2025-02-18','ACTIVE'),
(5,'CAL-T1',50000,17000,'2025-03-01','MAINTENANCE'),
(6,'KIS-T1',55000,39000,'2025-03-15','ACTIVE'),
(7,'ABD-T1',50000,44000,'2025-04-01','ACTIVE');

INSERT INTO Sensors
(tank_id,sensor_code,sensor_type,installation_date,status)
VALUES
(1,'US-NEV-01','Ultrasonic','2025-01-15','ACTIVE'),
(2,'US-TEN-01','Ultrasonic','2025-01-20','ACTIVE'),
(3,'US-WAT-01','Ultrasonic','2025-02-05','ACTIVE'),
(4,'US-WEL-01','Ultrasonic','2025-02-18','ACTIVE'),
(5,'FL-CAL-01','Flow','2025-03-01','ACTIVE'),
(6,'FL-KIS-01','Flow','2025-03-15','ACTIVE'),
(7,'US-ABD-01','Ultrasonic','2025-04-01','ACTIVE');

INSERT INTO Sensor_Readings
(sensor_id,reading_value,reading_unit,reading_time,status)
VALUES
(1,84.00,'%','2026-11-01 08:00:00','NORMAL'),
(2,40.00,'%','2026-11-01 08:05:00','WARNING'),
(3,85.00,'%','2026-11-01 08:10:00','NORMAL'),
(4,55.00,'%','2026-11-01 08:15:00','NORMAL'),
(5,1150.00,'L/min','2026-11-01 08:20:00','NORMAL'),
(6,980.00,'L/min','2026-11-01 08:25:00','NORMAL'),
(7,88.00,'%','2026-11-01 08:30:00','NORMAL');

INSERT INTO Valves
(tank_id,valve_code,valve_status,installation_date)
VALUES
(1,'VAL-NEV-01','OPEN','2025-01-15'),
(2,'VAL-TEN-01','OPEN','2025-01-20'),
(3,'VAL-WAT-01','OPEN','2025-02-05'),
(4,'VAL-WEL-01','OPEN','2025-02-18'),
(5,'VAL-CAL-01','CLOSED','2025-03-01'),
(6,'VAL-KIS-01','OPEN','2025-03-15'),
(7,'VAL-ABD-01','OPEN','2025-04-01');

INSERT INTO Alerts
(tank_id,alert_type,alert_message,alert_date,resolved)
VALUES
(2,'LOW_WATER','Tank level has dropped to 40%','2026-11-01 09:00:00',FALSE),
(5,'LOW_WATER','Tank level below 35%','2026-11-01 09:05:00',FALSE),
(5,'MAINTENANCE_REQUIRED','Tank currently undergoing inspection','2026-11-01 09:10:00',FALSE),
(3,'HIGH_USAGE','Consumption increase detected','2026-11-01 09:15:00',TRUE),
(6,'FLOW_ALERT','Abnormal flow variation detected','2026-11-01 09:20:00',FALSE),
(1,'ROUTINE_INSPECTION','Monthly inspection due','2026-11-01 09:30:00',FALSE),
(7,'SYSTEM_CHECK','Quarterly equipment audit required','2026-11-01 09:45:00',TRUE);

INSERT INTO Water_Transactions
(tank_id,transaction_type,litres,transaction_date,level_after)
VALUES
(1,'INFLOW',5000,'2026-11-01 06:00:00',42000),
(2,'USAGE',3000,'2026-11-01 06:15:00',18000),
(3,'INFLOW',7000,'2026-11-01 06:30:00',51000),
(4,'USAGE',2500,'2026-11-01 06:45:00',30000),
(5,'USAGE',4500,'2026-11-01 07:00:00',17000),
(6,'INFLOW',3500,'2026-11-01 07:15:00',39000),
(7,'INFLOW',4000,'2026-11-01 07:30:00',44000);

INSERT INTO Equipment
(tank_id,equipment_name,equipment_type,installation_date,status)
VALUES
(1,'Ultrasonic Sensor NEV-01','Sensor','2025-01-15','ACTIVE'),
(2,'Valve Unit TEN-01','Valve','2025-01-20','ACTIVE'),
(3,'Ultrasonic Sensor WAT-01','Sensor','2025-02-05','ACTIVE'),
(4,'Valve Unit WEL-01','Valve','2025-02-18','ACTIVE'),
(5,'Flow Sensor CAL-01','Sensor','2025-03-01','UNDER_REPAIR'),
(6,'Valve Unit KIS-01','Valve','2025-03-15','ACTIVE'),
(7,'Ultrasonic Sensor ABD-01','Sensor','2025-04-01','ACTIVE');

INSERT INTO Technicians
(first_name,last_name,phone_number,email,specialisation)
VALUES
('Ibrahim','Sesay','076111111','ibrahim@guma.sl','Valve Systems'),
('Mariama','Kamara','076222222','mariama@guma.sl','Sensor Maintenance'),
('John','Koroma','076333333','john@guma.sl','General Maintenance'),
('Abdul','Bangura','076444444','abdul@guma.sl','Tank Inspection'),
('Fatmata','Turay','076555555','fatmata@guma.sl','Flow Systems'),
('Alusine','Kanu','076666666','alusine@guma.sl','Valve Systems'),
('Hawa','Conteh','076777777','hawa@guma.sl','Sensor Calibration');

INSERT INTO Maintenance
(technician_id,equipment_id,maintenance_type,maintenance_date,notes)
VALUES
(1,2,'Inspection','2026-10-01','Valve operating within expected parameters'),
(2,1,'Calibration','2026-10-05','Ultrasonic sensor recalibrated'),
(3,4,'Repair','2026-10-10','Minor valve leakage repaired'),
(4,5,'Inspection','2026-10-15','Flow sensor fault identified'),
(5,5,'Replacement','2026-10-18','Faulty sensor components replaced'),
(6,6,'Cleaning','2026-10-22','Valve unit cleaned and tested'),
(7,7,'Calibration','2026-10-28','Sensor measurement accuracy restored');

CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- SECTION 3: ADVANCED SQL QUERIES
-- =====================================================

-- Query 1: Communities and Their Tanks

SELECT c.community_name,
       w.tank_code,
       w.current_level,
       w.status
FROM communities c
INNER JOIN water_tanks w
ON c.community_id = w.community_id;


-- Query 2: Tanks and Sensors

SELECT w.tank_code,
       s.sensor_code,
       s.sensor_type,
       s.status
FROM water_tanks w
INNER JOIN sensors s
ON w.tank_id = s.tank_id;


-- Query 3: Sensors and Their Readings

SELECT s.sensor_code,
       sr.reading_value,
       sr.reading_unit,
       sr.status
FROM sensors s
INNER JOIN sensor_readings sr
ON s.sensor_id = sr.sensor_id;


-- Query 4: Technician Maintenance History

SELECT t.first_name,
       t.last_name,
       e.equipment_name,
       m.maintenance_type,
       m.maintenance_date
FROM maintenance m
INNER JOIN technicians t
ON m.technician_id = t.technician_id
INNER JOIN equipment e
ON m.equipment_id = e.equipment_id;


-- Query 5: Tanks and Alerts (LEFT JOIN)

SELECT w.tank_code,
       a.alert_type,
       a.alert_message,
       a.resolved
FROM water_tanks w
LEFT JOIN alerts a
ON w.tank_id = a.tank_id;


-- Query 6: Communities With Low Water Levels

SELECT c.community_name,
       w.tank_code,
       w.current_level,
       w.capacity_litres
FROM communities c
INNER JOIN water_tanks w
ON c.community_id = w.community_id
WHERE w.current_level <
      (w.capacity_litres * 0.35);


-- Query 7: Unresolved Alerts

SELECT alert_type,
       alert_message,
       alert_date
FROM alerts
WHERE resolved = FALSE;


-- Query 8: Alert Details (RIGHT JOIN)

SELECT w.tank_code,
       a.alert_type,
       a.alert_message,
       a.alert_date
FROM water_tanks w
RIGHT JOIN alerts a
ON w.tank_id = a.tank_id;


-- =====================================================
-- SECTION 4: VIEWS
-- =====================================================

CREATE VIEW vw_tank_status AS
SELECT c.community_name,
       w.tank_code,
       w.current_level
FROM communities c
INNER JOIN water_tanks w
ON c.community_id = w.community_id;


CREATE VIEW vw_maintenance_history AS
SELECT t.first_name,
       t.last_name,
       e.equipment_name,
       m.maintenance_type,
       m.maintenance_date
FROM maintenance m
INNER JOIN technicians t
ON m.technician_id = t.technician_id
INNER JOIN equipment e
ON m.equipment_id = e.equipment_id;


CREATE VIEW vw_tank_alerts AS
SELECT w.tank_code,
       a.alert_type,
       a.alert_message,
       a.resolved
FROM water_tanks w
LEFT JOIN alerts a
ON w.tank_id = a.tank_id;


CREATE VIEW vw_alert_details AS
SELECT w.tank_code,
       a.alert_type,
       a.alert_message,
       a.alert_date
FROM water_tanks w
RIGHT JOIN alerts a
ON w.tank_id = a.tank_id;


-- =====================================================
-- SECTION 5: TRIGGERS
-- =====================================================

CREATE OR REPLACE FUNCTION create_low_water_alert()
RETURNS TRIGGER AS $$
BEGIN

    IF NEW.current_level < (NEW.capacity_litres * 0.35) THEN

        INSERT INTO alerts (
            tank_id,
            alert_type,
            alert_message,
            alert_date,
            resolved
        )
        VALUES (
            NEW.tank_id,
            'LOW_WATER',
            'Tank level below 35%',
            CURRENT_TIMESTAMP,
            FALSE
        );

    END IF;

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_low_water_alert
AFTER UPDATE ON water_tanks
FOR EACH ROW
EXECUTE FUNCTION create_low_water_alert();


CREATE OR REPLACE FUNCTION resolve_low_water_alert()
RETURNS TRIGGER AS $$
BEGIN

    IF NEW.current_level >= (NEW.capacity_litres * 0.35) THEN

        UPDATE alerts
        SET resolved = TRUE
        WHERE tank_id = NEW.tank_id
        AND alert_type = 'LOW_WATER'
        AND resolved = FALSE;

    END IF;

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_resolve_low_water_alert
AFTER UPDATE ON water_tanks
FOR EACH ROW
EXECUTE FUNCTION resolve_low_water_alert();


-- =====================================================
-- SECTION 6: STORED PROCEDURES
-- =====================================================

CREATE OR REPLACE PROCEDURE process_water_usage(
    p_tank_id INT,
    p_litres_used DECIMAL
)
LANGUAGE plpgsql
AS $$
BEGIN

    UPDATE water_tanks
    SET current_level = current_level - p_litres_used
    WHERE tank_id = p_tank_id;

    INSERT INTO water_transactions(
        tank_id,
        transaction_type,
        litres,
        transaction_date,
        level_after
    )
    VALUES(
        p_tank_id,
        'USAGE',
        p_litres_used,
        CURRENT_TIMESTAMP,
        (
            SELECT current_level
            FROM water_tanks
            WHERE tank_id = p_tank_id
        )
    );

END;
$$;


CREATE OR REPLACE PROCEDURE refill_tank(
    p_tank_id INT,
    p_litres_added DECIMAL
)
LANGUAGE plpgsql
AS $$
BEGIN

    UPDATE water_tanks
    SET current_level = current_level + p_litres_added
    WHERE tank_id = p_tank_id;

    INSERT INTO water_transactions(
        tank_id,
        transaction_type,
        litres,
        transaction_date,
        level_after
    )
    VALUES(
        p_tank_id,
        'INFLOW',
        p_litres_added,
        CURRENT_TIMESTAMP,
        (
            SELECT current_level
            FROM water_tanks
            WHERE tank_id = p_tank_id
        )
    );

END;
$$;


-- =====================================================
-- SECTION 7: TESTING EVIDENCE
-- =====================================================

-- Display Sample Data

SELECT * FROM communities;
SELECT * FROM water_tanks;
SELECT * FROM technicians;


-- Test Views

SELECT * FROM vw_tank_status;
SELECT * FROM vw_maintenance_history;
SELECT * FROM vw_tank_alerts;
SELECT * FROM vw_alert_details;


-- Trigger Test 1

SELECT * FROM alerts;

UPDATE water_tanks
SET current_level = 10000
WHERE tank_id = 1;

SELECT * FROM alerts;


-- Trigger Test 2

UPDATE water_tanks
SET current_level = 30000
WHERE tank_id = 2;

SELECT *
FROM alerts
WHERE tank_id = 2;


-- Stored Procedure Test 1

CALL process_water_usage(2,3000);

SELECT * FROM water_transactions;


-- Stored Procedure Test 2

CALL refill_tank(2,5000);

SELECT * FROM water_transactions;