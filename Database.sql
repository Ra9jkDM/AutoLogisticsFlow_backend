CREATE DATABASE autologisticsflow;

CREATE TABLE role (
        id SMALLSERIAL NOT NULL PRIMARY KEY, 
        name VARCHAR(40) UNIQUE NOT NULL
);

CREATE TABLE branch_office (
        id SMALLSERIAL NOT NULL PRIMARY KEY, 
        name VARCHAR(100) NOT NULL UNIQUE, 
        legal_name VARCHAR(500) NOT NULL UNIQUE,
        address VARCHAR(500) NOT NULL UNIQUE
);

CREATE TABLE "user" (
        id SMALLSERIAL NOT NULL PRIMARY KEY , 
        username VARCHAR(255) UNIQUE NOT NULL, 
        password VARCHAR(100) NOT NULL, 
        salt VARCHAR(30) NOT NULL, 
        firstname VARCHAR(100) NOT NULL, 
        lastname VARCHAR(100), 
        surname VARCHAR(100), 
        is_active BOOLEAN NOT NULL, 
        role SMALLINT NOT NULL,  
        office SMALLSERIAL NOT NULL,
        FOREIGN KEY(role) REFERENCES role (id) ON DELETE cascade,
        FOREIGN KEY(office) REFERENCES branch_office (id) ON DELETE CASCADE
);

CREATE TABLE kmu (
        id SMALLSERIAL NOT NULL PRIMARY KEY,
        name VARCHAR NOT NULL UNIQUE
);

CREATE TABLE car (
        id SMALLSERIAL NOT NULL PRIMARY KEY,    
        office SMALLINT NOT NULL, 
        name VARCHAR(100) NOT NULL, 
        number VARCHAR(10) NOT NULL UNIQUE, 
        length FLOAT NOT NULL CHECK (length >= 0), 
        width FLOAT NOT NULL CHECK (width >= 0), 
        kmu SMALLINT, 
        FOREIGN KEY(office) REFERENCES branch_office (id),  
        FOREIGN KEY(kmu) REFERENCES kmu (id)
);

CREATE TABLE car_log (
        date DATE NOT NULL, 
        car SMALLINT NOT NULL, 
        employee SMALLINT NOT NULL, 
        mileage INTEGER NOT NULL, 
        fuel SMALLINT NOT NULL CHECK (fuel >= 0), 
        status VARCHAR(20) NOT NULL CHECK (status IN ('ok', 'requires_maintenance', 'under_renovation', 'emergency', 'broken')),    
        notes VARCHAR(500), 
        PRIMARY KEY (date, car), 
        FOREIGN KEY(car) REFERENCES car (id), 
        FOREIGN KEY(employee) REFERENCES "user" (id)
);

CREATE TABLE request_history (
        id SERIAL NOT NULL PRIMARY KEY,
        employee SMALLINT NOT NULL, 
        type_ VARCHAR(6) NOT NULL CHECK (type_ IN ('work', 'moving')), 
        status VARCHAR(9) NOT NULL CHECK (status IN ('waiting', 'confirmed', 'rejected')), 
        note VARCHAR(250) NOT NULL, 
        date DATE NOT NULL, 
        FOREIGN KEY(employee) REFERENCES "user" (id)
);

CREATE TABLE event (
        id SMALLSERIAL NOT NULL,
        name VARCHAR(100) NOT NULL UNIQUE,
        between_time_interval INTERVAL NOT NULL, 
        early_warning_time INTERVAL NOT NULL, 
        PRIMARY KEY (id)
);

CREATE TABLE event_history (
        id SERIAL NOT NULL PRIMARY KEY, 
        car SMALLINT NOT NULL, 
        event SMALLINT NOT NULL, 
        date DATE NOT NULL, 
        status VARCHAR(10) NOT NULL CHECK (status IN ('waiting', 'in_process', 'passed')), 
        FOREIGN KEY(car) REFERENCES car (id), 
        FOREIGN KEY(event) REFERENCES event (id)
);

CREATE TABLE warehouse (
        id SMALLSERIAL NOT NULL PRIMARY KEY,
        office SMALLINT NOT NULL, 
        type_ VARCHAR(4) NOT NULL CHECK (type_ IN ('cold', 'warm')),
        name VARCHAR(100) NOT NULL UNIQUE,
        address VARCHAR(500) NOT NULL UNIQUE,
        FOREIGN KEY(office) REFERENCES branch_office (id)
);

CREATE TABLE unit_of_measurement (
        id SMALLSERIAL NOT NULL PRIMARY KEY, 
        name VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE nomenclature (
        id SMALLSERIAL NOT NULL PRIMARY KEY,
        name VARCHAR(100) NOT NULL UNIQUE,
        unit_of_measurement SMALLINT NOT NULL, 
        price NUMERIC(10, 2) NOT NULL, 
        FOREIGN KEY(unit_of_measurement) REFERENCES unit_of_measurement (id)
);

CREATE TABLE warehouse_item (
        warehouse SMALLINT NOT NULL, 
        item SMALLINT NOT NULL, 
        amount FLOAT NOT NULL CHECK (amount >= 0), 
        PRIMARY KEY (warehouse, item), 
        FOREIGN KEY(warehouse) REFERENCES warehouse (id), 
        FOREIGN KEY(item) REFERENCES nomenclature (id)
);


CREATE TABLE tn (
    id SERIAL NOT NULL PRIMARY KEY,
    whom SMALLINT NOT NULL,
    from_ SMALLINT NOT NULL,
    passed SMALLINT NOT NULL,
    accepted SMALLINT NOT NULL,
    FOREIGN KEY(whom) REFERENCES "user" (id),
    FOREIGN KEY(from_) REFERENCES "user" (id),
    FOREIGN KEY(passed) REFERENCES "user" (id),
    FOREIGN KEY(accepted) REFERENCES "user" (id)
);

CREATE TABLE tn_item (
    tn INTEGER NOT NULL,
    nomenclature SMALLINT NOT NULL,
    quantity NUMERIC(7, 3) NOT NULL CHECK (quantity >= 0),
    price NUMERIC(10, 2) NOT NULL,
    PRIMARY KEY(tn, nomenclature),
    FOREIGN KEY(tn) REFERENCES tn(id),
    FOREIGN KEY(nomenclature) REFERENCES nomenclature(id)
);


CREATE TABLE organization(
	id SERIAL PRIMARY KEY,
	name VARCHAR(100) NOT NULL UNIQUE,
    address VARCHAR(500) NOT NULL UNIQUE,
    inn VARCHAR(12) NOT NULL UNIQUE,
    kpp VARCHAR(9)
);

CREATE TABLE ttn (
    id SERIAL NOT NULL PRIMARY KEY,
    organization INTEGER NOT NULL,
    sender VARCHAR(255) NOT NULL,
    recipient SMALLINT NOT NULL,
    FOREIGN KEY(recipient) REFERENCES "user" (id),
    FOREIGN KEY(organization) REFERENCES organization(id)
);

CREATE TABLE ttn_item(
	ttn INTEGER NOT NULL,
	code VARCHAR(100) NOT NULL,
	name VARCHAR(100) NOT NULL,
	quantity NUMERIC(7, 3) NOT NULL CHECK (quantity >= 0),
    price NUMERIC(10, 2) NOT NULL,
    PRIMARY KEY(ttn, code),
	FOREIGN KEY(ttn) REFERENCES ttn(id)
);


CREATE TABLE invoice (
    id SERIAL NOT NULL PRIMARY KEY,
    tn INTEGER,
    ttn INTEGER,
    FOREIGN KEY(tn) REFERENCES tn(id),
    FOREIGN KEY(ttn) REFERENCES ttn(id)
);



CREATE TABLE task (
        id SERIAL NOT NULL PRIMARY KEY,
		date DATE NOT NULL, 
        employee SMALLINT NOT NULL, 
        car SMALLINT NOT NULL, 
        note VARCHAR(500) NOT NULL, 
        status VARCHAR(11) NOT NULL CHECK (status IN ('new', 'in_progress', 'completed')), 
        FOREIGN KEY(employee) REFERENCES "user" (id), 
        FOREIGN KEY(car) REFERENCES car (id)     
);

CREATE TABLE task_invoice(
	task INTEGER NOT NULL,
	invoice  INTEGER NOT NULL,
	PRIMARY KEY(task, invoice),
	FOREIGN KEY(invoice) REFERENCES invoice(id),
	FOREIGN KEY(task) REFERENCES task(id)
);


INSERT INTO role VALUES (1, 'admin'), (2, 'logist'), (3, 'driver'), (4, 'mechanic'), (5, 'warehouse_manager'), (6, 'object_manager');
INSERT INTO branch_office VALUES (1, 'БЦ "Око"', 'ООО "Менеджмент Сити"', '123112, г. Москва, 1-й Красногвардейский пр-д, д. 21, стр. 2'),
	(2, 'Коворкинг "Атмосфера"', 'ИП Иванов Алексей Игоревич', '105064, г. Москва, ул. Нижний Сусальный пер., д. 5, стр. 4');
	
INSERT INTO "user" VALUES (1, 'logist@mail.ru', 'logist123', '_', 'Максим', 'Гаврилов', 'Гордеевич', true, 2, 1),
	(2, 'driver1@mail.ru', 'driver123', '_', 'Сергей', 'Федотов', 'Артёмович', true, 3, 1), 
	(3, 'driver2@mail.ru', 'driver123', '_', 'Марк', 'Сидоров', 'Олегович', true, 3, 1),
	(4, 'object1@list.ru', 'object123', '_', 'Марк', 'Сидоров', 'Олегович', true, 6, 1);
	
INSERT INTO kmu VALUES (1, 'Kanglim KS1256G-II'), (2, ' Unic URV-344'), (3, ' Unic URV-375');
INSERT INTO car VALUES (1, 1, 'КАМАЗ 65117', 'А123ВС777', 10.3, 2.55, 1), (2, 1, 'ISUZU Forward', 'М001ОО77', 9.8, 2.5, 2), (3, 1, 'Hino 500', 'Е444ТМ77', 9.2, 2.5, 3);

INSERT INTO car_log values ('2026-01-15', 1, 1, 4204, 54, 'ok', ''), ('2026-01-16', 1, 1, 4496, 34, 'ok', ''), ('2026-01-17', 1, 2, 4630, 40, 'ok', '');      
INSERT INTO request_history VALUES (1, 4, 'work', 'confirmed', '_', '2026-01-15'), (2, 4, 'moving', 'waiting', '_', '2026-01-16');

INSERT INTO event VALUES (1, 'Техническое обслуживание', INTERVAL '2 years', INTERVAL '2 weeks'), (2, 'Техническое обслуживание КМУ', INTERVAL '1 years', INTERVAL '2 weeks');
INSERT INTO event_history VALUES (1, 1, 1, '2026-01-14', 'passed'), (2, 1, 2, '2026-01-30', 'waiting'), (3, 1, 1, '2026-02-24', 'waiting'), (4, 1, 2, '2026-07-29', 'waiting');

INSERT INTO warehouse VALUES (1, 1, 'warm', 'Центральный теплый склад', 'ул. Солнечная, д. 42'),
	(2, 1, 'cold', 'Филиал Север', 'проезд Промышленный, д. 5'),
	(3, 2, 'warm', 'Ангар №15', 'шоссе Энтузиастов, д. 100');
	
INSERT INTO unit_of_measurement VALUES (1, 'kilogram'), (2, 'liters'), (3, 'pallet'), (4, 'piece');
INSERT INTO nomenclature VALUES (1, 'Строительный профиль', 4, 1250.5), (2, 'Уплотнитель резиновый', 4, 85), (3, 'Пена монтажная', 4, 640), (4, 'Гайка М12 шестигранная', 1, 450), 
	(5, 'Масло моторное 10W-40', 2, 580), (6, 'Антифриз G12+', 2, 320);

INSERT INTO warehouse_item VALUES (1, 2, 10), (2, 1, 5), (1, 3, 24), (1, 5, 10), (1, 6, 7);

INSERT INTO organization VALUES (1, 'ООО Окна-Пром', 'г. Москва, ул. Заводская, 1', '7701234567', '770101001'),
	(2, 'ИП Стекольников', 'г. Химки, ул. Ленина, 10', '504712345678', NULL);


INSERT INTO tn VALUES (1, 1, 2, 3, 4), (2, 2, 1, 4, 3);


INSERT INTO tn_item (tn, nomenclature, quantity, price) VALUES (1, 1, 10.500, 1250.00), (1, 2, 5.000, 640.00), (2, 3, 100.000, 5.50);

INSERT INTO ttn VALUES (1, 1, 'Склад №1', 1), (2, 2, 'Склад Север', 2);
	
INSERT INTO ttn_item (ttn, code, name, quantity, price) VALUES (1, 'WIN-001', 'Окно ПВХ Стандарт', 2.000, 15000.00),
	(2, 'OIL-5W30', 'Масло моторное', 4.000, 850.00);

INSERT INTO task (date, employee, car, note, status) VALUES	('2023-10-25', 1, 1, 'Доставка на объект Северный', 'new'),
	('2023-10-26', 2, 2, 'Забор комплектующих', 'in_progress');
	
INSERT INTO invoice (tn, ttn) VALUES (1, NULL), (2, NULL), (NULL, 2);


-- Индексы 
CREATE INDEX idx_user_username ON "user"(username);
CREATE INDEX idx_car_office ON car(office);
CREATE INDEX idx_car_log_date_car ON car_log(date DESC, car);
CREATE INDEX idx_event_history_date_status ON event_history(date, status) WHERE status = 'waiting';
CREATE INDEX idx_event_history_car_date ON event_history(car, date DESC);
CREATE INDEX idx_warehouse_item_warehouse ON warehouse_item(warehouse, item);
CREATE INDEX idx_nomenclature_name_pattern ON nomenclature(name varchar_pattern_ops);
CREATE INDEX idx_task_employee_status ON task(employee, status) WHERE status IN ('new', 'in_progress');
CREATE INDEX idx_tn_item_tn ON tn_item(tn);
CREATE INDEX idx_tn_item_nomenclature ON tn_item(nomenclature);
CREATE INDEX idx_ttn_item_ttn ON ttn_item(ttn);
CREATE INDEX idx_task_invoice_task ON task_invoice(task);
CREATE INDEX idx_task_invoice_invoice ON task_invoice(invoice);
CREATE INDEX idx_request_history_status ON request_history(status, date DESC);
CREATE INDEX idx_warehouse_office ON warehouse(office);


--- Выборки
SELECT u.*, r.name as role_name, bo.name as office_name FROM "user" u
JOIN role as r ON u.role = r.id
JOIN branch_office as bo ON u.office = bo.id
WHERE u.is_active = true;


SELECT c.*, bo.name as office_name, k.name as kmu_name FROM car as c
JOIN branch_office as bo ON c.office = bo.id
LEFT JOIN kmu as k ON c.kmu = k.id
WHERE c.office = 1 ORDER BY c.name;

SELECT cl.*, u.firstname, u.lastname, c.name as car_name, c.number FROM car_log as cl
JOIN car as c ON cl.car = c.id
JOIN "user" as u ON cl.employee = u.id
WHERE cl.date >= CURRENT_DATE - INTERVAL '90 days' ORDER BY cl.date DESC, cl.car;


SELECT eh.*, e.name as event_name FROM event_history as eh
JOIN event as e ON eh.event = e.id
WHERE eh.car = 1 ORDER BY eh.date DESC;

SELECT wi.*, n.name as item_name, uom.name as unit, 
       w.name as warehouse_name, w.type_ as warehouse_type FROM warehouse_item as wi
JOIN nomenclature n ON wi.item = n.id
JOIN unit_of_measurement as uom ON n.unit_of_measurement = uom.id
JOIN warehouse as w ON wi.warehouse = w.id
WHERE w.office = 1 ORDER BY w.name, n.name;

SELECT t.*, c.name as car_name, c.number FROM task as t
JOIN car as c ON t.car = c.id
WHERE t.employee = 1 AND t.status IN ('new', 'in_progress') ORDER BY t.date;


SELECT ttn.*, o.name as organization_name, o.inn, 
       u.username as recipient_user FROM ttn
JOIN organization as o ON ttn.organization = o.id
JOIN "user" as u ON ttn.recipient = u.id
WHERE ttn.id = 1;

