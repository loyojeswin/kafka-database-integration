-- Initialize User Database for CDC Processor
-- This script is executed when MySQL container starts

-- Create database if it doesn't exist
CREATE DATABASE IF NOT EXISTS userdb;

-- Use the userdb database
USE userdb;

-- Create users table for CDC processing
CREATE TABLE IF NOT EXISTS users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    version INT DEFAULT 1,
    INDEX idx_email (email),
    INDEX idx_created_at (created_at)
);

-- Create audit table to track changes
CREATE TABLE IF NOT EXISTS user_audit (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    operation VARCHAR(10) NOT NULL, -- INSERT, UPDATE, DELETE
    old_data JSON,
    new_data JSON,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    changed_by VARCHAR(255),
    INDEX idx_user_id (user_id),
    INDEX idx_changed_at (changed_at),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Insert sample data for testing
INSERT INTO users (name, email, phone, address) VALUES 
('John Doe', 'john.doe@example.com', '+1-555-0101', '123 Main St, New York, NY'),
('Jane Smith', 'jane.smith@example.com', '+1-555-0102', '456 Oak Ave, Los Angeles, CA'),
('Bob Johnson', 'bob.johnson@example.com', '+1-555-0103', '789 Pine Rd, Chicago, IL'),
('Alice Brown', 'alice.brown@example.com', '+1-555-0104', '321 Elm St, Houston, TX'),
('Charlie Wilson', 'charlie.wilson@example.com', '+1-555-0105', '654 Maple Dr, Phoenix, AZ');

-- Create trigger for audit logging
DELIMITER //

CREATE TRIGGER users_audit_insert
AFTER INSERT ON users
FOR EACH ROW
BEGIN
    INSERT INTO user_audit (user_id, operation, new_data, changed_by)
    VALUES (NEW.id, 'INSERT', JSON_OBJECT(
        'id', NEW.id,
        'name', NEW.name,
        'email', NEW.email,
        'phone', NEW.phone,
        'address', NEW.address,
        'created_at', NEW.created_at,
        'updated_at', NEW.updated_at,
        'version', NEW.version
    ), 'system');
END//

CREATE TRIGGER users_audit_update
AFTER UPDATE ON users
FOR EACH ROW
BEGIN
    INSERT INTO user_audit (user_id, operation, old_data, new_data, changed_by)
    VALUES (NEW.id, 'UPDATE', JSON_OBJECT(
        'id', OLD.id,
        'name', OLD.name,
        'email', OLD.email,
        'phone', OLD.phone,
        'address', OLD.address,
        'created_at', OLD.created_at,
        'updated_at', OLD.updated_at,
        'version', OLD.version
    ), JSON_OBJECT(
        'id', NEW.id,
        'name', NEW.name,
        'email', NEW.email,
        'phone', NEW.phone,
        'address', NEW.address,
        'created_at', NEW.created_at,
        'updated_at', NEW.updated_at,
        'version', NEW.version
    ), 'system');
END//

CREATE TRIGGER users_audit_delete
AFTER DELETE ON users
FOR EACH ROW
BEGIN
    INSERT INTO user_audit (user_id, operation, old_data, changed_by)
    VALUES (OLD.id, 'DELETE', JSON_OBJECT(
        'id', OLD.id,
        'name', OLD.name,
        'email', OLD.email,
        'phone', OLD.phone,
        'address', OLD.address,
        'created_at', OLD.created_at,
        'updated_at', OLD.updated_at,
        'version', OLD.version
    ), 'system');
END//

DELIMITER ;

-- Create user for CDC connector (if using Debezium)
CREATE USER IF NOT EXISTS 'cdc_user'@'%' IDENTIFIED BY 'cdc_pass';
GRANT SELECT, RELOAD, SHOW DATABASES, REPLICATION SLAVE, REPLICATION CLIENT ON *.* TO 'cdc_user'@'%';
FLUSH PRIVILEGES;

-- Show created tables
SHOW TABLES;
