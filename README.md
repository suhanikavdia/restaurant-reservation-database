# Restaurant Reservation Database

A normalized PostgreSQL database for a reservation-only restaurant that wants to prepare the right amount of food and waste less of it. It covers customers, reservations, orders and the menu, with SQL queries for top dishes, expected demand, repeat customers and waiter performance.

The restaurant and all data are fictional.

## Data model

```mermaid
erDiagram
    CUSTOMER ||--o{ RESERVATION : makes
    RESERVATION ||--o| CUSTOMER_ORDER : "leads to"
    WAITER ||--o{ CUSTOMER_ORDER : serves
    CUSTOMER_ORDER ||--o{ ORDER_ITEM : contains
    MENU_ITEM ||--o{ ORDER_ITEM : "appears in"

    CUSTOMER {
        int customer_id PK
        varchar full_name
        varchar email UK
        varchar phone
    }
    RESERVATION {
        int reservation_id PK
        int customer_id FK
        date reservation_date
        time reservation_time
        varchar seating
        smallint guests
    }
    WAITER {
        int waiter_id PK
        varchar full_name
    }
    CUSTOMER_ORDER {
        int order_id PK
        int reservation_id FK
        int waiter_id FK
        numeric total_bill
        numeric tip
        boolean food_wasted
    }
    MENU_ITEM {
        int item_id PK
        varchar item_name UK
        varchar description
        numeric price
    }
    ORDER_ITEM {
        int order_id PK
        int item_id PK
        smallint quantity
        numeric unit_price
    }
```

**Design choices**
- The model is in third normal form (3NF). An order reaches its customer through the reservation, so the customer is stored only once.
- `unit_price` keeps the price at the time of the order, so changing the menu doesn't change past bills.
- Foreign keys, unique constraints and checks stop invalid data from being saved.

## What the queries show

| Question | Result in the sample data |
|---|---|
| Best-selling dish | Margherita Pizza (11 sold) |
| Busiest day | Saturday, about 19 guests on average |
| Quietest day | Wednesday, about 12 guests on average |
| Dish never ordered | Sushi |
| Possible double bookings | 3 tables booked twice on the same day |

Expected guests by weekday is the main input for planning how much food to prepare.

## Run it

You need PostgreSQL 12 or later.

```bash
createdb restaurant
psql -d restaurant -f sql/01_schema.sql
psql -d restaurant -f sql/02_sample_data.sql
psql -d restaurant -f sql/03_checks.sql
psql -d restaurant -f sql/04_queries.sql
```

| File | Purpose |
|---|---|
| `01_schema.sql` | Tables, keys, constraints and indexes |
| `02_sample_data.sql` | 52 customers, 101 reservations and orders, 30 menu items |
| `03_checks.sql` | Data quality checks, each expected to return 0 |
| `04_queries.sql` | Eight analysis queries using joins, CTEs and window functions |

## Limitations

- Only 44 of the 101 orders list their dishes (all 44 match their bills exactly), so dish rankings cover part of the sales.
- Reservation time and food waste have columns but no data yet, so the effect on waste can't be measured.
- The data covers about one month, so weekday averages rest on four or five days each.

## Credits

Based on a team project for CIS 9340 at Baruch College (Fall 2023) by Divyansh Agrawal, Lavanya Nagesh, Sonali Sharma and Suhani Kavdia.
