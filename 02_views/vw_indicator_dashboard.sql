CREATE VIEW vw_indicator_dashboard AS
SELECT
    p.program_name AS البرنامج,
    i.indicator_code AS كود_المؤشر,
    i.indicator_name AS المؤشر,
    i.target_value AS المستهدف,
    im.actual_value AS المحقق,
    ROUND(im.actual_value*100.0/NULLIF(i.target_value,0),2) AS نسبة_الإنجاز,
    im.reporting_period AS فترة_التقرير,
    CASE
        WHEN im.actual_value >= i.target_value         THEN N'محقق'
        WHEN im.actual_value >= i.target_value * 0.75  THEN N'قيد التحقق'
        ELSE N'متأخر'
    END AS الحالة
FROM indicator_measurements im
JOIN indicators i ON im.indicator_id = i.indicator_id
JOIN programs   p ON i.program_id    = p.program_id;
GO
