print("Hi from R")


# ===============================
# CS 591 - Assignment 3
# Student: <Your Name / Roll No>
# Date: 16th Nov, 2025
# ===============================

# Load required packages
library(DBI)
library(RMariaDB)
library(data.table)
library(ggplot2)

# -------------------------------
# Step 1: Connect to Sakila database
# -------------------------------
con <- dbConnect(
  MariaDB(),
  user = "root",
  password = "Admin",   # your MySQL root password
  host = "127.0.0.1",
  dbname = "sakila"
)

# -------------------------------
# Step 2: Load tables as data.table
# -------------------------------
film_dt          <- as.data.table(dbGetQuery(con, "SELECT * FROM film"))
language_dt      <- as.data.table(dbGetQuery(con, "SELECT * FROM language"))
customer_dt      <- as.data.table(dbGetQuery(con, "SELECT * FROM customer"))
store_dt         <- as.data.table(dbGetQuery(con, "SELECT * FROM store"))
staff_dt         <- as.data.table(dbGetQuery(con, "SELECT * FROM staff"))
payment_dt       <- as.data.table(dbGetQuery(con, "SELECT * FROM payment"))
inventory_dt     <- as.data.table(dbGetQuery(con, "SELECT * FROM inventory"))
film_category_dt <- as.data.table(dbGetQuery(con, "SELECT * FROM film_category"))
category_dt      <- as.data.table(dbGetQuery(con, "SELECT * FROM category"))

# ===============================
# Q1: Films with rating PG and rental_duration > 5
# ===============================
pg_films <- film_dt[rating == "PG" & rental_duration > 5]
print("Q1: Films with PG rating and rental duration > 5")
print(head(pg_films))  # show first 6 rows

# ===============================
# Q2: Average rental rate grouped by rating
# ===============================
avg_rental <- film_dt[, .(avg_rental_rate = mean(rental_rate)), by = rating]
print("Q2: Average rental rate grouped by rating")
print(avg_rental)

# ===============================
# Q3: Count total films per language
# ===============================
films_lang <- merge(film_dt, language_dt, by = "language_id")
films_count_lang <- films_lang[, .N, by = name]   # N = count
setnames(films_count_lang, c("name", "total_films"))
print("Q3: Total number of films per language")
print(films_count_lang)

# ===============================
# Q4: Customers' names and store they belong to
# ===============================
customers_store <- merge(customer_dt, store_dt, by = "store_id")
customers_store_dt <- customers_store[, .(customer_name = paste(first_name, last_name),
                                          store_id)]
print("Q4: Customers' names and store they belong to")
print(head(customers_store_dt))

# ===============================
# Q5: Payment amount, payment date, staff member
# ===============================
payment_staff <- merge(payment_dt, staff_dt, by = "staff_id")
payment_staff_dt <- payment_staff[, .(amount, payment_date, staff_name = paste(first_name, last_name))]
print("Q5: Payment amount, payment date, and staff member")
print(head(payment_staff_dt))

# ===============================
# Q6: Films that are not rented
# ===============================
rented_film_ids <- unique(inventory_dt[, film_id])
not_rented <- film_dt[!film_id %in% rented_film_ids]
print("Q6: Films that are not rented")
print(head(not_rented))

# ===============================
# Q7: Plot example - Number of films per rating
# ===============================
print("Q7: Plot - Number of films by rating")
ggplot(film_dt, aes(x = rating)) +
  geom_bar(fill = "steelblue") +
  labs(title = "Number of Films by Rating", x = "Rating", y = "Count") +
  theme_minimal()




