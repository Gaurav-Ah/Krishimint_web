import os
import requests
from datetime import datetime
from django.core.management.base import BaseCommand
from django.conf import settings
from django.db import transaction

from market.models import MandiPriceRecord
from ml.pipeline.data_loader import load_onion_daily_data, load_maharashtra_monthly_data


class Command(BaseCommand):
    help = "Ingest real historical and live APMC mandi prices for Maharashtra crops with duplicate protection."

    def add_arguments(self, parser):
        parser.add_argument(
            "--sync-live",
            action="store_true",
            help="Attempt live sync from official data.gov.in AGMARKNET API (requires AGMARKNET_API_KEY).",
        )
        parser.add_argument(
            "--limit",
            type=int,
            default=5000,
            help="Limit number of historical rows to ingest per source.",
        )

    def handle(self, *args, **options):
        self.stdout.write(self.style.NOTICE("Starting Mandi Price Data Ingestion..."))

        total_inserted = 0

        # 1. Ingest Daily Onion Dataset (Maharashtra Mandis)
        try:
            self.stdout.write("Loading daily Onion APMC records...")
            onion_df = load_onion_daily_data()
            records_to_create = []

            for _, row in onion_df.iterrows():
                records_to_create.append(
                    MandiPriceRecord(
                        commodity="Onion",
                        state="Maharashtra",
                        district=row["district"],
                        market=row["market"],
                        arrival_date=row["date"].date(),
                        min_price=round(float(row["min_price"]), 2),
                        max_price=round(float(row["max_price"]), 2),
                        modal_price=round(float(row["modal_price"]), 2),
                        arrivals_qtl=round(float(row["arrivals_qtl"]), 2),
                        data_source="AGMARKNET Historical Records",
                        is_live=False,
                    )
                )

            with transaction.atomic():
                created = MandiPriceRecord.objects.bulk_create(
                    records_to_create,
                    ignore_conflicts=True,
                    batch_size=1000,
                )
                self.stdout.write(self.style.SUCCESS(f"Processed {len(records_to_create)} Onion records."))
                total_inserted += len(records_to_create)
        except Exception as e:
            self.stdout.write(self.style.ERROR(f"Error ingesting Onion records: {e}"))

        # 2. Ingest Maharashtra APMC Multi-commodity Dataset
        try:
            self.stdout.write("Loading Maharashtra APMC multi-crop records (Soybean, Wheat, Tomato, Cotton, Maize, Gram)...")
            cmo_df = load_maharashtra_monthly_data()
            limit = options["limit"]
            cmo_sub = cmo_df.head(limit)
            records_to_create = []

            for _, row in cmo_sub.iterrows():
                records_to_create.append(
                    MandiPriceRecord(
                        commodity=row["commodity"],
                        state="Maharashtra",
                        district=row["district"],
                        market=row["market"],
                        arrival_date=row["date"].date(),
                        min_price=round(float(row["min_price"]), 2),
                        max_price=round(float(row["max_price"]), 2),
                        modal_price=round(float(row["modal_price"]), 2),
                        arrivals_qtl=round(float(row["arrivals_qtl"]), 2),
                        data_source="Maharashtra Agri Dept CMO Mandi Bulletin",
                        is_live=False,
                    )
                )

            with transaction.atomic():
                created = MandiPriceRecord.objects.bulk_create(
                    records_to_create,
                    ignore_conflicts=True,
                    batch_size=1000,
                )
                self.stdout.write(self.style.SUCCESS(f"Processed {len(records_to_create)} multi-crop records."))
                total_inserted += len(records_to_create)
        except Exception as e:
            self.stdout.write(self.style.ERROR(f"Error ingesting multi-crop records: {e}"))

        # 3. Live AGMARKNET API Sync (if requested and API key configured)
        if options.get("sync_live"):
            api_key = getattr(settings, "AGMARKNET_API_KEY", os.getenv("AGMARKNET_API_KEY"))
            if not api_key:
                self.stdout.write(
                    self.style.WARNING(
                        "AGMARKNET_API_KEY not found in settings or environment. "
                        "To enable live daily ingestion, register on data.gov.in and add AGMARKNET_API_KEY=<key> to backend/.env."
                    )
                )
            else:
                self.stdout.write("Querying data.gov.in AGMARKNET API for today's market arrivals...")
                api_url = (
                    f"https://api.data.gov.in/resource/9ef84268-d588-465a-a308-a864a43d0070"
                    f"?api-key={api_key}&format=json&filters[state]=Maharashtra&limit=200"
                )
                try:
                    resp = requests.get(api_url, timeout=15)
                    if resp.status_code == 200:
                        records = resp.json().get("records", [])
                        live_records = []
                        for rec in records:
                            arrival_dt = datetime.strptime(rec.get("arrival_date"), "%d/%m/%Y").date()
                            live_records.append(
                                MandiPriceRecord(
                                    commodity=rec.get("commodity", "").strip().title(),
                                    state="Maharashtra",
                                    district=rec.get("district", "").strip().title(),
                                    market=rec.get("market", "").strip().title(),
                                    variety=rec.get("variety", "Local"),
                                    arrival_date=arrival_dt,
                                    min_price=float(rec.get("min_price", 0)),
                                    max_price=float(rec.get("max_price", 0)),
                                    modal_price=float(rec.get("modal_price", 0)),
                                    arrivals_qtl=float(rec.get("arrivals_qtl", 0)),
                                    data_source="data.gov.in Agmarknet API",
                                    is_live=True,
                                )
                            )
                        MandiPriceRecord.objects.bulk_create(live_records, ignore_conflicts=True)
                        self.stdout.write(self.style.SUCCESS(f"Successfully ingested {len(live_records)} live records."))
                    else:
                        self.stdout.write(self.style.WARNING(f"Live API returned status {resp.status_code}: {resp.text[:150]}"))
                except Exception as e:
                    self.stdout.write(self.style.ERROR(f"Live API ingestion failed: {e}"))

        total_in_db = MandiPriceRecord.objects.count()
        self.stdout.write(self.style.SUCCESS(f"\nIngestion Complete. Total MandiPriceRecord rows in DB: {total_in_db}"))
