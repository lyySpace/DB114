import pandas as pd

df = pd.read_excel("./Bike.xlsx")

# (a)
a_stats = df.groupby("workday").agg(
    workday_count=("casual", "count"),
    casual_sum=("casual", "sum"),
    casual_mean=("casual", "mean"),
    casual_std=("casual", "std"),
    registered_sum=("registered", "sum"),
    registered_mean=("registered", "mean"),
    registered_std=("registered", "std"),
).reset_index()

print(a_stats.to_string(index=False))

# (b)
b_stats = df.groupby(["year", "month"]).agg(
    casual_sum=("casual", "sum"),
    casual_mean=("casual", "mean"),
    casual_std=("casual", "std"),
    registered_sum=("registered", "sum"),
    registered_mean=("registered", "mean"),
    registered_std=("registered", "std"),
).reset_index()

years = sorted(b_stats["year"].unique())
for y in years:
    sub = b_stats[b_stats["year"] == y].copy()
    print(f"\nFor {y}")
    print(sub.to_string(index=False))

# (c)
c_stats = df.groupby(["year"]).agg(
    cnt_mean=("cnt", "mean"),
    cnt_std=("cnt", "std"),
    n=("cnt", "count"),
).reset_index()

print(c_stats.to_string(index=False))







        




