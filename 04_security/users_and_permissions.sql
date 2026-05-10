-- الموظف الميداني
CREATE LOGIN field_worker WITH PASSWORD = 'F!eld@2024';
CREATE USER  field_worker FOR LOGIN field_worker;
GRANT INSERT ON attendance    TO field_worker;
DENY  SELECT ON beneficiaries TO field_worker;
GO
-- مشرف المركز
CREATE LOGIN supervisor WITH PASSWORD = 'Sup3rv!sor@24';
CREATE USER  supervisor FOR LOGIN supervisor;
GRANT INSERT, SELECT ON attendance  TO supervisor;
GRANT INSERT, SELECT ON enrollments TO supervisor;
GO
-- مدير المشروع
CREATE LOGIN project_manager WITH PASSWORD = 'Mgr@N@ma2024';
CREATE USER  project_manager FOR LOGIN project_manager;
GRANT SELECT ON vw_monthly_attendance    TO project_manager;
GRANT SELECT ON vw_indicator_dashboard   TO project_manager;
GRANT SELECT ON vw_beneficiaries_summary TO project_manager;
GO
-- Power BI
CREATE LOGIN powerbi_reader WITH PASSWORD = 'PBI@R3ad!24';
CREATE USER  powerbi_reader FOR LOGIN powerbi_reader;
GRANT SELECT ON vw_monthly_attendance    TO powerbi_reader;
GRANT SELECT ON vw_indicator_dashboard   TO powerbi_reader;
GRANT SELECT ON vw_beneficiaries_summary TO powerbi_reader;
GO
