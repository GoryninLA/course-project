
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    brand VARCHAR(50) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock_quantity INT NOT NULL,
    description TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);


CREATE TABLE clients (
    client_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
	surname VARCHAR(50),
    email VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    address VARCHAR(255),
    registration_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('active','blocked') NOT NULL
);


CREATE TABLE employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
	surname VARCHAR(50),
    position VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone VARCHAR(15),
    hire_date DATE NOT NULL,
    status ENUM('active','fired','vacation') NOT NULL
);


CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    client_id INT NOT NULL,
    employee_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) NOT NULL,
    status ENUM('new', 'paid', 'shipped', 'canceled') NOT NULL,

    CONSTRAINT fk_orders_client
        FOREIGN KEY (client_id) REFERENCES clients(client_id),

    CONSTRAINT fk_orders_employee
        FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);


CREATE TABLE order_items (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_item_order
        FOREIGN KEY (order_id) REFERENCES orders(order_id),

    CONSTRAINT fk_item_product
        FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE audit_log (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(20) NOT NULL,
    record_id INT NOT NULL,
    operation_type ENUM('INSERT','UPDATE','DELETE') NOT NULL,
    user_id INT NOT NULL,
    old_value JSON NULL,
    new_value JSON NULL,
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_audit_user
        FOREIGN KEY (user_id) REFERENCES employees(employee_id)
);
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_products_brand ON products(brand);

CREATE INDEX idx_clients_email ON clients(email);
CREATE INDEX idx_clients_phone ON clients(phone);

CREATE INDEX idx_employees_email ON employees(email);
CREATE INDEX idx_employees_position ON employees(position);

CREATE INDEX idx_orders_client_id ON orders(client_id);
CREATE INDEX idx_orders_employee_id ON orders(employee_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_date ON orders(order_date);

CREATE INDEX idx_items_order_id ON order_items(order_id);
CREATE INDEX idx_items_product_id ON order_items(product_id);

CREATE INDEX idx_audit_table ON audit_log(table_name);
CREATE INDEX idx_audit_record ON audit_log(record_id);
CREATE INDEX idx_audit_user ON audit_log(user_id);
CREATE INDEX idx_audit_date ON audit_log(change_date);
CREATE INDEX idx_audit_operation ON audit_log(operation_type);


CREATE TRIGGER trg_products_insert
AFTER INSERT ON products
FOR EACH ROW
INSERT INTO audit_log(table_name, record_id, operation_type, user_id, new_value, change_date)
VALUES (
    'products',
    NEW.product_id,
    'INSERT',
    @current_user_id,
    JSON_OBJECT(
        'product_name', NEW.product_name,
        'category', NEW.category,
        'brand', NEW.brand,
        'price', NEW.price,
        'stock_quantity', NEW.stock_quantity,
        'description', NEW.description
    ),
    NOW()
);

CREATE TRIGGER trg_products_update
BEFORE UPDATE ON products
FOR EACH ROW
INSERT INTO audit_log(table_name, record_id, operation_type, user_id, old_value, new_value, change_date)
VALUES (
    'products',
    OLD.product_id,
    'UPDATE',
    @current_user_id,
    JSON_OBJECT(
        'product_name', OLD.product_name,
        'category', OLD.category,
        'brand', OLD.brand,
        'price', OLD.price,
        'stock_quantity', OLD.stock_quantity,
        'description', OLD.description
    ),
    JSON_OBJECT(
        'product_name', NEW.product_name,
        'category', NEW.category,
        'brand', NEW.brand,
        'price', NEW.price,
        'stock_quantity', NEW.stock_quantity,
        'description', NEW.description
    ),
    NOW()
);

CREATE TRIGGER trg_products_delete
BEFORE DELETE ON products
FOR EACH ROW
INSERT INTO audit_log(table_name, record_id, operation_type, user_id, old_value, change_date)
VALUES (
    'products',
    OLD.product_id,
    'DELETE',
    @current_user_id,
    JSON_OBJECT(
        'product_name', OLD.product_name,
        'category', OLD.category,
        'brand', OLD.brand,
        'price', OLD.price,
        'stock_quantity', OLD.stock_quantity,
        'description', OLD.description
    ),
    NOW()
);
CREATE TRIGGER trg_clients_insert
AFTER INSERT ON clients
FOR EACH ROW
INSERT INTO audit_log(table_name, record_id, operation_type, user_id, new_value, change_date)
VALUES (
    'clients',
    NEW.client_id,
    'INSERT',
    @current_user_id,
    JSON_OBJECT(
        'first_name', NEW.first_name,
        'last_name', NEW.last_name,
        'surname', NEW.surname,
        'email', NEW.email,
        'phone', NEW.phone,
        'adress', NEW.adress,
        'status', NEW.status
    ),
    NOW()
);
CREATE TRIGGER trg_clients_update
BEFORE UPDATE ON clients
FOR EACH ROW
INSERT INTO audit_log(table_name, record_id, operation_type, user_id, old_value, new_value, change_date)
VALUES (
    'clients',
    OLD.client_id,
    'UPDATE',
    @current_user_id,
    JSON_OBJECT(
        'first_name', OLD.first_name,
        'last_name', OLD.last_name,
        'surname', OLD.surname,
        'email', OLD.email,
        'phone', OLD.phone,
        'adress', OLD.adress,
        'status', OLD.status
    ),
    JSON_OBJECT(
        'first_name', NEW.first_name,
        'last_name', NEW.last_name,
        'surname', NEW.surname,
        'email', NEW.email,
        'phone', NEW.phone,
        'adress', NEW.adress,
        'status', NEW.status
    ),
    NOW()
);
CREATE TRIGGER trg_clients_delete
BEFORE DELETE ON clients
FOR EACH ROW
INSERT INTO audit_log(table_name, record_id, operation_type, user_id, old_value, change_date)
VALUES (
    'clients',
    OLD.client_id,
    'DELETE',
    @current_user_id,
    JSON_OBJECT(
        'first_name', OLD.first_name,
        'last_name', OLD.last_name,
        'surname', OLD.surname,
        'email', OLD.email,
        'phone', OLD.phone,
        'adress', OLD.adress,
        'status', OLD.status
    ),
    NOW()
);
CREATE TRIGGER trg_employees_insert
AFTER INSERT ON employees
FOR EACH ROW
INSERT INTO audit_log(table_name, record_id, operation_type, user_id, new_value, change_date)
VALUES (
    'employees',
    NEW.employee_id,
    'INSERT',
    @current_user_id,
    JSON_OBJECT(
        'first_name', NEW.first_name,
        'last_name', NEW.last_name,
        'surname', NEW.surname,
        'position', NEW.position,
        'email', NEW.email,
        'phone', NEW.phone,
        'status', NEW.status
    ),
    NOW()
);
CREATE TRIGGER trg_employees_update
BEFORE UPDATE ON employees
FOR EACH ROW
INSERT INTO audit_log(table_name, record_id, operation_type, user_id, old_value, new_value, change_date)
VALUES (
    'employees',
    OLD.employee_id,
    'UPDATE',
    @current_user_id,
    JSON_OBJECT(
        'first_name', OLD.first_name,
        'last_name', OLD.last_name,
        'surname', OLD.surname,
        'position', OLD.position,
        'email', OLD.email,
        'phone', OLD.phone,
        'status', OLD.status
    ),
    JSON_OBJECT(
        'first_name', NEW.first_name,
        'last_name', NEW.last_name,
        'surname', NEW.surname,
        'position', NEW.position,
        'email', NEW.email,
        'phone', NEW.phone,
        'status', NEW.status
    ),
    NOW()
);
CREATE TRIGGER trg_employees_delete
BEFORE DELETE ON employees
FOR EACH ROW
INSERT INTO audit_log(table_name, record_id, operation_type, user_id, old_value, change_date)
VALUES (
    'employees',
    OLD.employee_id,
    'DELETE',
    @current_user_id,
    JSON_OBJECT(
        'first_name', OLD.first_name,
        'last_name', OLD.last_name,
        'surname', OLD.surname,
        'position', OLD.position,
        'email', OLD.email,
        'phone', OLD.phone,
        'status', OLD.status
    ),
    NOW()
);
CREATE TRIGGER trg_orders_insert
AFTER INSERT ON orders
FOR EACH ROW
INSERT INTO audit_log(table_name, record_id, operation_type, user_id, new_value, change_date)
VALUES (
    'orders',
    NEW.order_id,
    'INSERT',
    @current_user_id,
    JSON_OBJECT(
        'client_id', NEW.client_id,
        'employee_id', NEW.employee_id,
        'order_date', NEW.order_date,
        'total_amount', NEW.total_amount,
        'status', NEW.status
    ),
    NOW()
);
CREATE TRIGGER trg_orders_update
BEFORE UPDATE ON orders
FOR EACH ROW
INSERT INTO audit_log(table_name, record_id, operation_type, user_id, old_value, new_value, change_date)
VALUES (
    'orders',
    OLD.order_id,
    'UPDATE',
    @current_user_id,
    JSON_OBJECT(
        'client_id', OLD.client_id,
        'employee_id', OLD.employee_id,
        'order_date', OLD.order_date,
        'total_amount', OLD.total_amount,
        'status', OLD.status
    ),
    JSON_OBJECT(
        'client_id', NEW.client_id,
        'employee_id', NEW.employee_id,
        'order_date', NEW.order_date,
        'total_amount', NEW.total_amount,
        'status', NEW.status
    ),
    NOW()
);
CREATE TRIGGER trg_orders_delete
BEFORE DELETE ON orders
FOR EACH ROW
INSERT INTO audit_log(table_name, record_id, operation_type, user_id, old_value, change_date)
VALUES (
    'orders',
    OLD.order_id,
    'DELETE',
    @current_user_id,
    JSON_OBJECT(
        'client_id', OLD.client_id,
        'employee_id', OLD.employee_id,
        'order_date', OLD.order_date,
        'total_amount', OLD.total_amount,
        'status', OLD.status
    ),
    NOW()
);
CREATE TRIGGER trg_order_items_insert
AFTER INSERT ON order_items
FOR EACH ROW
INSERT INTO audit_log(table_name, record_id, operation_type, user_id, new_value, change_date)
VALUES (
    'order_items',
    NEW.item_id,
    'INSERT',
    @current_user_id,
    JSON_OBJECT(
        'order_id', NEW.order_id,
        'product_id', NEW.product_id,
        'quantity', NEW.quantity,
        'price', NEW.price
    ),
    NOW()
);
CREATE TRIGGER trg_order_items_update
BEFORE UPDATE ON order_items
FOR EACH ROW
INSERT INTO audit_log(table_name, record_id, operation_type, user_id, old_value, new_value, change_date)
VALUES (
    'order_items',
    OLD.item_id,
    'UPDATE',
    @current_user_id,
    JSON_OBJECT(
        'order_id', OLD.order_id,
        'product_id', OLD.product_id,
        'quantity', OLD.quantity,
        'price', OLD.price
    ),
    JSON_OBJECT(
        'order_id', NEW.order_id,
        'product_id', NEW.product_id,
        'quantity', NEW.quantity,
        'price', NEW.price
    ),
    NOW()
);
CREATE TRIGGER trg_order_items_delete
BEFORE DELETE ON order_items
FOR EACH ROW
INSERT INTO audit_log(table_name, record_id, operation_type, user_id, old_value, change_date)
VALUES (
    'order_items',
    OLD.item_id,
    'DELETE',
    @current_user_id,
    JSON_OBJECT(
        'order_id', OLD.order_id,
        'product_id', OLD.product_id,
        'quantity', OLD.quantity,
        'price', OLD.price
    ),
    NOW()
);

SELECT *FROM employees
LIMIT 2000;


SELECT *
FROM audit_log
WHERE table_name = 'products'
  AND record_id = 10
ORDER BY change_date DESC;

SELECT *
FROM audit_log
WHERE user_id = 15
  AND change_date BETWEEN '2025-11-30' AND '2025-12-01'
ORDER BY change_date DESC;

CREATE VIEW vw_last_100_changes AS
SELECT *
FROM audit_log
ORDER BY change_date DESC
LIMIT 100;

SELECT * FROM vw_last_100_changes;

CREATE VIEW vw_user_activity AS
SELECT user_id, table_name, operation_type, change_date
FROM audit_log
ORDER BY change_date DESC;

SELECT * FROM vw_user_activity;

EXPLAIN FORMAT=TRADITIONAL SELECT *
FROM audit_log
WHERE table_name = 'products'
LIMIT 50;

SET @current_user_id = 3;
START TRANSACTION;

UPDATE products
SET price = 59990
WHERE product_id = 5;

UPDATE order_items
SET price = 59990
WHERE product_id = 5;

COMMIT;

INSERT INTO products (product_name, category, brand, price, stock_quantity)
SELECT 
    CONCAT('TestProduct_', n),
    'TestCat',
    'BrandX',
    FLOOR(RAND() * 10000),
    FLOOR(RAND() * 100)
FROM (
    SELECT @row := @row + 1 AS n 
    FROM information_schema.COLUMNS, (SELECT @row := 0) init 
    LIMIT 1000
) AS x;

SET @current_user_id = 3;
INSERT INTO products (product_name, category, brand, price, stock_quantity)
VALUES ('Test Trigger Insert', 'Dog', 'Apple', 12345, 10);
SET SQL_SAFE_UPDATES = 0;

SET @current_user_id = 3;
UPDATE products 
SET price = price + 1000
WHERE product_name = 'Test Trigger Insert';

DELETE FROM products
WHERE product_name = 'Test Trigger Insert';

DELETE FROM clients WHERE client_id = 1;

UPDATE orders SET employee_id = 99999 WHERE order_id = 1;


SET @current_user_id = 99999;

UPDATE products SET price = 11111 WHERE product_id = 5;

EXPLAIN FORMAT = TRADITIONAL
SELECT *
FROM audit_log
WHERE table_name = 'products'
ORDER BY change_date DESC
LIMIT 100;

SHOW INDEXES FROM audit_log;
SHOW COLUMNS FROM audit_log;
CREATE INDEX idx_audit_table_date
ON audit_log (table_name, change_date DESC);
EXPLAIN FORMAT = TRADITIONAL
SELECT *
FROM audit_log
WHERE table_name = 'order_items'
  AND operation_type = 'UPDATE'
  AND change_date > NOW() - INTERVAL 1 DAY;


ALTER TABLE employees ADD COLUMN is_active BOOLEAN DEFAULT TRUE;
UPDATE audit_log SET user_id = NULL WHERE user_id = 2;
UPDATE employees SET is_active = FALSE, status = 'fired' WHERE employee_id = 2;

SELECT *FROM employees
LIMIT 2000;
SELECT *FROM audit_log
LIMIT 2000;
DESCRIBE employees;
SELECT DISTINCT status FROM employees;
ALTER TABLE employees 
MODIFY COLUMN status ENUM('active', 'fired', 'vacation') NOT NULL DEFAULT 'active';
SELECT @current_user_id;
ALTER TABLE audit_log DROP INDEX idx_audit_table;
ALTER TABLE audit_log DROP INDEX idx_audit_record;
ALTER TABLE audit_log DROP INDEX idx_audit_user;
ALTER TABLE audit_log DROP INDEX idx_audit_date;
ALTER TABLE audit_log DROP INDEX idx_audit_operation;
ALTER TABLE audit_log DROP INDEX idx_audit_table_date;
EXPLAIN FORMAT = TRADITIONAL
SELECT *
FROM audit_log
WHERE table_name = 'products'
ORDER BY change_date DESC
LIMIT 100;
CREATE INDEX idx_audit_table ON audit_log(table_name);
CREATE INDEX idx_audit_record ON audit_log(record_id);
CREATE INDEX idx_audit_user ON audit_log(user_id);
CREATE INDEX idx_audit_date ON audit_log(change_date);
CREATE INDEX idx_audit_operation ON audit_log(operation_type);
CREATE INDEX idx_audit_table_date
ON audit_log (table_name, change_date);

