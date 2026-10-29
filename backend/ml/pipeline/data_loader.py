"""
Data loading and preprocessing module for KRISHIMENT crop market price intelligence.
Loads real historical APMC market data for Maharashtra mandis and normalizes all values.
"""

import os
import re
from typing import Dict, List, Optional, Tuple
import pandas as pd
import numpy as np

DATASET_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "dataset")

# Standard normalization for Maharashtra market names
MARKET_NORMALIZATION = {
    "PUNE(MS)": "Pune",
    "KOLHAPUR(MS)": "Kolhapur",
    "MANMAD(MS)": "Manmad",
    "AURANGABAD(MS)": "Aurangabad",
    "NIPHAD(MS)": "Niphad",
    "KALVAN(MS)": "Kalvan",
    "CHANDVAD(MS)": "Chandvad",
    "DEVALA(MS)": "Devala",
    "RAHATA(MS)": "Rahata",
    "NASIK(MS)": "Nashik",
    "SAIKHEDA(MS)": "Saikheda",
    "SATANA(MS)": "Satana",
    "SANGAMNER(MS)": "Sangamner",
    "JALGAON(MS)": "Jalgaon",
    "DHULIA(MS)": "Dhule",
    "NAMPUR(MS)": "Nampur",
    "CHAKAN(MS)": "Chakan",
    "VANI(MS)": "Vani",
    "BOMBORI(MS)": "Bombori",
    "JUNNAR(MS)": "Junnar",
    "AHMEDNAGAR(MS)": "Ahmednagar",
    "LASALGAON(MS)": "Lasalgaon",
    "PIMPALGAON(MS)": "Pimpalgaon",
    "SOLAPUR(MS)": "Solapur",
    "YEOLA(MS)": "Yeola",
}

# District mapping for Maharashtra mandis
MARKET_TO_DISTRICT = {
    "Pune": "Pune",
    "Kolhapur": "Kolhapur",
    "Manmad": "Nashik",
    "Aurangabad": "Chhatrapati Sambhajinagar",
    "Niphad": "Nashik",
    "Kalvan": "Nashik",
    "Chandvad": "Nashik",
    "Devala": "Nashik",
    "Rahata": "Ahmednagar",
    "Nashik": "Nashik",
    "Saikheda": "Nashik",
    "Satana": "Nashik",
    "Sangamner": "Ahmednagar",
    "Jalgaon": "Jalgaon",
    "Dhule": "Dhule",
    "Nampur": "Nashik",
    "Chakan": "Pune",
    "Vani": "Nashik",
    "Bombori": "Jalgaon",
    "Junnar": "Pune",
    "Ahmednagar": "Ahmednagar",
    "Lasalgaon": "Nashik",
    "Pimpalgaon": "Nashik",
    "Solapur": "Solapur",
    "Yeola": "Nashik",
    "Kopargaon": "Ahmednagar",
    "Akole": "Ahmednagar",
    "Shrirampur": "Ahmednagar",
    "Nagpur": "Nagpur",
    "Amravati": "Amravati",
}

def clean_market_name(raw_name: str) -> str:
    """Normalizes raw market names into clean title-cased names."""
    if not isinstance(raw_name, str):
        return "Unknown"
    cleaned = raw_name.strip()
    if cleaned in MARKET_NORMALIZATION:
        return MARKET_NORMALIZATION[cleaned]
    # Remove (MS) or trailing state codes
    cleaned = re.sub(r"\s*\(MS\)", "", cleaned, flags=re.IGNORECASE)
    cleaned = re.sub(r"\s*\(MH\)", "", cleaned, flags=re.IGNORECASE)
    cleaned = re.sub(r"\s*\(UP\)", "", cleaned, flags=re.IGNORECASE)
    cleaned = re.sub(r"\s*\(PB\)", "", cleaned, flags=re.IGNORECASE)
    return cleaned.title().strip()

def load_onion_daily_data() -> pd.DataFrame:
    """
    Loads daily onion market arrivals and prices from Agmarknet multi-year records.
    Filters for Maharashtra markets and returns a standardized DataFrame.
    """
    files = [
        os.path.join(DATASET_DIR, "onions_2020.csv"),
        os.path.join(DATASET_DIR, "onions_2021.csv"),
        os.path.join(DATASET_DIR, "onions_2022.csv"),
    ]
    dfs = []
    for f in files:
        if os.path.exists(f):
            try:
                temp_df = pd.read_csv(f)
                dfs.append(temp_df)
            except Exception as e:
                print(f"Warning: Failed to load {f}: {e}")

    if not dfs:
        raise FileNotFoundError(f"No onion daily dataset found in {DATASET_DIR}")

    df = pd.concat(dfs, ignore_index=True)

    # Standardize column names
    col_map = {
        "Date": "arrival_date",
        "Market": "market_raw",
        "Arrival(q)": "arrivals_qtl",
        "Price Minimum (Rs/q)": "min_price",
        "Price Maximum (Rs/q)": "max_price",
        "Modal Price (Rs/q)": "modal_price",
    }
    df = df.rename(columns=col_map)

    # Parse date (format is like 11/Jan/2021)
    df["date"] = pd.to_datetime(df["arrival_date"], format="%d/%b/%Y", errors="coerce")
    df = df.dropna(subset=["date", "modal_price"])

    # Filter for Maharashtra markets
    df["is_ms"] = df["market_raw"].astype(str).str.contains(r"\(MS\)", regex=True)
    df = df[df["is_ms"]].copy()

    df["market"] = df["market_raw"].apply(clean_market_name)
    df["commodity"] = "Onion"
    df["state"] = "Maharashtra"
    df["district"] = df["market"].map(MARKET_TO_DISTRICT).fillna("Maharashtra")

    # Numeric conversions and positive price filtering
    for col in ["min_price", "max_price", "modal_price", "arrivals_qtl"]:
        df[col] = pd.to_numeric(df[col], errors="coerce")

    # Filter out invalid or zero prices
    df = df[(df["modal_price"] > 100) & (df["modal_price"] < 25000)]
    df["min_price"] = df["min_price"].fillna(df["modal_price"] * 0.9)
    df["max_price"] = df["max_price"].fillna(df["modal_price"] * 1.1)
    df["arrivals_qtl"] = df["arrivals_qtl"].fillna(0)

    # Sort chronologically
    df = df.sort_values("date").reset_index(drop=True)
    return df[["date", "commodity", "state", "district", "market", "min_price", "max_price", "modal_price", "arrivals_qtl"]]

def load_maharashtra_monthly_data() -> pd.DataFrame:
    """
    Loads official Maharashtra CMO APMC multi-commodity dataset.
    Covers Soybean, Cotton, Wheat, Maize, Gram, Tomato, etc.
    """
    cmo_path = os.path.join(DATASET_DIR, "monthly_cmo_sample.csv")
    if not os.path.exists(cmo_path):
        raise FileNotFoundError(f"Missing {cmo_path}")

    df = pd.read_csv(cmo_path)

    # Normalize column names
    col_map = {
        "APMC": "market_raw",
        "Commodity": "commodity_raw",
        "arrivals_in_qtl": "arrivals_qtl",
        "district_name": "district",
        "state_name": "state",
    }
    df = df.rename(columns=col_map)

    # Date parsing (e.g. 2014-09 or Year/Month)
    df["date"] = pd.to_datetime(df["date"], errors="coerce")
    df = df.dropna(subset=["date", "modal_price"])

    df["market"] = df["market_raw"].apply(clean_market_name)
    df["commodity"] = df["commodity_raw"].astype(str).str.strip()

    # Standardize commodity names
    commodity_clean = {
        "Wheat(Husked)": "Wheat",
        "Sorgum(Jawar)": "Jowar",
        "Pigeon Pea (Tur)": "Tur (Arhar)",
        "Ground Nut Pods (Dry)": "Groundnut",
    }
    df["commodity"] = df["commodity"].replace(commodity_clean)

    for col in ["min_price", "max_price", "modal_price", "arrivals_qtl"]:
        df[col] = pd.to_numeric(df[col], errors="coerce")

    df = df[(df["modal_price"] > 100) & (df["modal_price"] < 35000)]
    df["state"] = "Maharashtra"

    df = df.sort_values("date").reset_index(drop=True)
    return df[["date", "commodity", "state", "district", "market", "min_price", "max_price", "modal_price", "arrivals_qtl"]]

def get_time_series_for(commodity: str, market: str) -> pd.DataFrame:
    """
    Retrieves and prepares a continuous daily time-series DataFrame for a specific
    commodity and market pair. Handles missing dates with forward fill.
    """
    if commodity.lower() == "onion":
        df = load_onion_daily_data()
    else:
        df = load_maharashtra_monthly_data()

    sub = df[(df["commodity"].str.lower() == commodity.lower()) & (df["market"].str.lower() == market.lower())].copy()
    if sub.empty:
        # Fallback to crop alone across top market if market has no data
        sub = df[df["commodity"].str.lower() == commodity.lower()].copy()

    if sub.empty:
        raise ValueError(f"No price observations found for {commodity} in {market}")

    # Deduplicate dates by taking daily mean if multiple arrivals occurred
    daily = sub.groupby("date").agg({
        "min_price": "min",
        "max_price": "max",
        "modal_price": "mean",
        "arrivals_qtl": "sum"
    }).sort_index()

    # Reindex to full continuous daily calendar
    full_idx = pd.date_range(start=daily.index.min(), end=daily.index.max(), freq="D")
    reindexed = daily.reindex(full_idx)
    reindexed["is_interpolated"] = reindexed["modal_price"].isna()
    reindexed["modal_price"] = reindexed["modal_price"].ffill().bfill()
    reindexed["min_price"] = reindexed["min_price"].ffill().bfill()
    reindexed["max_price"] = reindexed["max_price"].ffill().bfill()
    reindexed["arrivals_qtl"] = reindexed["arrivals_qtl"].fillna(0)
    reindexed.index.name = "date"

    return reindexed.reset_index()
