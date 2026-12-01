import pandas as pd


def clean_data(input_file, output_file):
    # 1. Load dataset
    df = pd.read_csv(input_file)

    print("Original rows:", len(df))

    # 2. Check missing values
    print("\nMissing values before cleaning:")
    print(df.isnull().sum())

    # 3. Remove exact duplicate records
    duplicates = df.duplicated().sum()
    print("\nDuplicate records:", duplicates)

    df = df.drop_duplicates()

    # 4. Fix date data type
    df["Order Date"] = pd.to_datetime(
        df["Order Date"],
        errors="coerce"
    )

    # 5. Fix numeric columns
    numeric_columns = [
        "Sales (INR)",
        "Cost (INR)",
        "Profit (INR)",
        "Delivery Days",
        "Discount % "
    ]

    for column in numeric_columns:
        if column in df.columns:
            df[column] = pd.to_numeric(
                df[column],
                errors="coerce"
            )

    # 6. Standardize Product Category
    if "Product Category" in df.columns:
        df["Product Category"] = (
            df["Product Category"]
            .str.strip()
            .str.lower()
            .str.title()
        )

    # 7. Check invalid negative Sales
    negative_sales = (df["Sales (INR)"] < 0).sum()
    print("\nNegative Sales:", negative_sales)

    # Negative Sales are not removed automatically.
    # They should be investigated first.

    # 8. Check future dates
    future_dates = (df["Order Date"] > pd.Timestamp.now()).sum()
    print("Future dates:", future_dates)

    # 9. Check missing dates
    missing_dates = df["Order Date"].isna().sum()
    print("Missing dates:", missing_dates)

    # 10. Save cleaned dataset
    df.to_csv(output_file, index=False)

    print("\nCleaned rows:", len(df))
    print("Cleaned dataset saved to:", output_file)

    return df


# Run the cleaning function
if __name__ == "__main__":
    clean_data(
        "india_sales_data.csv",
        "cleaned_sales_data.csv"
    )