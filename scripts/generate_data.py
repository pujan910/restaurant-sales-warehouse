"""Make synthetic restaurant data as CSV files. Same seed, same data. Standard library only."""
import csv
import random
from datetime import date, timedelta
from pathlib import Path

random.seed(521)
OUT = Path(__file__).resolve().parent.parent / "data"
OUT.mkdir(exist_ok=True)
START, END = date(2024, 1, 1), date(2025, 6, 30)
SALES = 60_000


def write(name, header, rows):
    with open(OUT / f"{name}.csv", "w", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(header)
        w.writerows(rows)


stores = [
    (1, "Loop", "Chicago", "IL", "Midwest", 1.35), (2, "Wicker Park", "Chicago", "IL", "Midwest", 1.10),
    (3, "Naperville", "Naperville", "IL", "Midwest", 0.80), (4, "Downtown", "Milwaukee", "WI", "Midwest", 0.75),
    (5, "Deep Ellum", "Dallas", "TX", "South", 1.05), (6, "Plano", "Plano", "TX", "South", 0.85),
    (7, "Capitol Hill", "Seattle", "WA", "West", 0.95), (8, "Bellevue", "Bellevue", "WA", "West", 0.70),
]
menu = [
    (1, "Margherita Pizza", "Main", 14.00, 4.10, 1), (2, "Pepperoni Pizza", "Main", 16.00, 5.20, 0),
    (3, "Chicken Bowl", "Main", 13.50, 4.90, 0), (4, "Veggie Burger", "Main", 12.50, 4.40, 1),
    (5, "Cheeseburger", "Main", 13.00, 4.80, 0), (6, "Salmon Plate", "Main", 21.00, 10.90, 0),
    (7, "Caesar Salad", "Starter", 9.50, 2.60, 1), (8, "Garlic Bread", "Starter", 6.00, 1.10, 1),
    (9, "Wings", "Starter", 11.00, 5.10, 0), (10, "Tomato Soup", "Starter", 7.00, 1.50, 1),
    (11, "Cheesecake", "Dessert", 8.00, 2.40, 1), (12, "Brownie", "Dessert", 6.50, 1.40, 1),
    (13, "Soda", "Drink", 3.00, 0.35, 1), (14, "Iced Tea", "Drink", 3.50, 0.40, 1),
    (15, "Craft Beer", "Drink", 7.50, 2.30, 1),
]
popularity = [9, 11, 10, 5, 10, 3, 6, 8, 6, 3, 4, 5, 14, 8, 6]
first = "Ava Ben Carla Dev Elena Frank Grace Hassan Iris Jamal Kira Leo Maya Noah Omar Priya Quinn Rosa Sam Tara".split()
last = "Adams Brooks Chen Diaz Evans Flores Gupta Hughes Ivanov Jones Khan Lopez Miller Nguyen Owens Patel Reed Silva".split()

customers = []
for i in range(1, 2001):
    member = random.random() < 0.4
    level = random.choices(["Silver", "Gold", "Platinum"], [6, 3, 1])[0] if member else "None"
    customers.append((i, random.choice(first), random.choice(last), random.choice(["Female", "Male", "Other"]),
                      random.randint(18, 78), random.choice(stores)[2], int(member), level))

days = [START + timedelta(d) for d in range((END - START).days + 1)]
dates = [(int(d.strftime("%Y%m%d")), d.isoformat(), d.strftime("%A"), d.day, d.month, d.strftime("%B"),
          (d.month - 1) // 3 + 1, d.year, int(d.weekday() >= 5)) for d in days]


def period(hour):
    return "Lunch" if 11 <= hour < 15 else "Afternoon" if hour < 17 else "Dinner" if hour < 21 else "Late Night"


times = [(h * 100 + m, h, m, period(h)) for h in range(11, 23) for m in range(0, 60, 15)]

# Busier on weekends and in summer, slowly growing over time.
day_weights = [(1.4 if d.weekday() >= 5 else 1.0) * (1.15 if d.month in (6, 7, 8) else 1.0) * (1 + 0.0004 * i)
               for i, d in enumerate(days)]
hour_weight = {11: 4, 12: 9, 13: 7, 14: 3, 15: 2, 16: 2, 17: 6, 18: 10, 19: 10, 20: 6, 21: 3, 22: 2}
regulars = [3 if c[6] else 1 for c in customers]          # members visit more often

n = SALES
picked = zip(
    random.choices(days, day_weights, k=n), random.choices(times, [hour_weight[t[1]] for t in times], k=n),
    random.choices(stores, [s[5] for s in stores], k=n), random.choices(customers, regulars, k=n),
    random.choices(menu, popularity, k=n), random.choices(["Dine-in", "Takeout", "Delivery"], [50, 28, 22], k=n),
)
sales = []
for i, (day, t, store, customer, item, kind) in enumerate(sorted(picked, key=lambda r: (r[0], r[1])), 1):
    minutes = accurate = ""
    if kind == "Delivery":
        minutes = max(12, round(random.gauss(34 + (6 if t[3] == "Dinner" else 0) + (5 if store[0] == 5 else 0), 8)))
    if kind != "Dine-in":
        accurate = int(random.random() < (0.90 if store[0] == 5 else 0.96))
    sales.append((i, int(day.strftime("%Y%m%d")), t[0], store[0], "" if random.random() < 0.35 else customer[0],
                  item[0], kind, random.choices([1, 2, 3, 4], [70, 21, 6, 3])[0], f"{item[3]:.2f}", minutes, accurate))

write("DimStore", ["StoreID", "StoreName", "City", "State", "Region"], [s[:5] for s in stores])
write("DimMenuItem", ["MenuItemID", "ItemName", "Category", "Price", "Cost", "IsVegetarian"], menu)
write("DimCustomer", ["CustomerID", "FirstName", "LastName", "Gender", "Age", "City", "IsMember", "MembershipLevel"], customers)
write("DimDate", ["DateID", "FullDate", "DayName", "DayOfMonth", "MonthNumber", "MonthName", "Quarter", "Year", "IsWeekend"], dates)
write("DimTime", ["TimeID", "Hour", "Minute", "PeriodOfDay"], times)
write("FactSales", ["SalesID", "DateID", "TimeID", "StoreID", "CustomerID", "MenuItemID", "OrderType", "Quantity",
                    "UnitPrice", "DeliveryTimeMin", "OrderAccuracyFlag"], sales)
print(f"{len(sales):,} sales, {len(days)} days, {len(stores)} stores -> {OUT}")
