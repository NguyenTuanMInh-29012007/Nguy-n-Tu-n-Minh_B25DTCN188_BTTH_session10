use session10;

CREATE TABLE Patients(
	Patient_ID varchar(5) primary key,
    Full_Name varchar(100) not null,
    Admission_Time DATETIME default current_timestamp
);

CREATE TABLE Vitals_Logs (
	Log_ID int primary key auto_increment,
    Patient_ID varchar(5) ,
    foreign key(Patient_ID) references Patients(Patient_ID),
    Heart_Rate int CHECK(Heart_Rate > 0),
    Blood_Pressure varchar(20),
    Record_Time DATETIME default current_timestamp
);

-- Thao tác 2: Tối ưu hóa truy vấn :  theo từng bệnh nhân và theo thời gian gần nhất
CREATE INDEX idx_find ON Vitals_Logs(Patient_ID, Record_Time DESC);

-- Thao tác 3: Xây dựng Dashboard hiển thị 
CREATE VIEW ER_Dashboard_View AS (
	SELECT p.Full_Name, p.Admission_Time, IFNULL(CAST(v.Heart_Rate AS CHAR), 'Pending') AS Heart_Rate,
    IFNULL(v.Blood_Pressure, 'N/A') AS Blood_Pressure, v.Record_Time,
		CASE 
			WHEN v.Heart_Rate > 120 or v.Heart_Rate < 50 then 'CRITICAL'
            ELSE 'STABLE'
        END as Urgency_Level
    FROM Patients p
    LEFT JOIN Vitals_Logs v ON v.Patient_ID = p.Patient_ID
    WHERE v.Record_Time = (
		SELECT MAX(Record_Time)
        FROM Vitals_Logs
    ) OR v.Record_Time is null
);


-- Thao tác 4: kiểm tra tính bảo mật
INSERT INTO ER_Dashboard_View (Full_Name, Heart_Rate) 
VALUES ('Mr.Bean', 70);