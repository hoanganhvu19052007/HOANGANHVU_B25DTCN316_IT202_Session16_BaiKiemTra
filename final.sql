CREATE DATABASE  CarRentalManagement;

USE CarRentalManagement;
-- Tạo bảng dữ liệu 
CREATE TABLE Vehicles (
	vehicle_id VARCHAR(5) PRIMARY KEY,
    vehicle_name VARCHAR(100) NOT NULL,
    vehicle_type VARCHAR(50) NOT NULL,
    daily_rate DECIMAL(10,2) NOT NULL CHECK(daily_rate > 0),
    status VARCHAR(50) DEFAULT 'Available' CHECK (status IN ('Available', 'Rented', 'Maintenance'))
);

CREATE TABLE Clients (
	client_id VARCHAR(5) PRIMARY KEY, 
    full_name VARCHAR(50) NOT NULL,
    citizen_id VARCHAR(20) NOT NULL UNIQUE,
    phone_number VARCHAR(15) NOT NULL UNIQUE,
    register_date DATE DEFAULT (CURRENT_DATE)
);

CREATE TABLE Rentals (
	rental_id VARCHAR(5) PRIMARY KEY,
    client_id VARCHAR(5),
    vehicle_id VARCHAR(5), 
    start_date DATE NOT NULL,
    expected_return_date DATE NOT NULL,
    total_amount DECIMAL(10,2) CHECK (total_amount >= 0),
    status VARCHAR(50) DEFAULT 'Active'
    CHECK (status IN ('Active', 'Completed', 'Cancelled')),
    foreign key (client_id) references Clients(client_id),
	foreign key (vehicle_id) references Vehicles(vehicle_id)
);

CREATE TABLE Payments (
	payment_id VARCHAR(5) PRIMARY KEY,
    rental_id VARCHAR(5),
    payment_date DATE NOT NULL,
    amount DECIMAL(10,2) CHECK (amount > 0),
    method VARCHAR(20)
    CHECK (method IN ('Cash', 'Card', 'Transfer')),
    FOREIGN KEY (rental_id) REFERENCES Rentals(rental_id)
);

CREATE TABLE Maintenance_Logs (
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    vehicle_id VARCHAR(5),
    description VARCHAR(100) NOT NULL,
    maintenance_date DATE NOT NULL,
    cost DECIMAL(10,2) CHECK (cost >= 0)
);

-- Chèn dũ liệu 
-- bảng Vehicles
INSERT INTO Vehicles (vehicle_id, vehicle_name, vehicle_type, daily_rate, status) VALUES
	('V001', 'Toyota Vios', 'Sedan', 700000, 'Available'),
    ('V002', 'Hyundai Tucson', 'SUV', 1200000, 'Rented'),
    ('V003', 'Ford Transit', 'Van', 1800000, 'Available'),
    ('V004', 'Mazda CX5', 'SUV', 1300000, 'Maintenance'),
    ('V005', 'Kia Morning', 'Hatchback', 500000, 'Available');

-- bảng Clients
INSERT INTO Clients (client_id, full_name, citizen_id, phone_number, register_date) VALUES
	('C001', 'Nguyen Van An', '001199900001', '0901112223', '2024-01-15'),
    ('C002', 'Tran Thi Bich', '001199900002', '0988877766', '2024-06-20'),
    ('C003', 'Le Hoang Nam', '001199900003', '0903334445', '2025-03-10'),
    ('C004', 'Nguyen Minh Duc', '001199900004', '0355556667', '2023-12-05'),
    ('C005', 'Pham Thu Ha', '001199900005', '0779998881', '2026-01-01');

-- bảng Rentals
INSERT INTO Rentals (rental_id, client_id, vehicle_id, start_date, expected_return_date, total_amount, status) VALUES
    ('R001', 'C001', 'V002', '2025-01-10', '2025-01-15', 6000000,'Active'),
    ('R002', 'C002', 'V001', '2025-02-05', '2025-02-08', 2100000, 'Completed'),
    ('R003', 'C003', 'V003', '2025-03-12', '2025-03-15', 5400000, 'Completed'),
    ('R004', 'C004', 'V005', '2024-12-20', '2024-12-22', 1000000, 'Completed'),
    ('R005', 'C005', 'V004', '2026-01-05', '2026-01-10', 6500000, 'Cancelled');

-- bảng Payments
INSERT INTO Payments (payment_id, rental_id, payment_date, amount, method) VALUES
('P001', 'R002', '2025-02-08', 2100000, 'Cash'),
('P002', 'R003', '2025-03-15', 5400000, 'Transfer'),
('P003', 'R004', '2024-12-22', 1000000, 'Card'),
('P004', 'R001', '2025-01-10', 3000000, 'Transfer'),
('P005', 'R005', '2026-01-05', 2000000, 'Cash');

-- bảng Maintenance_Logs
INSERT INTO Maintenance_Logs (log_id, vehicle_id, description, maintenance_date, cost) VALUES
(1, 'V004', 'Bao duong dong co', '2025-12-01', 1500000),
(2, 'V001', 'Thay dau may', '2023-11-15', 300000),
(3, 'V003', 'Kiem tra phanh', '2024-05-20', 700000),
(4, 'V005', 'Ve sinh noi that', '2023-10-10', 200000),
(5, 'V002', 'Sua dieu hoa', '2025-01-05', 900000);

-- Viết câu lệnh tăng giá thuê theo ngày thêm 10% cho các xe thuộc loại 'SUV'.
UPDATE Vehicles
SET daily_rate = daily_rate * 1.1
WHERE vehicle_type = 'SUV';

-- Viết câu lệnh xóa các nhật ký bảo trì có chi phí dưới 500000 VNĐ và thực hiện trước ngày '2024-01-01'
DELETE FROM Maintenance_Logs
WHERE maintenance_date < '2024-01-01' AND cost < 500000;
-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN
-- Câu 1: Liệt kê danh sách các đơn thuê có ngày thuê trong quý 1 năm 2025.
-- Gợi ý: quý 1 năm 2025 tính từ '2025-01-01' đến '2025-03-31'.
SELECT * FROM Rentals
WHERE start_date > '2025-01-01' AND expected_return_date < '2025-03-31';

-- Câu 2:
SELECT full_name, phone_number FROM Clients
WHERE full_name LIKE 'Nguyen%' AND YEAR(register_date) < 2025;

-- Câu 3: Sắp xếp danh sách hóa đơn Payments theo số tiền giảm dần, bỏ qua 2 bản ghi đầu tiên và lấy 4 bản ghi tiếp theo.
SELECT * FROM Payments
ORDER BY amount DESC
LIMIT 4 OFFSET 2;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO
-- Câu 1 
SELECT v.vehicle_name, v.vehicle_type, v.daily_rate, r.total_amount FROM Vehicles v
LEFT JOIN Rentals r ON r.vehicle_id = v.vehicle_id;

-- Câu 2:
SELECT full_name, amount FROM Rentals r
JOIN Payments p ON p.rental_id = r.rental_id
JOIN Clients c ON c.client_id = r.client_id
WHERE amount > 20000000 ;

-- Câu 3: 
SELECT v.vehicle_type, COUNT(r.rental_id) AS total_rentals FROM Vehicles v
JOIN Rentals r ON v.vehicle_id = r.vehicle_id
GROUP BY v.vehicle_type
ORDER BY total_rentals DESC
LIMIT 1;

-- PHẦN 4: INDEX VÀ VIEW
-- Câu 1: 
CREATE INDEX idx_rental_dates ON Rentals (start_date, expected_return_date);
-- Câu 2:
CREATE VIEW vw_vehicle_status_summary AS
SELECT v.vehicle_name, v.vehicle_type, COUNT(r.rental_id) AS total_rentals, SUM(r.total_amount) AS total_revenue
FROM Vehicles v
LEFT JOIN Rentals r ON v.vehicle_id = r.vehicle_id
GROUP BY v.vehicle_id;

SELECT * FROM vw_vehicle_status_summary;

-- PHẦN 5: TRIGGER — 10 ĐIỂM
-- Câu 1:
DELIMITER // 
CREATE TRIGGER trg_after_payment_insert
AFTER INSERT ON Payments
FOR EACH ROW 
BEGIN 
	-- Cập nhật trạng thái đơn thuê tương ứng trong bảng Rentals thành 'Completed'
	UPDATE Rentals
    SET status = 'Completed'
    WHERE rental_id = NEW.rental_id;

    -- Cập nhật trạng thái xe tương ứng trong bảng Vehicles thành 'Available'.
    UPDATE Vehicles
    SET status = 'Available'
    WHERE vehicle_id = (
        SELECT vehicle_id FROM Rentals
        WHERE rental_id = NEW.rental_id
    );
END //
DELIMITER ;
