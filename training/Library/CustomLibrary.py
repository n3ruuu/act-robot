import requests
import random
import string
from datetime import datetime, timedelta

class CustomLibrary():

    def get_first_five_users(self):
        # Fetch the full list of users from the API
        response = requests.get("https://jsonplaceholder.typicode.com/users", verify=False)
        customers = response.json()

        for idx, i in enumerate(customers, start=1):
            i["birthday"] = self.get_random_birthday()
            i["password"] = self.generate_password()

            # Safer creation of stateAbbr (avoids IndexError if empty fields)
            address_info = i["address"]
            street_char = str(address_info["street"][0]).upper() if address_info.get("street") else 'X'
            suite_char = str(address_info["suite"][0]).upper() if address_info.get("suite") else 'X'
            city_char = str(address_info["city"][0]).upper() if address_info.get("city") else 'X'
            i["address"]["stateAbbr"] = street_char + suite_char + city_char

            # Last seen: random date within the last 30 days
            days_ago = random.randint(1, 30)
            last_seen_date = datetime.now() - timedelta(days=days_ago)
            i["last_seen"] = last_seen_date.strftime("%Y-%m-%d")

            # Orders: 1 to 20
            i["orders"] = random.randint(1, 20)

            # Total Spent (odd index → high spender, even index → low spender)
            if idx % 2 != 0:
                i["total_spent"] = random.choice([3600, 4500, 5200, 6000, 7500])
            else:
                i["total_spent"] = random.choice([0, 10, 50, 100, 200])

        print(f"Fetched and augmented {len(customers)} users.")
        # Return only the first 5 users as per method name
        return customers[:5]

    def get_random_birthday(self):
        # Birthday in YYYY-MM-DD format
        year = random.randint(1999, 2006)
        month = random.randint(1, 12)
        day = random.randint(1, 28)
        return f"{year}-{month:02d}-{day:02d}"

    def generate_password(self, length=8):
        if length < 4:
            raise ValueError("Password length must be at least 4.")
        chars = string.ascii_letters + string.digits + "!@#$%"
        # Guarantee at least 1 lowercase, 1 uppercase, 1 digit, 1 symbol
        password = [
            random.choice(string.ascii_lowercase),
            random.choice(string.ascii_uppercase),
            random.choice(string.digits),
            random.choice("!@#$%")
        ]
        # Fill the rest
        password += [random.choice(chars) for _ in range(length - 4)]
        random.shuffle(password)
        return ''.join(password)
