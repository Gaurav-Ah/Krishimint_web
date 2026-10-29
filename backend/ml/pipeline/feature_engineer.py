"""
Feature engineering module for time-series crop price forecasting.
Generates temporal lags, rolling momentum, cyclic seasonal calendar features,
and multi-horizon prediction targets without future data leakage.
"""

from typing import List, Tuple
import pandas as pd
import numpy as np

FEATURE_COLS = [
    "modal_price_lag_1",
    "modal_price_lag_2",
    "modal_price_lag_3",
    "modal_price_lag_7",
    "modal_price_lag_14",
    "modal_price_lag_21",
    "modal_price_lag_30",
    "rolling_mean_7",
    "rolling_std_7",
    "rolling_mean_14",
    "rolling_mean_30",
    "rolling_min_30",
    "rolling_max_30",
    "pct_change_7",
    "pct_change_14",
    "day_of_week",
    "day_of_year_sin",
    "day_of_year_cos",
    "month",
    "arrivals_lag_1",
    "rolling_arrivals_7",
]

def generate_features(df: pd.DataFrame, horizon: int = 7) -> Tuple[pd.DataFrame, pd.Series, pd.DataFrame]:
    """
    Given a daily time-series DataFrame with 'date', 'modal_price', and 'arrivals_qtl',
    computes strictly past-looking features and shifts target by `horizon` days.
    
    Returns:
        X: Feature DataFrame
        y: Target series (modal_price at t + horizon)
        full_df: Complete DataFrame with dates for chronological splitting
    """
    df = df.copy().sort_values("date").reset_index(drop=True)

    # 1. Past Lags (strictly t - k)
    for lag in [1, 2, 3, 7, 14, 21, 30]:
        df[f"modal_price_lag_{lag}"] = df["modal_price"].shift(lag)

    # 2. Rolling statistics (computed strictly up to t-1 to avoid current-day leakage)
    shifted_price = df["modal_price"].shift(1)
    df["rolling_mean_7"] = shifted_price.rolling(window=7, min_periods=3).mean()
    df["rolling_std_7"] = shifted_price.rolling(window=7, min_periods=3).std().fillna(0)
    df["rolling_mean_14"] = shifted_price.rolling(window=14, min_periods=5).mean()
    df["rolling_mean_30"] = shifted_price.rolling(window=30, min_periods=10).mean()
    df["rolling_min_30"] = shifted_price.rolling(window=30, min_periods=10).min()
    df["rolling_max_30"] = shifted_price.rolling(window=30, min_periods=10).max()

    # 3. Momentum & Return rates
    df["pct_change_7"] = (df["modal_price_lag_1"] - df["modal_price_lag_7"]) / (df["modal_price_lag_7"] + 1e-5)
    df["pct_change_14"] = (df["modal_price_lag_1"] - df["modal_price_lag_14"]) / (df["modal_price_lag_14"] + 1e-5)

    # 4. Arrivals past features
    df["arrivals_lag_1"] = df["arrivals_qtl"].shift(1).fillna(0)
    df["rolling_arrivals_7"] = df["arrivals_qtl"].shift(1).rolling(window=7, min_periods=1).mean().fillna(0)

    # 5. Cyclic Calendar & Seasonality
    dates = pd.to_datetime(df["date"])
    df["day_of_week"] = dates.dt.dayofweek
    day_of_year = dates.dt.dayofyear
    df["day_of_year_sin"] = np.sin(2 * np.pi * day_of_year / 365.25)
    df["day_of_year_cos"] = np.cos(2 * np.pi * day_of_year / 365.25)
    df["month"] = dates.dt.month

    # 6. Target variable: Price at t + horizon
    df["target"] = df["modal_price"].shift(-horizon)

    # Clean rows with NaN (due to lags and forward horizon shift)
    clean_df = df.dropna(subset=FEATURE_COLS + ["target"]).reset_index(drop=True)
    X = clean_df[FEATURE_COLS]
    y = clean_df["target"]

    return X, y, clean_df

def extract_latest_features(df: pd.DataFrame) -> pd.DataFrame:
    """
    Extracts the single feature row for inference at the latest observed date.
    Used for making real-time forward predictions.
    """
    df = df.copy().sort_values("date").reset_index(drop=True)
    n = len(df)
    if n < 31:
        raise ValueError("At least 31 historical daily observations required for feature extraction.")

    latest_date = pd.to_datetime(df["date"].iloc[-1])
    
    # Compute lags relative to latest row
    row = {}
    for lag in [1, 2, 3, 7, 14, 21, 30]:
        row[f"modal_price_lag_{lag}"] = df["modal_price"].iloc[-lag]

    recent_30 = df["modal_price"].iloc[-30:]
    row["rolling_mean_7"] = df["modal_price"].iloc[-7:].mean()
    row["rolling_std_7"] = df["modal_price"].iloc[-7:].std() or 0.0
    row["rolling_mean_14"] = df["modal_price"].iloc[-14:].mean()
    row["rolling_mean_30"] = recent_30.mean()
    row["rolling_min_30"] = recent_30.min()
    row["rolling_max_30"] = recent_30.max()

    row["pct_change_7"] = (row["modal_price_lag_1"] - row["modal_price_lag_7"]) / (row["modal_price_lag_7"] + 1e-5)
    row["pct_change_14"] = (row["modal_price_lag_1"] - row["modal_price_lag_14"]) / (row["modal_price_lag_14"] + 1e-5)

    row["arrivals_lag_1"] = df["arrivals_qtl"].iloc[-1]
    row["rolling_arrivals_7"] = df["arrivals_qtl"].iloc[-7:].mean()

    row["day_of_week"] = latest_date.dayofweek
    day_of_year = latest_date.dayofyear
    row["day_of_year_sin"] = np.sin(2 * np.pi * day_of_year / 365.25)
    row["day_of_year_cos"] = np.cos(2 * np.pi * day_of_year / 365.25)
    row["month"] = latest_date.month

    return pd.DataFrame([row])[FEATURE_COLS]
