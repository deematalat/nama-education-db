CREATE VIEW vw_beneficiaries_summary AS
SELECT
    lc.center_name AS المركز,
    p.program_name AS البرنامج,
    COUNT(*) AS إجمالي_المسجلين,
    COUNT(CASE WHEN b.gender = N'ذكر'              THEN 1 END) AS ذكور,
    COUNT(CASE WHEN b.gender = N'أنثى'             THEN 1 END) AS إناث,
    COUNT(CASE WHEN e.completion_status = N'مكتمل' THEN 1 END) AS مكتملون
FROM enrollments e
JOIN beneficiaries    b  ON e.beneficiary_id = b.beneficiary_id
JOIN learning_centers lc ON e.center_id      = lc.center_id
JOIN programs         p  ON e.program_id     = p.program_id
GROUP BY lc.center_name, p.program_name;
GO
