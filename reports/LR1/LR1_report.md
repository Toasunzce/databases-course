## Лабораторная работа №1

### Тема проекта

Информационная система для автоматизации и учета работы автосервиса: прием заказов на ремонт автомобилей, каталог деталей и услуг, взаимодействие с клиентами и профили мастеров.

### Функциональные требования

**А. Согласно заданию, обязательные**
1. Авторищация, аутентификация пользователя;
2. Управление пользователями (CRUD);
3. Система ролей;
4. Журналирование действий пользователей. 

**Б. Дополнительные, предметная область**
1. Ведение профилей клиентов, их автомобилей и профилей мастеров;
2. Формирование заказов и их компонентов;
3. Каталог услуг, запчастей;
4. Учет запчастей и их поставщиков;
5. Формирование счетов и оплаты заказов.

---

Всего в схеме реализовано 14 сущностей, из которых 13 являются полноценными (т.к. `UserRoles` служит для связи таблиц `Users` и `Roles` не внося дополнительной информации).

| # | Сущность | Описание |
| --- | --- | --- |
| 1 | Users | Учетные записи пользователей |
| 2 | Roles | Роли, определяющие доступ пользователя |
| - | UserRoles | Связь таблиц Users-Roles |
| 3 | ActionLog | Логи действий пользователей |
| 4 | Clients | Профили клиентов |
| 5 | Vehicles | Профили автомобилей клиентов |
| 6 | Mechanics | Профили мастеров |
| 7 | Services | Каталог доступных услуг |
| 8 | Parts | Каталог деталей |
| 9 | Suppliers | Поставщики деталей |
| 10 | WorkOrders | Заказы |
| 11 | WorkOrderService | Услуги предоставляемые в заказе |
| 12 | WorkOrderParts | Запчасти используемые в заказе |
| 13 | Payment | Оплата по заказу |

---

### 1. Users
| Поле | Тип | Ограничения |
| --- | --- | --- |
| id | SERIAL | PK |
| email | VARCHAR(255) | UNIQUE, NOT NULL |
| password_hash | VARCHAR(255) | NOT NULL |
| full_name | VARCHAR(150) | NOT NULL |
| phone | VARCHAR(20) | UNIQUE |
| is_active | BOOLEAN | NOT NULL, DEFAULT TRUE |
| created_at | TIMESTAMP | NOT NULL, DEFAULT now() |
| last_login_at | TIMESTAMP | NULL |

>1:1 -> Clients / Mechanics
1:1 -> ActionLog
M:M -> Roles (UserRoles)


### 2. Roles
| Поле | Тип | Ограничения |
| --- | --- | --- |
| id | SERIAL | PK |
| name | VARCHAR(50) | UNIQUE, NOT NULL |
| description | TEXT | NULL |

>M:M -> Users (UserRoles)


### 3. UserRoles
| Поле | Тип | Ограничения |
| --- | --- | --- |
| user_id | INT | PK (составной), FK -> Users.id |
| role_id | INT | PK (составной), FK -> Roles.id |
| assigned_at | TIMESTAMP | NOT NULL, DEFAULT now() |

>M:1 -> Users
M:1 -> Roles


### 4. ActionLog
| Поле | Тип | Ограничения |
| --- | --- | --- |
| id | BIGSERIAL | PK |
| user_id | INT | FK -> Users.id, NOT NULL |
| action_type | VARCHAR(50) | NOT NULL (LOGIN, CREATE, UPDATE, DELETE…) |
| entity_name | VARCHAR(50) | NOT NULL |
| entity_id | INT | NULL |
| details | TEXT | NULL |
| ip_address | VARCHAR(45) | NULL |
| created_at | TIMESTAMP | NOT NULL, DEFAULT now() |

>M:1 -> Users


### 5. Clients
| Поле | Тип | Ограничения |
| --- | --- | --- |
| id | SERIAL | PK |
| user_id | INT | FK -> Users.id, UNIQUE, NOT NULL |
| address | VARCHAR(255) | NULL |
| discount_percent | DECIMAL(4,2) | DEFAULT 0 |
| registered_at | DATE | NOT NULL, DEFAULT current_date |

>1:1 Users
1:M -> Vehicles


### 6. Vehicles
| Поле | Тип | Ограничения |
| --- | --- | --- |
| id | SERIAL | PK |
| client_id | INT | FK -> Clients.id, NOT NULL |
| make | VARCHAR(50) | NOT NULL |
| model | VARCHAR(50) | NOT NULL |
| year | SMALLINT | NOT NULL, CHECK (year >= 1950) |
| vin | VARCHAR(17) | UNIQUE, NOT NULL |
| license_plate | VARCHAR(15) | UNIQUE, NOT NULL |
| mileage | INT | NOT NULL, DEFAULT 0 |

>M:1 -> Clients
1:M -> WorkOrders


### 7. Mechanics
| Поле | Тип | Ограничения |
| --- | --- | --- |
| id | SERIAL | PK |
| user_id | INT | FK -> Users.id, UNIQUE, NOT NULL |
| specialization | VARCHAR(100) | NULL |
| hire_date | DATE | NOT NULL |
| hourly_rate | DECIMAL(8,2) | NOT NULL |

>1:1 -> Users
1:M -> WorkOrders


### 8. Services
| Поле | Тип | Ограничения |
| --- | --- | --- |
| id | SERIAL | PK |
| name | VARCHAR(100) | NOT NULL |
| category | VARCHAR(50) | NULL |
| base_price | DECIMAL(10,2) | NOT NULL, CHECK (base_price >= 0) |
| standard_duration_minutes | INT | NOT NULL |
 
>M:M -> WorkOrders (WorkOrderService)


### 9. Parts
| Поле | Тип | Ограничения |
| --- | --- | --- |
| id | SERIAL | PK |
| supplier_id | INT | FK -> Suppliers.id, NOT NULL |
| name | VARCHAR(150) | NOT NULL |
| article_number | VARCHAR(50) | UNIQUE, NOT NULL |
| unit_price | DECIMAL(10,2) | NOT NULL |
| stock_quantity | INT | NOT NULL, DEFAULT 0, CHECK (stock_quantity >= 0) |

>M:1 -> Suppliers
M:M -> WorkOrders (WorkOrderParts)


### 10. Suppliers
| Поле | Тип | Ограничения |
| --- | --- | --- |
| id | SERIAL | PK |
| name | VARCHAR(150) | NOT NULL |
| contact_phone | VARCHAR(20) | NULL |
| contact_email | VARCHAR(255) | NULL |
| address | VARCHAR(255) | NULL |

>1:M -> Parts


### 11. WorkOrders
| Поле | Тип | Ограничения |
| --- | --- | --- |
| id | SERIAL | PK |
| vehicle_id | INT | FK -> Vehicles.id, NOT NULL |
| mechanic_id | INT | FK -> Mechanics.id, NOT NULL |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'open' (open/in_progress/done/cancelled) |
| opened_at | TIMESTAMP | NOT NULL, DEFAULT now() |
| closed_at | TIMESTAMP | NULL |
| total_cost | DECIMAL(10,2) | NULL |

>M:1 -> Vehicles
M:1 -> Mechanics
1:1 -> Payment
M:M -> Services (WorkOrderService)
M:M -> Parts (WorkOrderParts)


### 12. WorkOrderServices
| Поле | Тип | Ограничения |
| --- | --- | --- |
| id | SERIAL | PK |
| work_order_id | INT | FK -> WorkOrders.id, NOT NULL |
| service_id | INT | FK -> Services.id, NOT NULL |
| quantity | SMALLINT | NOT NULL, DEFAULT 1 |
| price_at_order | DECIMAL(10,2) | NOT NULL |

>M:1 -> WorkOrders
M:1 -> Services


### 13. WorkOrderParts
| Поле | Тип | Ограничения |
| --- | --- | --- |
| id | SERIAL | PK |
| work_order_id | INT | FK -> WorkOrders.id, NOT NULL |
| part_id | INT | FK -> Parts.id, NOT NULL |
| quantity | SMALLINT | NOT NULL, CHECK (quantity > 0) |
| price_at_order | DECIMAL(10,2) | NOT NULL |

>M:1 -> WorkOrders
M:1 -> Parts


### 14. Payment
| Поле | Тип | Ограничения |
| --- | --- | --- |
| id | SERIAL | PK |
| work_order_id | INT | FK -> WorkOrders.id, UNIQUE, NOT NULL |
| issued_at | TIMESTAMP | NOT NULL, DEFAULT now() |
| amount_due | DECIMAL(10,2) | NOT NULL |
| payment_status | VARCHAR(20) | NOT NULL, DEFAULT 'unpaid' (unpaid/paid/partial) |
| paid_at | TIMESTAMP | NULL |

>1:1 -> WorkOrders