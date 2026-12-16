CREATE TABLE IF NOT EXISTS customers (
    customers_id INT NOT NULL AUTO_INCREMENT,
    organisation_name VARCHAR(150),
    surname VARCHAR(45),
    name VARCHAR(45),
    patronymic VARCHAR(45),
    phone VARCHAR(20),
    email VARCHAR(100),
    address VARCHAR(255),

    PRIMARY KEY (customers_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS employees (
    employees_id INT NOT NULL AUTO_INCREMENT,
    surname VARCHAR(45),
    name VARCHAR(45),
    patronymic VARCHAR(45),
    position VARCHAR(100),
    phone VARCHAR(20),
    email VARCHAR(100),

    PRIMARY KEY (employees_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS suppliers (
    suppliers_id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(150),
    phone VARCHAR(20),
    address VARCHAR(255),
    email VARCHAR(100),

    PRIMARY KEY (suppliers_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS projects (
    projects_id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(150),
    address VARCHAR(255),
    start_date DATE,
    stop_date DATE,
    budget DECIMAL(12, 2),
    spent DECIMAL(12, 2),
    status VARCHAR(45),
    customers_id INT,

    PRIMARY KEY (projects_id),
    CONSTRAINT fk_projects_customers
        FOREIGN KEY (customers_id) REFERENCES customers (customers_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS contracts (
    contracts_id INT NOT NULL AUTO_INCREMENT,
    number VARCHAR(45),
    satart_date DATE,
    stop_date DATE,
    amount DECIMAL(12, 2),
    status VARCHAR(45),
    customers_id INT,
    projects_id INT,

    PRIMARY KEY (contracts_id),
    CONSTRAINT fk_contracts_customers
        FOREIGN KEY (customers_id) REFERENCES customers (customers_id),
    CONSTRAINT fk_contracts_projects
        FOREIGN KEY (projects_id) REFERENCES projects (projects_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS types (
    types_id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(150),
    base_prise DECIMAL(12, 2),
    description VARCHAR(255),
    contracts_id INT,

    PRIMARY KEY (types_id),
    CONSTRAINT fk_types_contracts
        FOREIGN KEY (contracts_id) REFERENCES contracts (contracts_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS materials (
    materials_id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(150),
    unit VARCHAR(30),
    quantiti_in_stock DECIMAL(12, 2),
    unit_price DECIMAL(12, 2),
    suppliers_id INT,
    projects_id INT,

    PRIMARY KEY (materials_id),
    CONSTRAINT fk_materials_suppliers
        FOREIGN KEY (suppliers_id) REFERENCES suppliers (suppliers_id),
    CONSTRAINT fk_materials_projects
        FOREIGN KEY (projects_id) REFERENCES projects (projects_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS equipment (
    equipment_id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(150),
    number VARCHAR(45),
    type VARCHAR(100),
    `condition` VARCHAR(100),
    status VARCHAR(45),
    projects_id INT,

    PRIMARY KEY (equipment_id),
    CONSTRAINT fk_equipment_projects
        FOREIGN KEY (projects_id) REFERENCES projects (projects_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS work (
    work_id INT NOT NULL AUTO_INCREMENT,
    start_date DATE,
    stop_date DATE,
    hours DECIMAL(6, 2),
    cost DECIMAL(12, 2),
    projects_id INT,
    employees_id INT,

    PRIMARY KEY (work_id),
    CONSTRAINT fk_work_projects
        FOREIGN KEY (projects_id) REFERENCES projects (projects_id),
    CONSTRAINT fk_work_employees
        FOREIGN KEY (employees_id) REFERENCES employees (employees_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;
