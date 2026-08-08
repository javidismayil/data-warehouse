-- ============================================================
-- 1. DIMENSION TABLES
-- ============================================================

INSERT INTO dim_customer_type (customer_type_name) VALUES 
('Individual'), ('VIP'), ('SME')
ON CONFLICT DO NOTHING;

INSERT INTO dim_account_type (account_type_name) VALUES 
('Checking Account'), ('Savings Account'), ('Payroll Account'), ('Card Account')
ON CONFLICT DO NOTHING;

INSERT INTO dim_loan_type (loan_type_name) VALUES 
('Consumer Loan'), ('Mortgage Loan'), ('Auto Loan'), ('Business Loan')
ON CONFLICT DO NOTHING;

INSERT INTO dim_deposit_type (deposit_type_name) VALUES 
('Term Deposit'), ('Demand Deposit'), ('Savings Deposit'), ('Premium Deposit')
ON CONFLICT DO NOTHING;


-- ============================================================
-- 2. CUSTOMERS (20 Customers)
-- ============================================================

INSERT INTO dim_customer (customer_type_id, first_name, last_name, birth_date, gender, city, registration_date) VALUES
(1, 'John', 'Smith', '1988-04-12', 'M', 'Baku', CURRENT_DATE - INTERVAL '2 years'),
(2, 'Emma', 'Johnson', '1993-09-21', 'F', 'Baku', CURRENT_DATE - INTERVAL '18 months'),
(1, 'Michael', 'Williams', '1979-11-05', 'M', 'Ganja', CURRENT_DATE - INTERVAL '2 years'),
(3, 'Olivia', 'Brown', '1985-02-28', 'F', 'Sumqayit', CURRENT_DATE - INTERVAL '3 years'),
(1, 'James', 'Jones', '1997-07-14', 'M', 'Baku', CURRENT_DATE - INTERVAL '1 year'),
(2, 'Sophia', 'Garcia', '1990-12-03', 'F', 'Baku', CURRENT_DATE - INTERVAL '2 years'),
(1, 'David', 'Miller', '1982-08-19', 'M', 'Mingachevir', CURRENT_DATE - INTERVAL '15 months'),
(3, 'Isabella', 'Davis', '1975-05-30', 'F', 'Nakhchivan', CURRENT_DATE - INTERVAL '3 years'),
(1, 'Daniel', 'Rodriguez', '1995-01-25', 'M', 'Baku', CURRENT_DATE - INTERVAL '1 year'),
(2, 'Emily', 'Martinez', '1989-10-08', 'F', 'Ganja', CURRENT_DATE - INTERVAL '2 years'),
(1, 'Alexander', 'Hernandez', '1991-03-15', 'M', 'Baku', CURRENT_DATE - INTERVAL '1 year'),
(1, 'Mia', 'Lopez', '1996-06-22', 'F', 'Sumqayit', CURRENT_DATE - INTERVAL '8 months'),
(2, 'Ethan', 'Gonzalez', '1984-11-30', 'M', 'Baku', CURRENT_DATE - INTERVAL '2 years'),
(3, 'Charlotte', 'Wilson', '1978-07-19', 'F', 'Baku', CURRENT_DATE - INTERVAL '3 years'),
(1, 'Benjamin', 'Anderson', '1992-09-11', 'M', 'Ganja', CURRENT_DATE - INTERVAL '1 year'),
(1, 'Amelia', 'Thomas', '1998-02-04', 'F', 'Baku', CURRENT_DATE - INTERVAL '6 months'),
(2, 'Lucas', 'Taylor', '1987-12-14', 'M', 'Mingachevir', CURRENT_DATE - INTERVAL '2 years'),
(1, 'Harper', 'Moore', '1994-05-25', 'F', 'Baku', CURRENT_DATE - INTERVAL '1 year'),
(3, 'Henry', 'Jackson', '1981-08-08', 'M', 'Nakhchivan', CURRENT_DATE - INTERVAL '3 years'),
(1, 'Evelyn', 'Martin', '1999-10-17', 'F', 'Sumqayit', CURRENT_DATE - INTERVAL '5 months');


-- ============================================================
-- 3. ACCOUNTS (30 Accounts)
-- ============================================================

INSERT INTO fact_account (customer_id, account_type_id, opened_date, status)
SELECT 
    c.customer_id,
    FLOOR(random() * 4 + 1)::bigint,
    CURRENT_DATE - (random() * 365 + 180)::integer,
    'ACTIVE'
FROM dim_customer c
CROSS JOIN generate_series(1, 2); -- 20 customers * 2 = 40 accounts


-- ============================================================
-- 4. TRANSACTIONS (Son 1 yılda ~300+ rastgele işlem)
-- ============================================================

INSERT INTO fact_transaction (account_id, transaction_date, transaction_type, amount, merchant_category)
SELECT 
    a.account_id,
    NOW() - (random() * 365 || ' days')::interval - (random() * 24 || ' hours')::interval,
    CASE WHEN random() > 0.35 THEN 'DEBIT' ELSE 'CREDIT' END,
    ROUND((random() * 850 + 10)::numeric, 2),
    (ARRAY['Supermarket', 'Restaurant', 'Electronics', 'Utility Bill', 'Salary Transfer', 'ATM Withdrawal', 'Online Shopping'])[FLOOR(random() * 7 + 1)]
FROM fact_account a
CROSS JOIN generate_series(1, 10); -- 40 accounts * 10 = 400 transactions


-- ============================================================
-- 5. LOANS & DEPOSITS (Son 1 yılda rastgele tarihlerde açılan)
-- ============================================================

-- Krediler (Son 365 günde rastgele başlangıç tarihi)
INSERT INTO fact_loan (customer_id, loan_type_id, loan_amount, interest_rate, loan_duration, start_date, end_date, loan_status)
SELECT 
    c.customer_id,
    FLOOR(random() * 4 + 1)::bigint,
    ROUND((random() * 45000 + 5000)::numeric, 2),
    ROUND((random() * 10 + 10)::numeric, 2),
    (ARRAY[12, 24, 36, 48, 60])[FLOOR(random() * 5 + 1)],
    CURRENT_DATE - (random() * 365)::integer,
    CURRENT_DATE + (random() * 365 + 365)::integer,
    CASE WHEN random() > 0.2 THEN 'ACTIVE' ELSE 'OVERDUE' END
FROM dim_customer c
WHERE random() > 0.3; -- Müşterilerin %70'ine kredi tanımlar

-- Mevduatlar (Son 365 günde rastgele başlangıç tarihi)
INSERT INTO fact_deposit (customer_id, deposit_type_id, deposit_amount, interest_rate, start_date, end_date, deposit_status)
SELECT 
    c.customer_id,
    FLOOR(random() * 4 + 1)::bigint,
    ROUND((random() * 90000 + 10000)::numeric, 2),
    ROUND((random() * 8 + 5)::numeric, 2),
    CURRENT_DATE - (random() * 365)::integer,
    CURRENT_DATE + 365,
    'ACTIVE'
FROM dim_customer c
WHERE random() > 0.4; -- Müşterilerin %60'ına mevduat tanımlar


-- ============================================================
-- 6. DAILY BALANCES (Son 3 Ay / 90 Günlük Her Gün İçin Snapshot)
-- ============================================================

-- Kredi Günlük Bakiyeleri (Son 90 Gün Her Gün)
INSERT INTO fact_loan_daily_balance (balance_date, loan_id, principal_balance, interest_receivable, overdue_principal, overdue_interest, penalty_amount, overdue_days)
SELECT 
    d.day::date,
    l.loan_id,
    ROUND((l.loan_amount * (0.95 - (CURRENT_DATE - d.day::date) * 0.001))::numeric, 2),
    ROUND((l.loan_amount * 0.008)::numeric, 2),
    CASE WHEN l.loan_status = 'OVERDUE' THEN 1500.00 ELSE 0.00 END,
    CASE WHEN l.loan_status = 'OVERDUE' THEN 80.00 ELSE 0.00 END,
    CASE WHEN l.loan_status = 'OVERDUE' THEN 25.00 ELSE 0.00 END,
    CASE WHEN l.loan_status = 'OVERDUE' THEN (CURRENT_DATE - d.day::date + 15) ELSE 0 END
FROM fact_loan l
CROSS JOIN generate_series(CURRENT_DATE - INTERVAL '90 days', CURRENT_DATE, INTERVAL '1 day') AS d(day)
ON CONFLICT (balance_date, loan_id) DO NOTHING;

-- Mevduat Günlük Bakiyeleri (Son 90 Gün Her Gün)
INSERT INTO fact_deposit_daily_balance (balance_date, deposit_id, principal_balance, accrued_interest, interest_payable)
SELECT 
    d.day::date,
    dep.deposit_id,
    dep.deposit_amount,
    ROUND((dep.deposit_amount * 0.0002 * (90 - (CURRENT_DATE - d.day::date)))::numeric, 2),
    ROUND((dep.deposit_amount * 0.0002 * (90 - (CURRENT_DATE - d.day::date)))::numeric, 2)
FROM fact_deposit dep
CROSS JOIN generate_series(CURRENT_DATE - INTERVAL '90 days', CURRENT_DATE, INTERVAL '1 day') AS d(day)
ON CONFLICT (balance_date, deposit_id) DO NOTHING;

-- Hesap Günlük Bakiyeleri (Son 90 Gün Her Gün)
INSERT INTO fact_account_daily_balance (balance_date, account_id, account_balance)
SELECT 
    d.day::date,
    a.account_id,
    ROUND((random() * 20000 + 1000)::numeric, 2)
FROM fact_account a
CROSS JOIN generate_series(CURRENT_DATE - INTERVAL '90 days', CURRENT_DATE, INTERVAL '1 day') AS d(day)
ON CONFLICT (balance_date, account_id) DO NOTHING;
