from datetime import date
import pandas as pd


def match_patti_to_sale_fifo(patti_df: pd.DataFrame, sale_df: pd.DataFrame) -> pd.DataFrame:
    """
    Matches each farmer's Patti record with a trader Sale record using FIFO (Page 7-8):
    1. Same auction date, pack, grade, and quantity.
    2. Oldest unmatched lot first (sorted by source_record_number).
    3. Matched lots cannot be reused.
    """
    patti_sorted = patti_df.sort_values(by=["auction_date", "source_record_number"]).copy()
    sale_sorted = sale_df.sort_values(by=["auction_date", "source_record_number"]).copy()

    used_sale_ids = set()
    matches = []

    for _, patti in patti_sorted.iterrows():
        candidates = sale_sorted[
            (~sale_sorted["source_record_number"].isin(used_sale_ids))
            & (sale_sorted["auction_date"] == patti["auction_date"])
            & (sale_sorted["pack"] == patti["pack"])
            & (sale_sorted["grade"] == patti["grade"])
            & (sale_sorted["quantity"] == patti["quantity"])
        ]

        if not candidates.empty:
            matched_sale = candidates.iloc[0]
            used_sale_ids.add(matched_sale["source_record_number"])
            matches.append(
                {
                    "patti_record": patti["source_record_number"],
                    "sale_record": matched_sale["source_record_number"],
                    "auction_date": patti["auction_date"],
                    "status": "MATCHED",
                }
            )
        else:
            matches.append(
                {
                    "patti_record": patti["source_record_number"],
                    "sale_record": None,
                    "auction_date": patti["auction_date"],
                    "status": "UNMATCHED",
                }
            )

    return pd.DataFrame(matches)


def calculate_interest_cost(
    principal: float, start_date: date, end_date: date, annual_rate: float = 0.11
) -> float:
    """
    Calculates interest cost on blocked working capital (Page 5 & 9):
    Formula: outstanding_principal * annual_rate * days / 365 (BRD rate = 11%).
    """
    days = (end_date - start_date).days
    if days <= 0 or principal <= 0:
        return 0.0
    return round(principal * annual_rate * days / 365, 2)
