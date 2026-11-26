
-- 1. Create database
CREATE DATABASE IF NOT EXISTS littlesteps_daycare;

USE littlesteps_daycare; 

-- 11 tables schema 
 2. Child
CREATE TABLE Child (
    id CHAR(36) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('male','female','other') NOT NULL,
    notes TEXT,
    created_at DATE NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- 3. Guardian
CREATE TABLE Guardian (
    id CHAR(36) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    relationship VARCHAR(50) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(120),
    occupation varchar(120) NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- 4. ChildGuardian
CREATE TABLE ChildGuardian (
    child_id CHAR(36) NOT NULL,
    guardian_id CHAR(36) NOT NULL,
    is_primary TINYINT(1) NOT NULL,

    is_primary_flag TINYINT
    GENERATED ALWAYS AS (
        CASE WHEN is_primary = 1 THEN 1 ELSE NULL END
    ) STORED,

    PRIMARY KEY (child_id, guardian_id),

    UNIQUE KEY uq_childguardian_primary
    (child_id, is_primary_flag),

    FOREIGN KEY (child_id)
    REFERENCES Child(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,

    FOREIGN KEY (guardian_id)
    REFERENCES Guardian(id)
    ON DELETE RESTRICT ON UPDATE CASCADE

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. Classroom
CREATE TABLE Classroom (
    id CHAR(36) NOT NULL,
    class_name VARCHAR(60) NOT NULL,
    age_group VARCHAR(40) NOT NULL,
    capacity INT UNSIGNED NOT NULL,

    PRIMARY KEY (id),
    UNIQUE KEY uq_classroom_name (class_name),

    CHECK (capacity > 0)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- 6. Enrollment
CREATE TABLE Enrollment (
    id CHAR(36) PRIMARY KEY,
    child_id CHAR(36) NOT NULL,
    classroom_id CHAR(36) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    status VARCHAR(20) NOT NULL,

    active_child_id CHAR(36)
        GENERATED ALWAYS AS (
            CASE
                WHEN status = 'active' THEN child_id
                ELSE NULL
            END
        ) STORED,

    FOREIGN KEY (child_id)
        REFERENCES Child(id),

    FOREIGN KEY (classroom_id)
        REFERENCES Classroom(id),

    UNIQUE (active_child_id),

    CHECK (status IN ('active', 'completed', 'cancelled'))
) ENGINE = InnoDB;


-- 7. Attendance
CREATE TABLE Attendance (
    id CHAR(36) NOT NULL,
    child_id CHAR(36) NOT NULL,
    classroom_id CHAR(36) NOT NULL,
    `date` DATE NOT NULL,
    check_in_time TIME NOT NULL,
    check_out_time TIME,
    status ENUM('checked-in','checked-out') NOT NULL,

    PRIMARY KEY (id),

    UNIQUE KEY uq_attendance_child_day (child_id, `date`),

    FOREIGN KEY (child_id)
    REFERENCES Child(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,

    FOREIGN KEY (classroom_id)
    REFERENCES Classroom(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,

    CHECK (
        check_out_time IS NULL
        OR check_out_time > check_in_time
    )

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- 8. AuthorizedPickup
CREATE TABLE AuthorizedPickup (
    id CHAR(36) NOT NULL,
    child_id CHAR(36) NOT NULL,
    guardian_id CHAR(36),
    full_name VARCHAR(100) NOT NULL,
    relationship VARCHAR(50) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    status ENUM('active','revoked') NOT NULL,

    PRIMARY KEY (id),

    FOREIGN KEY (child_id)
    REFERENCES Child(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,

    FOREIGN KEY (guardian_id)
    REFERENCES Guardian(id)
    ON DELETE RESTRICT ON UPDATE CASCADE

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- 9. PickupRecord
CREATE TABLE PickupRecord (
    id CHAR(36) NOT NULL,
    attendance_id CHAR(36) NOT NULL,
    authorized_pickup_id CHAR(36) NOT NULL,
    `time` TIME NOT NULL,

    PRIMARY KEY (id),

    UNIQUE KEY uq_pickuprecord_attendance_id (attendance_id),

    FOREIGN KEY (attendance_id)
    REFERENCES Attendance(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,

    FOREIGN KEY (authorized_pickup_id)
    REFERENCES AuthorizedPickup(id)
    ON DELETE RESTRICT ON UPDATE CASCADE

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- 10. FeePlan
CREATE TABLE FeePlan (
    id CHAR(36) NOT NULL,
    name VARCHAR(80) NOT NULL,
    frequency ENUM('weekly','monthly','quarterly','annually') NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    effective_from DATE NOT NULL,
    effective_to DATE,
    status ENUM('active','inactive') NOT NULL,

    PRIMARY KEY (id),

    CHECK (amount > 0)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- 11. Invoice
CREATE TABLE Invoice (
    id CHAR(36) NOT NULL,
    invoice_no VARCHAR(20) NOT NULL,
    child_id CHAR(36) NOT NULL,
    fee_plan_id CHAR(36) NOT NULL,
    billing_period_start DATE NOT NULL,
    billing_period_end DATE NOT NULL,
    issue_date DATE NOT NULL,
    due_date DATE NOT NULL,
    amount DECIMAL(10,2) NOT NULL,

    PRIMARY KEY (id),

    UNIQUE KEY uq_invoice_invoice_no (invoice_no),

    FOREIGN KEY (child_id)
    REFERENCES Child(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,

    FOREIGN KEY (fee_plan_id)
    REFERENCES FeePlan(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,

    CHECK (billing_period_end >= billing_period_start),
    CHECK (due_date >= issue_date),
    CHECK (amount > 0)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- 12. Payment
CREATE TABLE Payment (
    id CHAR(36) NOT NULL,
    invoice_id CHAR(36) NOT NULL,
    payment_date DATE NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    method ENUM('cash','card','bank-transfer','upi') NOT NULL,
    reference VARCHAR(60),

    PRIMARY KEY (id),

    FOREIGN KEY (invoice_id)
    REFERENCES Invoice(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,

    CHECK (amount > 0)

) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO Classroom
(id, class_name, age_group, capacity)
VALUES
(UUID(), 'Tiny Teddies', '1.5 - 2 years', 10),
(UUID(), 'Bluebirds', '2 - 3 years', 12),
(UUID(), 'Sunflowers', '3 - 4 years', 15),
(UUID(), 'Rainbows', '4 - 5 years', 14);