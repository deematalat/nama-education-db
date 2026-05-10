# نظام إدارة بيانات التعليم المجتمعي
### مركز نماء للتنمية المجتمعية — فلسطين

> منظومة متكاملة لإدارة بيانات المستفيدين، تتبع الحضور، وقياس مؤشرات الأداء لمشاريع التعليم الممولة دولياً.

---

## نظرة عامة على المشروع

صُمِّم هذا النظام لدعم **مركز نماء للتنمية المجتمعية** في إدارة بيانات برنامجه التعليمي الموجّه للأطفال المهمشين في الضفة الغربية وغزة. يُغطي النظام دورة البيانات كاملةً: من الجمع الميداني عبر KoboToolbox، مروراً بالتخزين والمعالجة في SQL Server، وصولاً إلى التقارير التفاعلية في Power BI.

| البند | التفاصيل |
|---|---|
| المؤسسة | مركز نماء للتنمية المجتمعية |
| نطاق العمل | الضفة الغربية — قطاع غزة |
| المستفيدون المستهدفون | 850+ طفل ضمن برنامج دعم التعليم |
| عدد المراكز | 6 مراكز تعليمية مجتمعية |
| جهة التمويل | UNICEF / برنامج نور |
| فترة المشروع | 2024 — 2026 |

---

## المشكلة التي يحلّها النظام

كانت المؤسسة تعتمد على ملفات Excel متفرقة لتتبع حضور المستفيدين، مما أدى إلى:

- **تضارب البيانات** بين المراكز المختلفة
- **تأخر إعداد تقارير المانح** بسبب التجميع اليدوي
- **غياب المؤشرات الفورية** للكشف المبكر عن الانقطاع الدراسي
- **صعوبة التدقيق** في صحة البيانات الميدانية

---

## الحل المُنفَّذ

### المكونات الرئيسية

```
[جمع البيانات]          [التخزين والمعالجة]       [العرض والتقارير]
KoboToolbox/XLSForms → SQL Server 2019       → Power BI Dashboard
     ↓                        ↓                        ↓
نماذج رقمية ميدانية    قاعدة بيانات علائقية    تقارير تفاعلية للمانح
```

---

## قاعدة البيانات — SQL Server

### هيكل الجداول

```sql
-- المستفيدون
CREATE TABLE beneficiaries (
    beneficiary_id   SERIAL PRIMARY KEY,
    national_id      VARCHAR(20)  UNIQUE NOT NULL,
    full_name        NVARCHAR(100) NOT NULL,
    date_of_birth    DATE NOT NULL,
    gender           NVARCHAR(10) CHECK (gender IN (N'ذكر', N'أنثى')),
    governorate      NVARCHAR(50),
    guardian_phone   VARCHAR(20),
    noor_program_id  VARCHAR(50),
    status           NVARCHAR(20) DEFAULT N'نشط',
    created_at       DATETIME DEFAULT GETDATE()
);

-- المراكز التعليمية
CREATE TABLE learning_centers (
    center_id       INT IDENTITY(1,1) PRIMARY KEY,
    center_name     NVARCHAR(100) NOT NULL,
    location        NVARCHAR(200),
    governorate     NVARCHAR(50),
    capacity        INT,
    supervisor_name NVARCHAR(100),
    is_active       BIT DEFAULT 1
);

-- التسجيل في البرامج (جدول الربط المحوري)
CREATE TABLE enrollments (
    enrollment_id     INT IDENTITY(1,1) PRIMARY KEY,
    beneficiary_id    INT REFERENCES beneficiaries(beneficiary_id),
    center_id         INT REFERENCES learning_centers(center_id),
    program_id        INT REFERENCES programs(program_id),
    enrollment_date   DATE DEFAULT GETDATE(),
    completion_status NVARCHAR(30) DEFAULT N'جارٍ',
    UNIQUE (beneficiary_id, program_id)
);

-- الحضور اليومي
CREATE TABLE attendance (
    attendance_id  INT IDENTITY(1,1) PRIMARY KEY,
    enrollment_id  INT REFERENCES enrollments(enrollment_id),
    session_date   DATE NOT NULL,
    status         NVARCHAR(20) CHECK (status IN (N'حاضر', N'غائب', N'متأخر', N'معذور')),
    recorded_by    INT REFERENCES staff(staff_id),
    notes          NVARCHAR(500)
);

-- مؤشرات الأداء KPIs
CREATE TABLE indicators (
    indicator_id    INT IDENTITY(1,1) PRIMARY KEY,
    program_id      INT REFERENCES programs(program_id),
    indicator_code  VARCHAR(50),
    indicator_name  NVARCHAR(200),
    target_value    DECIMAL(10,2),
    measurement_unit NVARCHAR(50),
    frequency       NVARCHAR(30)
);
```

### Views جاهزة للتقارير

```sql
-- تقرير الحضور الشهري
CREATE VIEW vw_monthly_attendance AS
SELECT
    lc.center_name AS المركز,
    DATEADD(month, DATEDIFF(month,0,a.session_date), 0) AS الشهر,
    COUNT(CASE WHEN a.status = N'حاضر' THEN 1 END) AS عدد_الحضور,
    COUNT(CASE WHEN a.status = N'غائب' THEN 1 END) AS عدد_الغياب,
    ROUND(
        COUNT(CASE WHEN a.status = N'حاضر' THEN 1 END) * 100.0
        / NULLIF(COUNT(*), 0), 2
    ) AS نسبة_الحضور
FROM attendance a
JOIN enrollments e   ON a.enrollment_id = e.enrollment_id
JOIN learning_centers lc ON e.center_id = lc.center_id
GROUP BY lc.center_name,
         DATEADD(month, DATEDIFF(month,0,a.session_date), 0);
GO

-- لوحة مؤشرات الأداء للمانح
CREATE VIEW vw_indicator_dashboard AS
SELECT
    p.program_name       AS البرنامج,
    i.indicator_code     AS كود_المؤشر,
    i.indicator_name     AS المؤشر,
    i.target_value       AS المستهدف,
    im.actual_value      AS المحقق,
    ROUND(im.actual_value * 100.0 / NULLIF(i.target_value,0), 2) AS نسبة_الإنجاز,
    im.reporting_period  AS فترة_التقرير,
    CASE
        WHEN im.actual_value >= i.target_value         THEN N'محقق'
        WHEN im.actual_value >= i.target_value * 0.75  THEN N'قيد التحقق'
        ELSE N'متأخر'
    END AS الحالة
FROM indicator_measurements im
JOIN indicators i ON im.indicator_id = i.indicator_id
JOIN programs   p ON i.program_id    = p.program_id;
GO
```

### دوال مساعدة

```sql
-- حساب نسبة حضور مستفيد
CREATE FUNCTION dbo.get_attendance_rate(@enrollment_id INT)
RETURNS DECIMAL(5,2) AS
BEGIN
    DECLARE @rate DECIMAL(5,2);
    SELECT @rate = ROUND(
        COUNT(CASE WHEN status = N'حاضر' THEN 1 END) * 100.0
        / NULLIF(COUNT(*), 0), 2
    )
    FROM attendance
    WHERE enrollment_id = @enrollment_id;
    RETURN @rate;
END;
GO
```

---

## إدارة الصلاحيات

نظام صلاحيات متدرج يحمي البيانات الحساسة:

```sql
-- موظف ميداني: إدخال حضور فقط
CREATE LOGIN field_worker WITH PASSWORD = '...';
GRANT INSERT ON attendance TO field_worker;
DENY  SELECT ON beneficiaries TO field_worker;

-- مشرف مركز: إدخال + عرض
GRANT INSERT, SELECT ON attendance  TO supervisor;
GRANT INSERT, SELECT ON enrollments TO supervisor;

-- مدير المشروع: تقارير فقط
GRANT SELECT ON vw_monthly_attendance    TO project_manager;
GRANT SELECT ON vw_indicator_dashboard   TO project_manager;
DENY  SELECT ON beneficiaries            TO project_manager;

-- Power BI: قراءة Views فقط
GRANT SELECT ON vw_monthly_attendance    TO powerbi_reader;
GRANT SELECT ON vw_indicator_dashboard   TO powerbi_reader;
GRANT SELECT ON vw_beneficiaries_summary TO powerbi_reader;
```

| الدور | يرى | يُدخل | يعدّل | يحذف |
|---|---|---|---|---|
| مختص IM (أنا) | كل شيء | كل شيء | كل شيء | كل شيء |
| موظف ميداني | لا شيء | الحضور فقط | لا | لا |
| مشرف مركز | مركزه فقط | الحضور + التسجيل | لا | لا |
| مدير المشروع | التقارير فقط | لا | لا | لا |
| Power BI | Views فقط | لا | لا | لا |

---

## تكامل KoboToolbox

### آلية العمل

```
[موظف ميداني — هاتف]  →  [KoboToolbox Server]  →  [CSV Export / API]  →  [SQL Server]
```

### نموذج XLSForm للحضور اليومي

| type | name | label::Arabic | constraint |
|---|---|---|---|
| start | start | | |
| end | end | | |
| select_one centers | center_id | المركز التعليمي | |
| date | session_date | تاريخ الجلسة | . <= today() |
| begin_repeat | students | | |
| text | national_id | الرقم الوطني | regex(., '[0-9]{9}') |
| select_one attendance_status | status | حالة الحضور | |
| text | notes | ملاحظات | |
| end_repeat | | | |

### استيراد تلقائي إلى SQL Server

```sql
-- استيراد ملف CSV من KoboToolbox
BULK INSERT attendance_staging
FROM 'C:\kobo_exports\attendance_latest.csv'
WITH (
    FIELDTERMINATOR = ',',
    ROWTERMINATOR   = '\n',
    FIRSTROW        = 2,
    CODEPAGE        = '65001'
);

-- نقل البيانات المحققة للجدول الرئيسي
INSERT INTO attendance (enrollment_id, session_date, status, recorded_by)
SELECT
    e.enrollment_id,
    s.session_date,
    s.status,
    s.recorded_by
FROM attendance_staging s
JOIN enrollments e ON s.national_id_ref = e.beneficiary_id
WHERE s.status IN (N'حاضر', N'غائب', N'متأخر', N'معذور')
  AND s.session_date NOT IN (
      SELECT session_date FROM attendance
      WHERE enrollment_id = e.enrollment_id
  );
```

---

## لوحة Power BI

### مكونات اللوحة

**صفحة 1 — الملخص التنفيذي**
- إجمالي المستفيدين النشطين (بطاقة KPI)
- نسبة الحضور الإجمالية (مقياس دائري)
- توزيع المستفيدين بالجنس (مخطط دائري)
- مقارنة أداء المراكز (مخطط أعمدة)

**صفحة 2 — تقرير المانح**
- جدول مؤشرات الأداء مع ترميز لوني (محقق / قيد التحقق / متأخر)
- منحنى الحضور الشهري لكل مركز
- تصفية بالفترة الزمنية وبرنامج التمويل

**صفحة 3 — الإنذار المبكر**
- قائمة المستفيدين أقل من 70% حضور
- المراكز التي تراجع أداؤها عن الشهر السابق

### الاتصال بقاعدة البيانات

```
Power BI Desktop
  → Get Data
  → SQL Server
  → Server: [اسم السيرفر]
  → Database: nama_education_db
  → Import: vw_monthly_attendance, vw_indicator_dashboard, vw_beneficiaries_summary
```

---

## الاستعلامات الرئيسية

```sql
-- الإنذار المبكر: من حضوره أقل من 70%؟
SELECT
    b.full_name              AS الاسم,
    b.guardian_phone         AS هاتف_ولي_الأمر,
    lc.center_name           AS المركز,
    dbo.get_attendance_rate(e.enrollment_id) AS نسبة_الحضور
FROM enrollments e
JOIN beneficiaries    b  ON e.beneficiary_id = b.beneficiary_id
JOIN learning_centers lc ON e.center_id      = lc.center_id
WHERE dbo.get_attendance_rate(e.enrollment_id) < 70
  AND e.completion_status = N'جارٍ'
ORDER BY نسبة_الحضور ASC;

-- الملخص الربعي للمانح
SELECT
    COUNT(DISTINCT b.beneficiary_id) AS إجمالي_المستفيدين,
    COUNT(DISTINCT CASE WHEN b.gender = N'ذكر'  THEN b.beneficiary_id END) AS ذكور,
    COUNT(DISTINCT CASE WHEN b.gender = N'أنثى' THEN b.beneficiary_id END) AS إناث,
    COUNT(DISTINCT lc.center_id)     AS عدد_المراكز,
    ROUND(AVG(dbo.get_attendance_rate(e.enrollment_id)), 1) AS متوسط_الحضور
FROM enrollments e
JOIN beneficiaries    b  ON e.beneficiary_id = b.beneficiary_id
JOIN learning_centers lc ON e.center_id      = lc.center_id
WHERE e.completion_status = N'جارٍ';

-- مقارنة المراكز هذا الشهر
SELECT * FROM vw_monthly_attendance
WHERE الشهر = DATEADD(month, DATEDIFF(month,0,GETDATE()), 0)
ORDER BY نسبة_الحضور DESC;
```

---

## هيكل المستودع

```
nama-education-db/
│
├── 01_schema/
│   ├── 01_create_tables.sql
│   ├── 02_create_indexes.sql
│   └── 03_create_constraints.sql
│
├── 02_views/
│   ├── vw_monthly_attendance.sql
│   ├── vw_indicator_dashboard.sql
│   └── vw_beneficiaries_summary.sql
│
├── 03_functions/
│   └── get_attendance_rate.sql
│
├── 04_security/
│   └── users_and_permissions.sql
│
├── 05_kobo_integration/
│   ├── attendance_form.xls        ← نموذج KoboToolbox
│   └── import_kobo_data.sql
│
├── 06_sample_data/
│   └── seed_data.sql              ← بيانات تجريبية واقعية
│
└── README.md
```

---

## المهارات المُوضَّحة في هذا المشروع

| المهارة | التطبيق |
|---|---|
| SQL Server / T-SQL | تصميم الجداول، Views، Functions، Permissions |
| تصميم قواعد البيانات | نمذجة علائقية، مفاتيح أجنبية، قيود |
| KoboToolbox / XLSForms | تصميم نماذج الجمع الميداني، BULK INSERT |
| Power BI | ربط مباشر بـ SQL Server، Views جاهزة |
| إدارة الصلاحيات | GRANT / DENY / مستخدمون متدرجو الوصول |
| تنظيف البيانات | Staging tables، التحقق قبل الإدراج |
| تقارير المانح | KPIs، مؤشرات مع ترميز لوني، تصفية زمنية |

---

## التواصل

مُنفَّذ بواسطة: **[اسمك]**
التخصص: مختص إدارة معلومات
البريد: [بريدك]
LinkedIn: [رابطك]
