-- فهارس لتحسين الأداء
CREATE INDEX idx_beneficiary_noor   ON beneficiaries(noor_program_id);
CREATE INDEX idx_beneficiary_status ON beneficiaries(status);
CREATE INDEX idx_attendance_date    ON attendance(session_date);
CREATE INDEX idx_enrollment_program ON enrollments(program_id, completion_status);
CREATE INDEX idx_indicator_period   ON indicator_measurements(indicator_id, reporting_period);
GO
