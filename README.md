 Car Rental Database 

A relational database for a small car rental company, written in SQL for **MariaDB** and tested with **DBeaver**.

The project shows how to Make a whole sydtem step by step.

 Features

- Primary keys, foreign keys, `UNIQUE`, `NOT NULL`, `CHECK`, `ENUM` and `DEFAULT` constraints
- Sample data for every table
- Queries with `JOIN`, `LEFT JOIN`, `GROUP BY`, `HAVING`,
- `INSERT`, `UPDATE` and `DELETE` examples
- A view (`v_rental_summary`) that combines five tables

 Database Design

The database `car_rental` and has these tables:

| Table | Purpose |
|---|---|
| `branches` | locations of the company |
| `customers` | Pesrson who rent cars |
| `cars` | The vehicles, each belonging to one branch |
| `rentals` | A customer renting a car for a date range |
| `payments` | Payments made for a rental |

 Relationships
- One branch has many car
- One customer can have many rental
- One car can be rented many times.
- One rental can have many payments.

The `rentals` table connects customers and cars, so it solves the many-to-many relationship between them.

Table columns

customers: `customer_id` , `first_name`, `last_name`, `emaile), `phone`, `license_number` (unique), `created_at`

branches: `branch_id` , `branch_name`, `city`, `address`, `phone`

cars: `car_id` , `branch_id` , `brand`, `model`, `year`, `plate_number` , `daily_rate`, `status`

rentals: `rental_id` (PK), `customer_id` (FK), `car_id` , `start_date`, `end_date`, `status`

payments: `payment_id` , `rental_id` (FK), `amount`, `payment_date`, `payment_method`

 Normalization

 Constraints

| Constraint | Used for |
|---|---|
| `PRIMARY KEY` + `AUTO_INCREMENT` | Unique, automatically generated IDs |
| `NOT NULL` | Required fields |
| `UNIQUE` | `email`, `license_number`, `plate_number`, `branch_name` |
| `CHECK` | Year between 2000 and 2030, rate and amount greater than 0, end date not before start date |
| `ENUM` | Car status, rental status , payment method |
| `DEFAULT` | New cars are `available`, new rentals are `active`, customer creation date is today |
| `FOREIGN KEY` | Links `cars`, `rentals` and `payments` to their parent tables |

Foreign key rules:

- `ON DELETE RESTRICT`: a branch, customer or car that is still referenced cannot be deleted.
- `ON DELETE CASCADE`  deleting a rental also deletes its payments
- `ON UPDATE CASCADE`: if a key changes, related rows are updated automatically

An index on `rentals (start_date, end_date)` speeds up searches by date.

 Sample Data

| Table | Rows |
|---|---|
| `branches` | 3 (Berlin Central, Berlin Airport, Munich Station) |
| `customers` | 5 |
| `cars` | 6 (Volkswagen Golf, BMW 320i, Toyota Yaris, Mercedes C200, Audi A3, Skoda Octavia) |
| `rentals` | 6 (4 completed, 2 active) |
| `payments` | 5 |

Queries and Operations

The script is split into labeled sections:

| Content |
|---|---|
| A) SELECT | Available cars sorted by price, cars in a price range |
| B) JOINS | Rental history with customer and car, cars with their branch, customers who never rented (`LEFT JOIN`), rentals without a payment |
| D) SUBQUERY | Cars more expensive than the average rate |
| C) Totals | total revenue, revenue per payment method, customers with 2+ rentals (`HAVING`), |
| D) SUBQUERY | cars more expensive than the average rate |
| E) INSERT | New customer, new rental and car status change |
|

 Example results

Total revenue :

| total_revenue |
|---|
| 875.00 |

Revenue per payment method :

| payment_method | payments | total |
|---|---|---|
| card | 3 | 505.00 |
| cash | 1 | 160.00 |
| bank_transfer | 1 | 210.00 |

Other expected results:

- `B4` returns rental 6 (Sara Meyer), which has no payment yet.
- `C3` returns Husnain Ali with 2 rentals.
- `D1` returns the BMW 320i, Mercedes C200 and Audi A3, because the average daily rate is 62.50.

 Error Handling

The database protects its data with constraints instead of application code. When a rule is broken, the statement fails with an error and nothing is saved. Section H contains four ready-made tests. Remove the `--` in front of **one** test at a time to try it:

| Test | What happens | Error |
|---|---|---|
| H1 | Customer with a duplicate email | `UNIQUE` violation (error 1062) |
| H2 | Rental for a car that does not exist | `FOREIGN KEY` violation (error 1452) |
| H3 | Rental that ends before it starts | `CHECK` violation (`chk_dates`) |
Requirements

How to Run

 Option 1: DBeaver

1. Start your MariaDB server
2. In DBeaver, create a connection
3. Open `Final_pro.sql` in the SQL editor and select your MariaDB connection.
4. Run the whole file with Execute Script .
5. Refresh the connection (`F5`) to see the `car_rental` database and its tables.

To run a single query, select it and press `Ctrl + Enter`.

USE car_rental;      
SHOW TABLES;
SELECT * FROM v_rental_summary;

> Note: sections E, F and G change the data. To restore the original data, run the whole script again.

 Limitations and Future Improvements

- The database do not yet prevent two rentals of the same car from overlapping in time. A trigger could enforce this this to do.
- The cost of a rental is calculated in a query and not stored. The payments in the sample data may represent deposits or partial payments.
        
