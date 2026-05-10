CREATE VIEW vw_monthly_attendance AS
SELECT
    lc.center_name AS المركز,
    DATEADD(month, DATEDIFF(month,0,a.session_date), 0) AS الشهر,
    COUNT(CASE WHEN a.status = N'حاضر' THEN 1 END) AS عدد_الحضور,
    COUNT(CASE WHEN a.status = N'غائب' THEN 1 END) AS عدد_الغياب,
    ROUND(COUNT(CASE WHEN a.status = N'حاضر' THEN 1 END)*100.0/NULLIF(COUNT(*),0),2) AS نسبة_الحضور
FROM attendance a
JOIN enrollments e ON a.enrollment_id = e.enrollment_id
JOIN learning_centers lc ON e.center_id = lc.center_id
GROUP BY lc.center_name, DATEADD(month, DATEDIFF(month,0,a.session_date), 0);
GO
