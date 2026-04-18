CREATE DATABASE IF NOT EXISTS db_spk_supplier;
USE db_spk_supplier;

-- Table for Suppliers
CREATE TABLE IF NOT EXISTS suppliers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    code VARCHAR(50) UNIQUE,
    address TEXT,
    phone VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table for Criteria (Fixed for this app but stored for logic)
CREATE TABLE IF NOT EXISTS criteria (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    code VARCHAR(10) UNIQUE,
    description TEXT,
    weight DECIMAL(10, 5) DEFAULT 0
);

-- Insert Initial Criteria
INSERT INTO criteria (name, code, description) VALUES 
('Harga', 'C1', 'Harga produk atau layanan yang ditawarkan'),
('Kualitas', 'C2', 'Kualitas produk atau layanan'),
('Ketepatan Pengiriman', 'C3', 'Ketepatan waktu dalam pengiriman barang'),
('Pelayanan', 'C4', 'Kualitas pelayanan dan respon supplier')
ON DUPLICATE KEY UPDATE name=name;

-- Table for Evaluation Sessions
CREATE TABLE IF NOT EXISTS evaluation_sessions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table for final rankings in a session
CREATE TABLE IF NOT EXISTS evaluation_results (
    id INT AUTO_INCREMENT PRIMARY KEY,
    session_id INT,
    supplier_id INT,
    score DECIMAL(10, 5),
    ranking INT,
    FOREIGN KEY (session_id) REFERENCES evaluation_sessions(id) ON DELETE CASCADE,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE CASCADE
);

-- Sample Data for Suppliers
INSERT INTO suppliers (name, code, address, phone) VALUES 
('Supplier Global Tech', 'S001', 'Jakarta Timur', '08123456789'),
('Indo Logistik Pratama', 'S002', 'Surabaya', '08198765432'),
('Sinar Makmur Mandiri', 'S003', 'Bandung', '08111223344');
