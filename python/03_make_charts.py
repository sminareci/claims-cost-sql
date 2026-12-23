"""Make two simple charts from the SQL query outputs."""
import pandas as pd
import matplotlib.pyplot as plt

# Chart 1: Top 5 APC codes by estimated Medicare payment
q2 = pd.read_csv("outputs/tables/q2.csv").head(5)
fig, ax = plt.subplots(figsize=(9, 4.5))
ax.barh(q2["APC_Desc"], q2["est_total_medicare_payment"] / 1e6, color="#2166ac")
ax.set_xlabel("Estimated total Medicare payment ($ millions)")
ax.set_title("Top 5 APC codes — Tennessee outpatient hospitals, 2020")
ax.invert_yaxis()
plt.tight_layout()
plt.savefig("outputs/figures/top5_apc.png", dpi=150)
print("Saved outputs/figures/top5_apc.png")

# Chart 2: Urban vs rural comparison
q6 = pd.read_csv("outputs/tables/q6.csv")
fig, ax = plt.subplots(figsize=(7, 4))
ax.bar(q6["area_type"], q6["avg_payment_per_service"], color="#4393c3")
ax.set_ylabel("Average Medicare payment per service ($)")
ax.set_title("Payment per service by area type — TN outpatient, 2020")
plt.tight_layout()
plt.savefig("outputs/figures/urban_rural.png", dpi=150)
print("Saved outputs/figures/urban_rural.png")