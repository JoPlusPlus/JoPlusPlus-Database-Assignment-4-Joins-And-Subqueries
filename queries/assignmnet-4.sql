USE LmsTrainingLab2;
GO

-- TASK 1
SELECT TOP(6)
	C.Code [Course Code],
	C.Title [Course],
	CM.Title [Moudle Name],
	C.CreditHours,
	C.Price

FROM academic.Courses C
INNER JOIN content.CourseModules CM
	ON C.Id = CM.CourseId
WHERE IsActive = 1
ORDER BY Price DESC, Code ASC
GO

-- TASK 2
SELECT
	D.Code AS 'Dept Code',
	D.Name 'Department',
	C.Code 'Course Code',
	ISNULL(C.Title,'No Courses Available') AS 'Course'
FROM academic.Departments D
LEFT JOIN academic.Courses C
	ON C.DepartmentId = D.Id AND C.IsActive = 1
ORDER BY D.Name, C.Title
GO

-- TASK 3
SELECT
	SP.StudentNumber 'Student No',
	CONCAT(U.FirstName, ' ', U.LastName) 'Full Name',
	U.Email,
	ISNULL(U.PhoneNumber,'Not Provided') 'Phone',
	SP.AdmissionDate 'Admitted',
	DATEDIFF(DAY,SP.AdmissionDate,SYSDATETIME()) 'Days Since Admission',
	SP.CurrentGpa 'GPA'
FROM [identity].Users U
INNER JOIN [identity].StudentProfiles SP
	ON SP.UserId = U.Id
WHERE U.IsDeleted = 0
ORDER BY SP.AdmissionDate DESC, SP.StudentNumber ASC
GO

-- TASK 4
SELECT
	C.Code,
	C.Title 'Course',
	C.CreditHours 'Credit Hours',
	C.Price
FROM academic.Courses C
LEFT JOIN content.CourseModules CM
	ON CM.CourseId = C.Id
WHERE CM.CourseId IS NULL
ORDER BY C.CreditHours DESC, C.Title ASC
GO

-- TASK 5
SELECT
	SP.StudentNumber 'Student No',
	I.InvoiceNumber 'Invoice',
	I.TotalAmount 'Total',
	I.PaidAmount 'Paid',
	I.TotalAmount - I.PaidAmount 'Remaining',
	I.DueAtUtc 'Due(UTC)',
	DATEDIFF(DAY, I.DueAtUtc,SYSUTCDATETIME()) 'Days Until Due'
FROM finance.Invoices I
INNER JOIN [identity].StudentProfiles SP
	ON I.StudentId = SP.UserId
ORDER BY (I.TotalAmount - I.PaidAmount) DESC, I.InvoiceNumber ASC
GO

-- TASK 6
SELECT
	I.InvoiceNumber 'Invoice',
	I.TotalAmount 'Invoice Total',
	CASE
		WHEN P.Amount < 500 THEN 0.00
		ELSE P.Amount
	END AS 'Payment',

	CASE
		WHEN P.Amount < 500 THEN NULL
		ELSE P.CreatedAtUtc
	END AS 'Paid At (UTC)',

	CASE
		WHEN P.Amount < 500 THEN 'No Qualifying Payment'
		ELSE 'Payment Recorded'
	END AS 'Status'
FROM finance.Invoices I
INNER JOIN finance.Payments P
	ON P.InvoiceId = I.Id

ORDER BY I.InvoiceNumber, P.CreatedAtUtc DESC
GO

-- TASK 7
SELECT
	C.Title 'Course',
	CONCAT(C.Code,'-',S.SectionCode) 'Section',
	T.Name 'Term',
	S.Capacity 'Seats',
	DATEDIFF(DAY,T.StartDate,T.EndDate) 'Term Length (days)'

FROM academic.Courses C
INNER JOIN delivery.Sections S
	ON S.CourseId = C.Id
INNER JOIN delivery.AcademicTerms T
	ON S.TermId = T.Id
ORDER BY T.StartDate DESC, S.SectionCode ASC
GO

-- TASK 8
SELECT
	SP.StudentNumber 'Student No',
	CONCAT(U.FirstName, ' ', U.LastName) 'Full Name',
	S.SectionCode 'Section',
	E.EnrolledAtUtc 'Enrolled At (UTC)',
	E.FinalScore 'Final Score',
	ISNULL(
		CAST(E.FinalGrade AS VARCHAR(7)),
		'Pending'
		) AS 'Grade'
FROM delivery.Enrollments E
INNER JOIN delivery.Sections S
	ON S.Id = E.SectionId
INNER JOIN [identity].StudentProfiles SP
	ON SP.UserId = E.StudentId
INNER JOIN [identity].Users U
	ON SP.UserId = U.Id
ORDER BY E.FinalScore DESC, SP.StudentNumber ASC
GO

-- TASK 9
SELECT
	C.Title 'Course',
	CM.Title 'Module',
	L.Title 'Lesson',
	ISNULL(L.EstimatedMinutes,0) 'Minutes',
	CASE
		WHEN CM.Id IS NULL THEN 'Module Missing'
		WHEN L.Id IS NULL THEN 'Lesson Missing'
		WHEN L.IsPublished = 0 THEN 'Draft'
		ELSE 'Ready'
	END AS Status
FROM academic.Courses C
LEFT JOIN content.CourseModules CM
	ON CM.CourseId = C.Id
LEFT JOIN content.Lessons L
	ON L.ModuleId = CM.Id
ORDER BY C.Title, CM.SortOrder, L.SortOrder
GO

-- TASK 10
SELECT 
	IP.EmployeeNumber 'Employee No',
	CONCAT(U.FirstName, ' ', U.LastName) 'Instructor',
	IP.AcademicTitle 'Title',
	C.Title 'Course',
	S.SectionCode 'Section',
	DATEDIFF(MONTH,IP.HireDate, SYSDATETIME()) 'Months of Service',
	CASE
		WHEN SI.IsPrimary = 1 THEN 'Lead Instructor'
		ELSE 'Supporting Instructor'
	END AS Responsibility
FROM delivery.SectionInstructors SI
INNER JOIN [identity].Users U
	ON SI.InstructorId = U.Id
INNER JOIN delivery.Sections S
	ON SI.SectionId = S.Id
INNER JOIN academic.Courses C
	ON S.CourseId = C.Id
INNER JOIN [identity].InstructorProfiles IP
	ON SI.InstructorId = IP.UserId

ORDER BY IP.HireDate, CONCAT(U.FirstName, ' ', U.LastName) ASC
GO

-- TASK 11
/*
	1. ENROLLMENT
	2. COURSE
	3. SECTION
	4. STUDENTPROFILE
	5. USER
*/
SELECT
	SP.StudentNumber 'Student No',
	CONCAT(U.FirstName, ' ', U.LastName) 'Name',
	C.Code,
	C.Title 'Course',
	S.SectionCode 'Section',
	C.PassingScore 'Pass Mark',
	E.FinalScore 'Score',
	e.FinalScore - c.PassingScore 'Difference',
	CASE
		WHEN E.FinalScore IS NULL THEN 'Pending'
		WHEN (e.FinalScore - c.PassingScore) > 0 THEN 'Passed'
		ELSE 'Failed'
	END AS Result
FROM delivery.Enrollments E
INNER JOIN delivery.Sections S
	ON E.SectionId = S.Id
INNER JOIN academic.Courses C
	ON S.CourseId = C.Id
INNER JOIN [identity].StudentProfiles SP
	ON E.StudentId = SP.Id
INNER JOIN [identity].Users U
	ON E.StudentId = U.UserId
ORDER BY C.Title , E.FinalScore DESC
GO

-- TASK 12
-- DB DON'T HAVE CHECK CONDITION ON CAPACITY
SELECT
	C.Title 'Course',
	S.SectionCode 'Section',
	S.Capacity,
	COUNT(*) AS [Seats Taken],
	S.Capacity - COUNT(*) AS 'Seats Left',
	CASE
		WHEN S.Capacity = 0 THEN NULL
		ELSE CAST((1.0*COUNT(*) / S.Capacity)*100 AS DECIMAL(6,1)) 
	END AS [Occupancy %]

FROM delivery.Enrollments E
JOIN delivery.Sections S
	ON E.SectionId = S.Id
JOIN academic.Courses C
	ON S.CourseId = C.Id
JOIN delivery.AcademicTerms T
	ON S.TermId = T.Id

WHERE E.EnrollmentStatusId = 2
GROUP BY S.SectionCode, C.Title, S.Capacity
HAVING COUNT(*) >= 20
ORDER BY [Occupancy %] DESC, S.SectionCode ASC

/*
-- Here this section has 135 active students (on new LMS DB2)
SELECT * FROM delivery.Enrollments
WHERE SectionId = 9950 AND EnrollmentStatusId = 2  

-- while it's capacity = 40
SELECT * FROM delivery.Sections
WHERE ID = 9950
*/
GO

-- TASK 13
SELECT
	C.Code,
	C.Title 'Course',
	COUNT(*) AS 'Graded',
	MAX(E.FinalScore) 'Highest',
	MIN(E.FinalScore) 'Lowest',
	AVG(E.FinalScore) [Average],
	SUM(CASE WHEN E.FinalScore >= C.PassingScore THEN 1 ELSE 0 END) 'Passed',
	SUM(CASE WHEN E.FinalScore < C.PassingScore THEN 1 ELSE 0 END) 'Failed'
FROM delivery.Enrollments E
JOIN delivery.Sections S
	ON E.SectionId = S.Id
JOIN academic.Courses C
	ON S.CourseId = C.Id

WHERE E.FinalScore IS NOT NULL 
GROUP BY C.Code, C.Title
HAVING COUNT(*) >= 10 AND AVG(E.FinalScore) >= 70 -- AVG = 85 HAS NO DATA
ORDER BY [Average] DESC, C.Code ASC
GO

-- TASK 14
SELECT
	YEAR(E.EnrolledAtUtc) AS [Year],
	MONTH(E.EnrolledAtUtc) AS [Month#],
	DATENAME(MONTH,E.EnrolledAtUtc) [Month],
	COUNT(*) AS [Enrollments],
	COUNT(DISTINCT E.StudentId) AS [Students],
	COUNT(DISTINCT C.Id) AS [Courses]

FROM delivery.Enrollments E
JOIN delivery.Sections S
	ON E.SectionId = S.Id
JOIN academic.Courses C
	ON S.CourseId = C.Id

WHERE E.EnrolledAtUtc >= DATETIMEFROMPARTS(YEAR(SYSUTCDATETIME()),1,1,0,0,0,0)
	AND E.EnrolledAtUtc < DATETIMEFROMPARTS(YEAR(SYSUTCDATETIME())+1,1,1,0,0,0,0)

GROUP BY YEAR(E.EnrolledAtUtc), MONTH(E.EnrolledAtUtc), DATENAME(MONTH,E.EnrolledAtUtc)
HAVING COUNT(*) >= 20
ORDER BY [Year], [Month#]
GO

-- TASK 15
WITH AvgCoursePrice AS
(
	SELECT AVG(C.Price) [AvgPrice]
	FROM academic.Courses C 
	WHERE C.IsActive = 1
)
SELECT
	C.Code,
	C.Title,
	C.Price
FROM academic.Courses C
WHERE C.IsActive = 1 AND C.Price > (SELECT AvgPrice FROM AvgCoursePrice)
ORDER BY C.Price DESC, C.Code ASC
GO

-- TASK 16
WITH Top2Levels AS
(
	SELECT DISTINCT TOP(2) 
		CreditHours
	FROM academic.Courses
	WHERE IsActive = 1
	ORDER BY CreditHours DESC
)
SELECT
	C.Code,
	C.Title [Course],
	C.CreditHours [Credit Hours],
	C.Price
FROM academic.Courses C
WHERE C.IsActive = 1 AND C.CreditHours IN (SELECT * FROM Top2Levels)
ORDER BY C.CreditHours DESC, C.Price DESC, C.Code
GO

-- TASK 17
WITH Top2Prices AS
(
	SELECT DISTINCT TOP(2)
		C.Price [Price]
	FROM academic.Courses C
	WHERE C.IsActive = 1
	ORDER BY C.Price DESC
),
SecondHighestPrice AS
(
	SELECT TOP(1)
		*
	FROM Top2Prices 
	ORDER BY Price ASC
)
SELECT
	C.Code,
	C.Title 'Course',
	C.CreditHours 'Credit Hours ',
	C.Price
FROM academic.Courses C
WHERE C.IsActive = 1 AND C.Price = (SELECT * FROM SecondHighestPrice)
ORDER BY C.CreditHours DESC, C.Title, C.Code
GO

-- TASK 18
SELECT
	D.Name 'Dep Name',
	C.Code 'Course Code',
	C.Title 'Course',
	C.Price
FROM academic.Departments D
INNER JOIN academic.Courses C
	ON C.DepartmentId = D.Id
WHERE C.Price = (SELECT
					MAX(C.Price)
						FROM academic.Courses C
						INNER JOIN academic.Departments
							ON C.DepartmentId = D.Id
						WHERE C.IsActive = 1
				)
ORDER BY D.Name, C.Title, C.Code
GO

-- TASK 19
SELECT
    D.Name AS [Department],
    COUNT(DISTINCT C.Id) AS [Graded Courses],
    (
        SELECT AVG(CourseAverages.CourseAVG)
        FROM
        (
            SELECT
                C2.Id AS CourseId,
                AVG(E2.FinalScore) AS CourseAVG
            FROM delivery.Enrollments E2
            INNER JOIN delivery.Sections S2
                ON E2.SectionId = S2.Id
            INNER JOIN academic.Courses C2
                ON S2.CourseId = C2.Id
            WHERE E2.FinalScore IS NOT NULL
                AND C2.DepartmentId = D.Id
            GROUP BY C2.Id
        ) AS CourseAverages
    ) AS [Department Average]
FROM delivery.Enrollments E
INNER JOIN delivery.Sections S
    ON E.SectionId = S.Id
INNER JOIN academic.Courses C
    ON S.CourseId = C.Id
INNER JOIN academic.Departments D
    ON C.DepartmentId = D.Id
WHERE E.FinalScore IS NOT NULL
GROUP BY D.Id, D.Name;
GO

-- TASK 20
SET STATISTICS IO, TIME ON
-- DEV A
SELECT DISTINCT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e
ON e.StudentId = s.Id
ORDER BY s.StudentNumber, s.Id;
SET STATISTICS IO, TIME OFF
GO

----------------------------------------------------------------

SET STATISTICS IO, TIME ON
-- DEV B
SELECT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS
(
SELECT 1
FROM delivery.Enrollments AS e
WHERE e.StudentId = s.Id
)
ORDER BY s.StudentNumber, s.Id;
SET STATISTICS IO, TIME OFF
GO