-- جدول مؤقت للاستيراد
CREATE TABLE attendance_staging (
    national_id    VARCHAR(20),
    center_name    NVARCHAR(100),
    session_date   DATE,
    status         NVARCHAR(20),
    notes          NVARCHAR(500),
    recorded_by_id INT,
    imported_at    DATETIME DEFAULT GETDATE()
);
GO
-- استيراد CSV
BULK INSERT attendance_staging
FROM 'C:\kobo_exports\attendance_latest.csv'
WITH (FIELDTERMINATOR=',', ROWTERMINATOR='\n', FIRSTROW=2, CODEPAGE='65001');
GO
-- نقل للجدول الرئيسي
INSERT INTO attendance (enrollment_id, session_date, status, notes, recorded_by)
SELECT e.enrollment_id, s.session_date, s.status, s.notes, s.recorded_by_id
FROM attendance_staging s
JOIN beneficiaries b ON s.national_id = b.national_id
JOIN enrollments   e ON b.beneficiary_id = e.beneficiary_id
WHERE s.status IN (N'حاضر',N'غائب',N'متأخر',N'معذور')
  AND NOT EXISTS (
      SELECT 1 FROM attendance a
      WHERE a.enrollment_id = e.enrollment_id AND a.session_date = s.session_date
  );
GO
TRUNCATE TABLE attendance_staging;
GO
