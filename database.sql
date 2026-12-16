SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS kasskad CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE kasskad;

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

START TRANSACTION;

INSERT INTO customers
    (customers_id, organisation_name, surname, name, patronymic, phone, email, address)
VALUES
    (1, 'ГКУ «Главтатдортранс»', 'Данилов', 'Эдуард', 'Юрьевич', '+7 843 221-84-00', 'GTDT@tatar.ru', 'г.Казань, ул. Достоевского 18/75'),
    (2, 'АО "Татавтодор"', 'Шаймиев', 'Айрат', 'Минтимирович', '+7 843 221-71-61', 'info@tatavtodor.ru', 'Казань, ул. Достоевского, 18/75'),
    (3, 'ООО "Волга-Автодор"', 'Нигматуллин', 'Ратмир', 'Анварович', '+7 845 783-21-06', 'volga-avtodor@mail.ru', 'г. Казань, ул. Сибирский Тракт, д.34В, корп.2, помещ.373'),
    (4, '"Комитет внешнего благоустройства Исполнительного комитета г.Казани"', 'Шайнуров', 'Альберт', 'Маганавиевич', '+7 843 223-19-29', 'kvd.rzn@tatr.ru', 'г.Казань, ул. Театральная, д.13'),
    (5, 'ООО "Татнефтедор"', 'Гарифуллин', 'Рустем', 'Габдулбариевич', '+7 8553 31-20-10', 'tatneftedor@tagras.ru', 'г. Альметьевск, ул. Полевая, д.1А');

INSERT INTO employees
    (employees_id, surname, name, patronymic, position, phone, email)
VALUES
    (1, 'Кузнецова', 'Елена', 'Павловна', 'Начальник отдела снабжения', '+7 917 334-88-21', 'e.kuznetsova@kaskad-fake.ru'),
    (2, 'Хабибуллин', 'Марат', 'Ильдарович', 'Прораб (дорожные работы)', '+7 903 157-44-76', 'm.khabibullin@kaskad-fake.ru'),
    (3, 'Петров', 'Игорь', 'Анатольевич', 'Водитель-экспедитор (самосвал)', '+7 917 502-33-18', 'i.petrov@kaskad-fake.ru'),
    (4, 'Абдуллин', 'Ринат', 'Маратович', 'Водитель катка / спецтехники', '+7 903 671-29-44', 'r.abdullin@kaskad-fake.ru'),
    (5, 'Соколова', 'Наталья', 'Викторовна', 'Диспетчер', '+7 987 234-15-70', 'n.sokolova@kaskad-fake.ru');

INSERT INTO suppliers
    (suppliers_id, name, phone, address, email)
VALUES
    (1, 'ООО «Асфальт-Трейд»', '+7 843 512-34-67', 'г. Казань, ул. Техническая, 18', 'info@asphalt-trade.ru'),
    (2, 'ООО «Щебень Поволжья»', '+7 843 278-91-05', 'г. Казань, ул. Глазовская, 7', 'zakaz@scheben-povolzhya.ru'),
    (3, 'ИП Газизов Р.М.', '+7 917 255-44-12', 'г. Казань, ул. Декабристов, 89', 'gazizov.rm@mail.ru'),
    (4, 'ООО «Дорожные Материалы»', '+7 843 567-23-89', 'г. Набережные Челны, пр. Мира, 45', 'sales@dor-materialy.ru'),
    (5, 'ООО «Битум-Сервис»', '+7 843 491-78-30', 'г. Казань, ул. Восстания, 102', 'office@bitum-service.ru');

INSERT INTO projects
    (projects_id, name, address, start_date, stop_date, budget, spent, status, customers_id)
VALUES
    (1, 'Ремонт ул. Журналистов', 'г. Казань, ул. Журналистов', '2025-04-15', '2025-08-30', 18500000, 12450000, 'в работе', 1),
    (2, 'Капитальный ремонт дороги в пос. Осиново', 'Зеленодольский район, пос. Осиново', '2025-05-10', '2025-09-20', 27400000, 19870000, 'в работе', 2),
    (3, 'Строительство подъездной дороги к складу', 'г. Казань, ул. Техническая, 45', '2025-03-01', '2025-06-15', 9800000, 9800000, 'завершён', 3),
    (4, 'Ремонт покрытия по ул. Сибирский тракт', 'г. Казань, ул. Сибирский тракт (участок 2,3 км)', '2025-06-01', '2025-10-31', 41200000, 15600000, 'в работе', 1),
    (5, 'Устройство тротуаров и освещения', 'г. Казань, ул. Аделя Кутуя', '2025-07-20', '2025-11-15', 15300000, 4200000, 'в работе', 4);

INSERT INTO contracts
    (contracts_id, number, satart_date, stop_date, amount, status, customers_id, projects_id)
VALUES
    (1, 'Д-2025/014', '2025-04-10', '2025-08-30', 18500000, 'действующий', 1, 1),
    (2, 'Д-2025/021', '2025-05-05', '2025-09-20', 27400000, 'действующий', 2, 2),
    (3, 'Д-2025/008', '2025-02-25', '2025-06-15', 9800000, 'исполнен', 3, 3),
    (4, 'Д-2025/033', '2025-05-28', '2025-10-31', 41200000, 'действующий', 1, 4),
    (5, 'Д-2025/041', '2025-07-15', '2025-11-15', 15300000, 'действующий', 4, 5);

INSERT INTO types
    (types_id, name, base_prise, description, contracts_id)
VALUES
    (1, 'Асфальтирование', 1850, 'Укладка асфальтобетонного покрытия толщиной 5 см', 1),
    (2, 'Фрезерование покрытия', 420, 'Фрезерование старого асфальта на глубину до 5 см', 2),
    (3, 'Устройство щебёночного основания', 980, 'Устройство основания из щебня фракции 20-40 мм', 3),
    (4, 'Укладка бордюрного камня', 1250, 'Установка бортового камня БР 100.30.15', 4),
    (5, 'Ямочный ремонт', 3100, 'Ямочный ремонт покрытия горячим асфальтобетоном', 5);

INSERT INTO materials
    (materials_id, name, unit, quantiti_in_stock, unit_price, suppliers_id, projects_id)
VALUES
    (1, 'Асфальтобетон мелкозернистый', 'тонна', 185, 4850, 1, 1),
    (2, 'Щебень фракции 20-40', 'м³', 320, 1650, 2, 2),
    (3, 'Бордюрный камень БР 100.30.15', 'шт', 450, 890, 3, 4),
    (4, 'Битум дорожный БНД 60/90', 'тонна', 42, 31200, 5, 1),
    (5, 'Песок строительный', 'м³', 280, 980, 2, 3);

INSERT INTO equipment
    (equipment_id, name, number, type, `condition`, status, projects_id)
VALUES
    (1, 'Асфальтоукладчик Vogele Super 1800', 'АУ-07', 'Асфальтоукладчик', 'хорошее', 'в работе', 1),
    (2, 'Каток дорожный BOMAG BW 213', 'КД-12', 'Каток', 'отличное', 'в работе', 2),
    (3, 'Самосвал КамАЗ-65115', 'СМ-23', 'Самосвал', 'удовлетворительное', 'в работе', 1),
    (4, 'Фреза дорожная Wirtgen W 100', 'ФР-04', 'Фреза', 'хорошее', 'свободная', 4),
    (5, 'Погрузчик фронтальный XCMG LW300', 'ПФ-09', 'Погрузчик', 'хорошее', 'в работе', 3);

INSERT INTO work
    (work_id, start_date, stop_date, hours, cost, projects_id, employees_id)
VALUES
    (1, '2025-04-16', '2025-04-20', 40, 96000, 1, 3),
    (2, '2025-05-12', '2025-05-18', 56, 134400, 2, 5),
    (3, '2025-03-05', '2025-03-12', 48, 115200, 3, 3),
    (4, '2025-06-03', '2025-06-10', 64, 153600, 4, 5),
    (5, '2025-07-22', '2025-07-28', 40, 88000, 5, 4);

COMMIT;
