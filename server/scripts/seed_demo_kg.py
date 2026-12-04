"""Second demo account: a student in Bishkek with realistic amounts in som.

About 3 months of history, the total balance ends at about 40 000 som.
Like seed_demo.py, it talks to the API over HTTP, so it works with the
local server and with the server on Render.

Usage (from the server folder):
    .venv\\Scripts\\python.exe scripts\\seed_demo_kg.py
    .venv\\Scripts\\python.exe scripts\\seed_demo_kg.py --url https://cash-compass-api.onrender.com

Only the Python standard library is used, nothing to install.
"""

import argparse
import random
from datetime import date, timedelta

from seed_demo import Api, log_in_or_register, month_starts

DEFAULT_URL = "http://127.0.0.1:8000"
DEFAULT_EMAIL = "aizada@cashcompass.app"
DEFAULT_PASSWORD = "demo12345"
NAME = "Aizada"

TARGET_BALANCES = {"MBank": 29_500, "Optima": 8_000, "Cash": 2_500}
STIPEND_DAY = 25
STIPEND_AMOUNT = 1_500


def server_today(api: Api) -> date:
    """The server's own date (Render runs in UTC, the laptop may already be
    on the next day). History ends the day before it, so the regular
    payments the server creates never repeat a day of the history."""
    info = api.call("GET", "/stipend/allowance")
    return date.fromisoformat(info["next_stipend_date"]) - timedelta(days=info["days_left"])


def build_transactions(today: date) -> list[dict]:
    """A Bishkek student's life from the first day of the month 2 months ago
    until yesterday. Accounts and categories are names here, ids come later."""
    rng = random.Random(7)
    items = []

    def expense(day, category, amount, note, account="MBank", impulsive=False):
        items.append({"kind": "expense", "amount": amount, "date": day, "account": account,
                      "category": category, "note": note, "is_impulsive": impulsive})

    def income(day, category, amount, note, account="MBank"):
        items.append({"kind": "income", "amount": amount, "date": day, "account": account,
                      "category": category, "note": note})

    def transfer(day, amount, from_account, to_account, note):
        items.append({"kind": "transfer", "amount": amount, "date": day,
                      "account": from_account, "to_account": to_account, "note": note})

    first_day = month_starts(today, 3)[0]
    day = first_day
    while day < today:
        weekday = day.weekday()

        if day.day == 1:
            income(day, "Gift", 8_000, "From parents")
        if day.day == 10:
            income(day, "Salary", 12_000, "Part-time job, coffee shop")
        if day.day == STIPEND_DAY:
            income(day, "Stipend", STIPEND_AMOUNT, "Stipend")
        if day.day == 20 and day < today.replace(day=1):  # full months only
            income(day, "Other income", 5_000, "Translation, freelance")

        if day.day == 1:
            expense(day, "Housing", 2_500, "Dormitory")
        if day.day == 2:
            transfer(day, 6_000, "MBank", "Optima", "Top up Optima")
        if day.day == 3:
            expense(day, "Health", 1_500, "Gym", account="Optima")
        if day.day == 5:
            expense(day, "Subscriptions", 350, "O! mobile", account="Optima")
            expense(day, "Education", 400, "Books and printing")

        if weekday == 5 and day.isocalendar().week % 2 == 0:
            transfer(day, 1_500, "MBank", "Cash", "ATM")

        # Lunch in the university canteen and coffee on study days
        if weekday < 5 and rng.random() < 0.6:
            expense(day, "Food", rng.choice([180, 220, 250, 280]),
                    rng.choice(["Canteen", "Lunch", "Samsa and tea", "Lagman"]))
        if weekday < 5 and rng.random() < 0.25:
            expense(day, "Food", rng.choice([150, 180]), "Coffee")
        # Food delivery in the evening - often an impulse
        if rng.random() < 0.07:
            expense(day, "Food", rng.choice([350, 380, 420]), "Food delivery",
                    account="Optima", impulsive=True)

        # Groceries on Sundays, Osh bazaar with cash on Saturdays
        if weekday == 6:
            expense(day, "Groceries", rng.randrange(900, 1_500, 50), "Globus", account="Optima")
        if weekday == 5:
            expense(day, "Groceries", rng.randrange(400, 700, 50), "Osh bazaar", account="Cash")

        # Bus card top-up every Monday, a taxi sometimes
        if weekday == 0:
            expense(day, "Transport", 200, "Tulpar bus card", account="Cash")
        if rng.random() < 0.1:
            expense(day, "Transport", rng.choice([150, 200, 280]), "Yandex Go")

        # Fun on Fridays
        if weekday == 4 and rng.random() < 0.5:
            expense(day, "Entertainment", rng.choice([350, 450, 600]),
                    rng.choice(["Cinema", "Bowling", "Cafe with friends"]),
                    impulsive=rng.random() < 0.4)

        # Clothes once in a while, pharmacy sometimes
        if day.day == 18 and rng.random() < 0.6:
            expense(day, "Clothes", rng.choice([2_500, 3_500, 4_500]), "New sneakers",
                    impulsive=True)
        if rng.random() < 0.03:
            expense(day, "Health", rng.choice([250, 400]), "Pharmacy")

        day += timedelta(days=1)

    # One unusual purchase yesterday: the anomaly detector notices it,
    # and it breaks the Entertainment limit, so Home shows a red warning
    if today.day > 1:
        expense(today - timedelta(days=1), "Entertainment", 3_500, "Concert ticket",
                impulsive=True)
    return items


def starting_balances(items: list[dict]) -> dict[str, float]:
    """Pick starting balances so that after the history the accounts hold
    about TARGET_BALANCES."""
    change = {name: 0.0 for name in TARGET_BALANCES}
    for item in items:
        if item["kind"] == "income":
            change[item["account"]] += item["amount"]
        else:
            change[item["account"]] -= item["amount"]
        if item["kind"] == "transfer":
            change[item["to_account"]] += item["amount"]
    return {name: max(TARGET_BALANCES[name] - change[name], 500) for name in TARGET_BALANCES}


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--url", default=DEFAULT_URL, help=f"server address (default {DEFAULT_URL})")
    parser.add_argument("--email", default=DEFAULT_EMAIL)
    parser.add_argument("--password", default=DEFAULT_PASSWORD)
    args = parser.parse_args()

    api = Api(args.url)
    print(f"Server: {api.base_url}")
    print("Health:", api.call("GET", "/health"))

    created = log_in_or_register(api, args.email, args.password)
    print("Account:", args.email, "(new)" if created else "(already existed)")
    if api.call("GET", "/transactions?limit=1"):
        print("This account already has data, nothing to do.")
        return

    api.call("PUT", "/auth/me", {"name": NAME, "stipend_day": STIPEND_DAY,
                                 "stipend_amount": STIPEND_AMOUNT})
    today = server_today(api)
    items = build_transactions(today)

    accounts = {}
    for name, kind in [("MBank", "card"), ("Optima", "card"), ("Cash", "cash")]:
        balance = starting_balances(items)[name]
        accounts[name] = api.call("POST", "/accounts", {
            "name": name, "type": kind, "balance": balance,
        })["id"]
    cats = {c["name"]: c["id"] for c in api.call("GET", "/categories")}

    for category, limit in [("Food", 5_000), ("Entertainment", 2_000), ("Transport", 1_500)]:
        api.call("PUT", f"/budgets/{cats[category]}", {"limit_amount": limit})

    for number, item in enumerate(items, start=1):
        body = {"kind": item["kind"], "amount": item["amount"],
                "date": item["date"].isoformat(), "account_id": accounts[item["account"]],
                "note": item["note"]}
        if item["kind"] == "transfer":
            body["to_account_id"] = accounts[item["to_account"]]
        else:
            body["category_id"] = cats[item["category"]]
        if item["kind"] == "expense":
            body["is_impulsive"] = item["is_impulsive"]
        api.call("POST", "/transactions", body)
        if number % 25 == 0:
            print(f"  {number}/{len(items)} transactions...")

    # Regular payments start today or later: the history ends yesterday
    for name, amount, account, category, day in [
        ("Dormitory", 2_500, "MBank", "Housing", 1),
        ("Gym", 1_500, "Optima", "Health", 3),
        ("O! mobile", 350, "Optima", "Subscriptions", 5),
    ]:
        api.call("POST", "/recurring", {
            "name": name, "amount": amount, "account_id": accounts[account],
            "category_id": cats[category], "day_of_month": day,
        })

    for name, target, saved in [("Laptop", 60_000, 15_000), ("Trip to Issyk-Kul", 20_000, 6_000)]:
        api.call("POST", "/goals", {"name": name, "target_amount": target, "saved_amount": saved})

    total = api.call("GET", "/accounts")["total_balance"]
    print(f"Done: {len(items)} transactions. Total balance {total:,.0f} som")
    print(f"Log in with {args.email} / {args.password}")


if __name__ == "__main__":
    main()
