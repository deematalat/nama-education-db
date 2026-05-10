-- مركز نماء للتنمية المجتمعية — إنشاء الجداول

CREATE TABLE programs (
    program_id    INT IDENTITY(1,1) PRIMARY KEY,
    program_name  NVARCHAR(150) NOT NULL,
    description   NVARCHAR(MAX),
    start_date    DATE,
    end_date      DATE,
    donor_name    NVARCHAR(100),
    target_count  INT,
    budget        DECIMAL(12,2),
    year          INT DEFAULT 2
);
GO

CREATE TABLE learning_centers (
    center_id       INT IDENTITY(1,1) PRIMARY KEY,
    center_name     NVARCHAR(100) NOT NULL,
    location        NVARCHAR(200),
    governorate     NVARCHAR(50),
    capacity        INT,
    supervisor_name NVARCHAR(100),
    contact_phone   VARCHAR(20),
    is_active       BIT DEFAULT 1
);
GO

CREATE TABLE beneficiaries (
    beneficiary_id  INT IDENTITY(1,1) PRIMARY KEY,
    national_id     VARCHAR(20) UNIQUE NOT NULL,
    full_name       NVARCHAR(100) NOT NULL,
    date_of_birth   DATE NOT NULL,
    gender          NVARCHAR(10) CHECK (gender IN (N'ذكر', N'أنثى')),
    governorate     NVARCHAR(50),
    area            NVARCHAR(100),
    guardian_name   NVARCHAR(100),
    guardian_phone  VARCHAR(20),
    status          NVARCHAR(20) DEFAULT N'نشط',
    noor_program_id VARCHAR(50),
    created_at      DATETIME DEFAULT GETDATE()
);
GO

CREATE TABLE staff (
    staff_id   INT IDENTITY(1,1) PRIMARY KEY,
    full_name  NVARCHAR(100) NOT NULL,
    role       NVARCHAR(100),
    center_id  INT REFERENCES learning_centers(center_id),
    phone      VARCHAR(20),
    email      VARCHAR(100),
    hire_date  DATE,
    is_active  BIT DEFAULT 1
);
GO

CREATE TABLE enrollments (
    enrollment_id     INT IDENTITY(1,1) PRIMARY KEY,
    beneficiary_id    INT REFERENCES beneficiaries(beneficiary_id),
    center_id         INT REFERENCES learning_centers(center_id),
    program_id        INT REFERENCES programs(program_id),
    enrollment_date   DATE DEFAULT GETDATE(),
    completion_status NVARCHAR(30) DEFAULT N'جارٍ',
    UNIQUE (beneficiary_id, program_id)
);
GO

CREATE TABLE attendance (
    attendance_id INT IDENTITY(1,1) PRIMARY KEY,
    enrollment_id INT REFERENCES enrollments(enrollment_id),
    session_date  DATE NOT NULL,
    status        NVARCHAR(20) CHECK (status IN (N'حاضر',N'غائب',N'متأخر',N'معذور')),
    notes         NVARCHAR(500),
    recorded_by   INT REFERENCES staff(staff_id)
);
GO

CREATE TABLE indicators (
    indicator_id     INT IDENTITY(1,1) PRIMARY KEY,
    program_id       INT REFERENCES programs(program_id),
    indicator_name   NVARCHAR(200) NOT NULL,
    indicator_code   VARCHAR(50),
    target_value     DECIMAL(10,2),
    measurement_unit NVARCHAR(50),
    frequency        NVARCHAR(30)
);
GO

CREATE TABLE indicator_measurements (
    measurement_id   INT IDENTITY(1,1) PRIMARY KEY,
    indicator_id     INT REFERENCES indicators(indicator_id),
    measurement_date DATE,
    actual_value     DECIMAL(10,2),
    reporting_period VARCHAR(50),
    notes            NVARCHAR(500),
    verified_by      NVARCHAR(100)
);
GO
