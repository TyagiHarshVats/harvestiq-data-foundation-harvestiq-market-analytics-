import hashlib
import pandas as pd
import pandera as pa
from pandera import Column, Check


def compute_sha256(file_path: str) -> str:
    """Computes SHA-256 checksum for source file identity tracking."""
    sha256_hash = hashlib.sha256()
    with open(file_path, "rb") as f:
        for byte_block in iter(lambda: f.read(4096), b""):
            sha256_hash.update(byte_block)
    return sha256_hash.hexdigest()


# Pandera Validation Schema (Page 7 Specifications)
transaction_schema = pa.DataFrameSchema(
    {
        "transaction_date": Column(
            pa.DateTime,
            nullable=False,
            coerce=True,
            description="Transaction date must be valid and non-blank",
        ),
        "quantity": Column(
            float,
            checks=Check.gt(0),
            nullable=False,
            coerce=True,
            description="Quantity must be numeric and greater than zero",
        ),
        "rate": Column(
            float,
            checks=Check.gt(0),
            nullable=False,
            coerce=True,
            description="Rate must be numeric and greater than zero",
        ),
        "amount": Column(
            float,
            checks=Check.gt(0),
            nullable=False,
            coerce=True,
            description="Amount must be numeric and greater than zero",
        ),
    },
    strict=False,
)


def calculate_provisional_amount(quantity: float, rate: float, unit: str) -> float:
    """
    Provisional reconciliation rule (Page 4):
    - A Box is treated as 30 kg (0.3 quintals).
    - Rate below 200 is treated as per-kg and converted to per-quintal (rate * 100).
    """
    effective_rate = rate * 100 if rate < 200 else rate
    weight_in_quintals = (quantity * 30 / 100) if unit.lower() == "box" else (quantity / 100)
    return round(weight_in_quintals * effective_rate, 2)
