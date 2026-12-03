"""Load public holidays (2019-2026) untuk 6 negara teratas customer TheLook
ke BigQuery `raw.public_holidays`.

Jalankan dari root repo (venv aktif):
    python ingestion/load_holidays.py

Aman dijalankan ulang: WRITE_TRUNCATE menimpa tabel (cocok untuk sandbox yang
tabelnya expire 60 hari).
"""
from __future__ import annotations

import holidays
import pandas as pd
from google.cloud import bigquery

PROJECT_ID = "darhan-portfolio"
TABLE_ID = f"{PROJECT_ID}.raw.public_holidays"
YEARS = range(2019, 2027)  # sesuai rentang data TheLook

# Kode ISO -> nama negara persis seperti di `thelook_ecommerce.users.country`
# (6 negara ini = ~86% customer)
COUNTRIES = {
    "CN": "China",
    "US": "United States",
    "BR": "Brasil",
    "KR": "South Korea",
    "FR": "France",
    "GB": "United Kingdom",
}

SCHEMA = [
    bigquery.SchemaField("holiday_date", "DATE", mode="REQUIRED"),
    bigquery.SchemaField("country_code", "STRING", mode="REQUIRED"),
    bigquery.SchemaField("country_name", "STRING", mode="REQUIRED"),
    bigquery.SchemaField("holiday_name", "STRING"),
    bigquery.SchemaField("loaded_at", "TIMESTAMP"),
]


def build_dataframe() -> pd.DataFrame:
    """1 baris = 1 tanggal libur di 1 negara."""
    rows = []
    for code, name in COUNTRIES.items():
        calendar = holidays.country_holidays(code, years=YEARS, language="en_US")
        for holiday_date, holiday_name in sorted(calendar.items()):
            rows.append(
                {
                    "holiday_date": holiday_date,
                    "country_code": code,
                    "country_name": name,
                    "holiday_name": holiday_name,
                }
            )
    df = pd.DataFrame(rows)
    df["loaded_at"] = pd.Timestamp.now(tz="UTC")
    return df


def load_to_bigquery(df: pd.DataFrame) -> None:
    client = bigquery.Client(project=PROJECT_ID)
    job_config = bigquery.LoadJobConfig(
        schema=SCHEMA,
        write_disposition=bigquery.WriteDisposition.WRITE_TRUNCATE,
    )
    job = client.load_table_from_dataframe(df, TABLE_ID, job_config=job_config)
    job.result()  # tunggu sampai selesai
    table = client.get_table(TABLE_ID)
    print(f"OK: {table.num_rows} baris -> {TABLE_ID}")


def main() -> None:
    df = build_dataframe()
    print(df.groupby("country_code").size().to_string())
    print(f"Total: {len(df)} baris")
    load_to_bigquery(df)


if __name__ == "__main__":
    main()
