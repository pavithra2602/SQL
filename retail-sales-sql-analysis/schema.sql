-- Schema (SQLite syntax; works with minor changes in MySQL / PostgreSQL / SQL Server)
CREATE TABLE customers (
    customer_id  INTEGER PRIMARY KEY,
    name         TEXT NOT NULL,
    age          INTEGER,
    gender       TEXT,
    city         TEXT,
    signup_date  DATE
);

CREATE TABLE orders (
    order_id      INTEGER PRIMARY KEY,
    order_date    DATE NOT NULL,
    customer_id   INTEGER REFERENCES customers(customer_id),
    region        TEXT,
    city          TEXT,
    category      TEXT,
    unit_price    REAL,
    quantity      INTEGER,
    discount      REAL,
    revenue       REAL,
    cost          REAL,
    profit        REAL,
    payment_mode  TEXT
);

CREATE INDEX idx_orders_date     ON orders(order_date);
CREATE INDEX idx_orders_customer ON orders(customer_id);
