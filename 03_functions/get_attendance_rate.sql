CREATE FUNCTION dbo.get_attendance_rate(@enrollment_id INT)
RETURNS DECIMAL(5,2) AS
BEGIN
    DECLARE @rate DECIMAL(5,2);
    SELECT @rate = ROUND(
        COUNT(CASE WHEN status = N'حاضر' THEN 1 END)*100.0/NULLIF(COUNT(*),0), 2
    )
    FROM attendance WHERE enrollment_id = @enrollment_id;
    RETURN @rate;
END;
GO
