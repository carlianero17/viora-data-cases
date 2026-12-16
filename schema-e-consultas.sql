-- Cases Viora Stay e Viora Fluxo Diário
-- Schema relacional derivado dos modelos desenhados e consultas que reproduzem os KPIs.
-- Dialeto: SQL padrão com recursos comuns a SQL Server/PostgreSQL (ajustar tipos conforme o banco).

-- ===================== Viora Stay =====================
CREATE TABLE room_type (
    room_type_id INT PRIMARY KEY,
    name VARCHAR(80) NOT NULL,
    capacity INT NOT NULL,
    base_price DECIMAL(10,2) NOT NULL
);

CREATE TABLE room (
    room_id INT PRIMARY KEY,
    number VARCHAR(20) NOT NULL,
    floor INT,
    room_type_id INT NOT NULL REFERENCES room_type(room_type_id),
    status VARCHAR(20) NOT NULL -- available, occupied, dirty, maintenance
);

CREATE TABLE guest (
    guest_id INT PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    document VARCHAR(30),
    email VARCHAR(120),
    phone VARCHAR(30)
);

CREATE TABLE reservation (
    reservation_id INT PRIMARY KEY,
    guest_id INT NOT NULL REFERENCES guest(guest_id),
    room_id INT NOT NULL REFERENCES room(room_id),
    check_in DATE NOT NULL,
    check_out DATE NOT NULL,
    adults INT NOT NULL,
    children INT NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL, -- pending, confirmed, checked_in, checked_out, cancelled
    source VARCHAR(30),          -- WhatsApp, Booking, Direto, Airbnb, Outros
    total_amount DECIMAL(12,2),
    CHECK (check_out > check_in)
);

CREATE TABLE rate_by_season (
    rate_id INT PRIMARY KEY,
    room_type_id INT NOT NULL REFERENCES room_type(room_type_id),
    season VARCHAR(40) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    price DECIMAL(10,2) NOT NULL
);

CREATE TABLE payment (
    payment_id INT PRIMARY KEY,
    reservation_id INT NOT NULL REFERENCES reservation(reservation_id),
    amount DECIMAL(12,2) NOT NULL,
    method VARCHAR(30),
    status VARCHAR(20) NOT NULL, -- completed, pending
    paid_at DATETIME
);

CREATE TABLE consumption (
    consumption_id INT PRIMARY KEY,
    reservation_id INT NOT NULL REFERENCES reservation(reservation_id),
    item VARCHAR(120) NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL
);

-- Ocupação por data, derivada das reservas (não do status manual do quarto)
SELECT d.stay_date,
       COUNT(DISTINCT r.room_id) AS occupied_rooms,
       (SELECT COUNT(*) FROM room) AS total_rooms,
       100.0 * COUNT(DISTINCT r.room_id) / (SELECT COUNT(*) FROM room) AS occupancy_pct
FROM (SELECT CAST('2026-12-16' AS DATE) AS stay_date) d
LEFT JOIN reservation r
  ON r.status IN ('confirmed','checked_in','checked_out')
 AND d.stay_date >= r.check_in AND d.stay_date < r.check_out
GROUP BY d.stay_date;

-- ADR e RevPAR do mês (receita de hospedagem por noite vendida e por quarto disponível)
WITH nights AS (
    SELECT SUM(DATEDIFF(day, check_in, check_out)) AS sold_nights,
           SUM(total_amount) AS room_revenue
    FROM reservation
    WHERE status IN ('checked_in','checked_out')
      AND check_in >= '2026-12-01' AND check_in < '2027-01-01'
)
SELECT room_revenue / NULLIF(sold_nights,0) AS adr,
       room_revenue / NULLIF((SELECT COUNT(*) FROM room) * 31,0) AS revpar
FROM nights;

-- Receita e reservas por canal de origem
SELECT source, COUNT(*) AS reservations, SUM(total_amount) AS revenue
FROM reservation
WHERE status <> 'cancelled'
GROUP BY source
ORDER BY revenue DESC;

-- Pendência por reserva: total menos pagamentos concluídos
SELECT r.reservation_id,
       r.total_amount,
       COALESCE(SUM(CASE WHEN p.status='completed' THEN p.amount END),0) AS paid,
       r.total_amount - COALESCE(SUM(CASE WHEN p.status='completed' THEN p.amount END),0) AS pending
FROM reservation r
LEFT JOIN payment p ON p.reservation_id = r.reservation_id
GROUP BY r.reservation_id, r.total_amount
HAVING r.total_amount - COALESCE(SUM(CASE WHEN p.status='completed' THEN p.amount END),0) > 0;

-- ===================== Viora Fluxo Diário =====================
CREATE TABLE company (
    company_id INT PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    segment VARCHAR(60),
    city VARCHAR(80),
    is_mei BIT NOT NULL DEFAULT 0,
    min_balance_alert DECIMAL(12,2),
    alert_days_before INT
);

CREATE TABLE cash_transaction (
    transaction_id INT PRIMARY KEY,
    company_id INT NOT NULL REFERENCES company(company_id),
    type VARCHAR(10) NOT NULL, -- entrada, saida
    amount DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    category VARCHAR(60) NOT NULL,
    payment_method VARCHAR(20), -- dinheiro, pix, debito, credito
    paid BIT NOT NULL DEFAULT 1,
    due_date DATE,
    occurred_on DATE NOT NULL
);

-- Entradas, saídas e saldo do mês, separando caixa (pago) de competência
SELECT YEAR(occurred_on) AS yr, MONTH(occurred_on) AS mo,
       SUM(CASE WHEN type='entrada' AND paid=1 THEN amount ELSE 0 END) AS inflows,
       SUM(CASE WHEN type='saida'   AND paid=1 THEN amount ELSE 0 END) AS outflows,
       SUM(CASE WHEN paid=1 THEN CASE WHEN type='entrada' THEN amount ELSE -amount END ELSE 0 END) AS balance
FROM cash_transaction
WHERE company_id = 1
GROUP BY YEAR(occurred_on), MONTH(occurred_on)
ORDER BY yr, mo;

-- Saldo acumulado diário dos últimos 30 dias
WITH daily AS (
    SELECT occurred_on,
           SUM(CASE WHEN type='entrada' THEN amount ELSE -amount END) AS net
    FROM cash_transaction
    WHERE company_id = 1 AND paid = 1
      AND occurred_on >= DATEADD(day,-30,CAST(GETDATE() AS DATE))
    GROUP BY occurred_on
)
SELECT occurred_on, net,
       SUM(net) OVER (ORDER BY occurred_on) AS cumulative_balance
FROM daily
ORDER BY occurred_on;

-- Score de saúde financeira do mês (regra explicável, 0 a 100)
WITH m AS (
    SELECT SUM(CASE WHEN type='entrada' THEN amount ELSE 0 END) AS inflows,
           SUM(CASE WHEN type='saida'   THEN amount ELSE 0 END) AS outflows
    FROM cash_transaction
    WHERE company_id = 1 AND paid = 1
      AND occurred_on >= DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1)
)
SELECT inflows, outflows,
       CASE WHEN inflows = 0 THEN 0
            ELSE LEAST(100, GREATEST(0, (1 - outflows / inflows) * 100 + 50))
       END AS health_score
FROM m;
