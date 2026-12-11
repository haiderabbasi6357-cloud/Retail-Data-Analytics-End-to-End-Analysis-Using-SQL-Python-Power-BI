"""
Retail Data Analytics: Python RFM Analysis and Power BI Export
----------------------------------------------------------------
Input:
    Retail_Data.csv

Output:
    EcommerceDashboardData.xlsx

Place this script in the same folder as Retail_Data.csv, then run:
    python Retail_RFM_Analysis.py

The script:
1. Loads and labels the source CSV columns.
2. Converts dates and numeric fields.
3. Filters out rows without a customer ID and non-positive quantities.
4. Calculates customer-level Recency, Frequency and Monetary (RFM).
5. Assigns RFM scores, customer segments and a rule-based churn flag.
6. Adds the customer-level RFM fields to each transaction row.
7. Exports the final transaction-level dataset for Power BI.
"""

import pandas as pd


# ---------------------------------------------------------------------
# 1. Load the retail data
# ---------------------------------------------------------------------

INPUT_FILE = "Retail_Data.csv"
OUTPUT_FILE = "EcommerceDashboardData.xlsx"

column_names = [
    "Invoice",
    "StockCode",
    "Description",
    "Quantity",
    "InvoiceDate",
    "Price",
    "Customer_ID",
    "Country",
]

df = pd.read_csv(INPUT_FILE, header=None)
df.columns = column_names

# Convert columns to their appropriate data types.
df["InvoiceDate"] = pd.to_datetime(df["InvoiceDate"], errors="coerce")
df["Quantity"] = pd.to_numeric(df["Quantity"], errors="coerce")
df["Price"] = pd.to_numeric(df["Price"], errors="coerce")


# ---------------------------------------------------------------------
# 2. Prepare transaction data for RFM analysis
# ---------------------------------------------------------------------

# Keep transactions with a customer ID, a valid date and positive quantity.
# A positive quantity excludes returns/cancellations from this RFM analysis.
rfm_data = df[
    df["Customer_ID"].notna()
    & df["InvoiceDate"].notna()
    & df["Quantity"].gt(0)
    & df["Price"].notna()
].copy()

rfm_data["TotalPrice"] = rfm_data["Quantity"] * rfm_data["Price"]


# ---------------------------------------------------------------------
# 3. Calculate Recency, Frequency and Monetary
# ---------------------------------------------------------------------

# Fixed snapshot date makes the results reproducible.
snapshot_date = pd.Timestamp("2011-12-10")

rfm = (
    rfm_data.groupby("Customer_ID")
    .agg(
        Recency=("InvoiceDate", lambda dates: (snapshot_date - dates.max()).days),
        Frequency=("Invoice", "nunique"),
        Monetary=("TotalPrice", "sum"),
    )
    .reset_index()
)


# ---------------------------------------------------------------------
# 4. Calculate RFM scores
# ---------------------------------------------------------------------

# Ranking before qcut helps avoid errors when many customers have identical
# Recency or Monetary values. Frequency is ranked for the same reason.
rfm["R-Score"] = pd.qcut(
    rfm["Recency"].rank(method="first"),
    q=5,
    labels=[5, 4, 3, 2, 1],).astype(int)

rfm["F-Score"] = pd.qcut(
    rfm["Frequency"].rank(method="first"),
    q=5,
    labels=[1, 2, 3, 4, 5],
).astype(int)

rfm["M-Score"] = pd.qcut(
    rfm["Monetary"].rank(method="first"),
    q=5,
    labels=[1, 2, 3, 4, 5],
).astype(int)


# ---------------------------------------------------------------------
# 5. Assign customer segments and identify churn risk
# ---------------------------------------------------------------------

def segment_customers(row):
    """Assign a simple rule-based segment using the RFM scores."""
    if row["R-Score"] >= 4 and row["F-Score"] >= 4 and row["M-Score"] >= 4:
        return "Champion"
    elif row["R-Score"] >= 3 and row["F-Score"] >= 3:
        return "Loyal"
    elif row["R-Score"] <= 2 and row["F-Score"] >= 3:
        return "At Risk"
    elif row["R-Score"] >= 3 and row["F-Score"] <= 2:
        return "New"
    else:
        return "Lost"


rfm["Segment"] = rfm.apply(segment_customers, axis=1)

# Rule-based churn flag: customer has not purchased for more than 90 days.
rfm["Churned"] = rfm["Recency"] > 90


# ---------------------------------------------------------------------
# 6. Prepare transaction-level data for Power BI
# ---------------------------------------------------------------------

# Add month and transaction revenue to each transaction.
df["InvoiceMonth"] = df["InvoiceDate"].dt.to_period("M").dt.to_timestamp()
df["Revenue"] = df["Quantity"] * df["Price"]

# Use Power BI-friendly column names.
rfm = rfm.rename(
    columns={
        "R-Score": "R_Score",
        "F-Score": "F_Score",
        "M-Score": "M_Score",
        "Churned": "IsChurned",
    }
)

# Attach each customer's RFM metrics and segment to their transaction rows.
df_final = df.merge(
    rfm[
        [
            "Customer_ID",
            "Recency",
            "Frequency",
            "Monetary",
            "R_Score",
            "F_Score",
            "M_Score",
            "Segment",
            "IsChurned",
        ]
    ],
    on="Customer_ID",
    how="left",
)


# ---------------------------------------------------------------------
# 7. Export the final dataset
# ---------------------------------------------------------------------

df_final.to_excel(OUTPUT_FILE, index=False)

print(f"RFM analysis completed successfully.")
print(f"Customers analysed: {rfm['Customer_ID'].nunique():,}")
print(f"Transactions exported: {len(df_final):,}")
print(f"Output file: {OUTPUT_FILE}")
