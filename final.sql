
CREATE DATABASE IF NOT EXISTS CarRentalManagement;
USE CarRentalManagement;


-- Bảng 1: Vehicles
CREATE TABLE Vehicles (
    vehicle_id VARCHAR(10) PRIMARY KEY,
    vehicle_name VARCHAR(100) NOT NULL,
    vehicle_type VARCHAR(20) CHECK (vehicle_type IN ('Sedan', 'SUV', 'Van', 'Hatchback')),
    daily_rate DECIMAL(15, 2) CHECK (daily_rate > 0),
    status VARCHAR(20) DEFAULT 'Available' CHECK (status IN ('Available', 'Rented', 'Maintenance'))
);

-- Bảng 2: Clients
CREATE TABLE Clients (
    client_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    citizen_id VARCHAR(20) UNIQUE NOT NULL,
    phone_number VARCHAR(15),
    register_date DATE DEFAULT (CURRENT_DATE)
);

-- Bảng 3: Rentals
CREATE TABLE Rentals (
    rental_id VARCHAR(10) PRIMARY KEY,
    client_id VARCHAR(10),
    vehicle_id VARCHAR(10),
    start_date DATE,
    expected_return_date DATE,
    total_amount DECIMAL(15, 2) CHECK (total_amount >= 0),
    status VARCHAR(20) DEFAULT 'Active' CHECK (status IN ('Active', 'Completed', 'Cancelled')),
    FOREIGN KEY (client_id) REFERENCES Clients(client_id),
    FOREIGN KEY (vehicle_id) REFERENCES Vehicles(vehicle_id)
);

-- Bảng 4: Payments
CREATE TABLE Payments (
    payment_id VARCHAR(10) PRIMARY KEY,
    rental_id VARCHAR(10),
    payment_date DATE,
    amount DECIMAL(15, 2) CHECK (amount > 0),
    method VARCHAR(20) CHECK (method IN ('Cash', 'Card', 'Transfer')),
    FOREIGN KEY (rental_id) REFERENCES Rentals(rental_id)
);

-- Bảng 5: Maintenance_Logs
CREATE TABLE Maintenance_Logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    vehicle_id VARCHAR(10),
    description TEXT,
    maintenance_date DATE,
    cost DECIMAL(15, 2) DEFAULT 0 CHECK (cost >= 0),
    FOREIGN KEY (vehicle_id) REFERENCES Vehicles(vehicle_id)
);

INSERT INTO Vehicles VALUES 
('V001', 'Toyota Vios', 'Sedan', 700000, 'Available'),
('V002', 'Hyundai Tucson', 'SUV', 1200000, 'Rented'),
('V003', 'Ford Transit', 'Van', 1800000, 'Available'),
('V004', 'Mazda CX5', 'SUV', 1300000, 'Maintenance'),
('V005', 'Kia Morning', 'Hatchback', 500000, 'Available');

INSERT INTO Clients VALUES 
('C001', 'Nguyen Van An', '001199900001', '0901112223', '2024-01-15'),
('C002', 'Tran Thi Bich', '001198800002', '0988877766', '2024-06-20'),
('C003', 'Le Hoang Nam', '001200000003', '0903334445', '2025-03-10'),
('C004', 'Nguyen Minh Duc', '001199500004', '0355556667', '2023-12-05'),
('C005', 'Pham Thu Ha', '001200100005', '0779998881', '2026-01-01');

INSERT INTO Rentals VALUES 
('R001', 'C001', 'V002', '2025-01-10', '2025-01-15', 6000000, 'Active'),
('R002', 'C002', 'V001', '2025-02-05', '2025-02-08', 2100000, 'Completed'),
('R003', 'C003', 'V003', '2025-03-12', '2025-03-15', 5400000, 'Completed'),
('R004', 'C004', 'V005', '2024-12-20', '2024-12-22', 1000000, 'Completed'),
('R005', 'C005', 'V004', '2026-01-05', '2026-01-10', 6500000, 'Cancelled');

INSERT INTO Payments VALUES 
('P001', 'R002', '2025-02-08', 2100000, 'Cash'),
('P002', 'R003', '2025-03-15', 5400000, 'Transfer'),
('P003', 'R004', '2024-12-22', 1000000, 'Card'),
('P004', 'R001', '2025-01-10', 3000000, 'Transfer'),
('P005', 'R005', '2026-01-05', 2000000, 'Cash');

INSERT INTO Maintenance_Logs (vehicle_id, description, maintenance_date, cost) VALUES 
('V004', 'Bao duong dong co', '2025-12-01', 1500000),
('V001', 'Thay dau may', '2023-11-15', 300000),
('V003', 'Kiem tra phanh', '2024-05-20', 700000),
('V005', 'Ve sinh noi that', '2023-10-10', 200000),
('V002', 'Sua dieu hoa', '2025-01-05', 900000);[


-- Các câu truy vấn cơ bản
SELECT * FROM Rentals WHERE start_date BETWEEN '2025-01-01' AND '2025-03-31';
SELECT full_name, phone_number FROM Clients WHERE full_name LIKE 'Nguyen%' AND register_date < '2025-01-01';
SELECT * FROM Payments ORDER BY amount DESC LIMIT 4 OFFSET 2;

-- Truy vấn nâng cao
SELECT v.vehicle_name, v.vehicle_type, r.start_date, r.total_amount
FROM Vehicles v LEFT JOIN Rentals r ON v.vehicle_id = r.vehicle_id;

SELECT vehicle_type, COUNT(*) AS SoLuotThue 
FROM Vehicles v JOIN Rentals r ON v.vehicle_id = r.vehicle_id
GROUP BY vehicle_type ORDER BY SoLuotThue DESC LIMIT 1;

CREATE INDEX idx_rental_dates ON Rentals(start_date, expected_return_date);

CREATE VIEW vw_vehicle_status_summary AS
SELECT v.vehicle_name, v.vehicle_type, COUNT(r.rental_id) AS TotalRentals, IFNULL(SUM(r.total_amount), 0) AS TotalRevenue
FROM Vehicles v LEFT JOIN Rentals r ON v.vehicle_id = r.vehicle_id
GROUP BY v.vehicle_id;

DELIMITER //

-- Trigger: Tự động đổi trạng thái xe/đơn khi thanh toán
CREATE TRIGGER trg_after_payment_insert AFTER INSERT ON Payments FOR EACH ROW
BEGIN
    UPDATE Rentals SET status = 'Completed' WHERE rental_id = NEW.rental_id;
    UPDATE Vehicles SET status = 'Available' WHERE vehicle_id = (SELECT vehicle_id FROM Rentals WHERE rental_id = NEW.rental_id);
END //
DELIMITER ;
