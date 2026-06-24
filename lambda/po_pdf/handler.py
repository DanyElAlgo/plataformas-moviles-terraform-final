"""
Pilar 4 — event-driven PO report generator.

Triggered by EventBridge when Purchases.API emits `PurchaseOrderConfirmed`.
Renders a PDF for the confirmed purchase order and stores it in S3. This runs
off the API's critical path, so a slow/failed render never blocks a confirmation.
"""

import datetime as dt
import os

import boto3
from fpdf import FPDF

s3 = boto3.client("s3")
BUCKET = os.environ["REPORTS_BUCKET"]


def _detail(event):
    # EventBridge wraps our payload under "detail"; allow a bare payload for tests.
    return event.get("detail", event) if isinstance(event, dict) else {}


def lambda_handler(event, context):
    d = _detail(event)
    company = d.get("companyCen", "UNKNOWN")
    order = d.get("orderCen", "UNKNOWN")
    items = d.get("items") or []

    pdf = FPDF()
    pdf.add_page()

    pdf.set_font("Helvetica", "B", 16)
    pdf.cell(0, 10, "Orden de Compra")
    pdf.ln(12)

    pdf.set_font("Helvetica", size=11)
    for label, value in [
        ("Orden", order),
        ("Empresa", company),
        ("Proveedor", d.get("supplierCen") or "-"),
        ("Almacen", d.get("warehouseCen") or "-"),
        ("Confirmada", d.get("confirmedAt") or "-"),
        ("Generado", dt.datetime.utcnow().isoformat() + "Z"),
    ]:
        pdf.cell(0, 8, f"{label}: {value}")
        pdf.ln(8)
    pdf.ln(4)

    # Items table
    pdf.set_font("Helvetica", "B", 11)
    pdf.cell(60, 8, "Producto (CEN)", border=1)
    pdf.cell(80, 8, "Nombre", border=1)
    pdf.cell(30, 8, "Cantidad", border=1)
    pdf.ln(8)

    pdf.set_font("Helvetica", size=11)
    for it in items:
        pdf.cell(60, 8, str(it.get("productCen", "")), border=1)
        pdf.cell(80, 8, str(it.get("productName") or ""), border=1)
        pdf.cell(30, 8, str(it.get("quantity", "")), border=1)
        pdf.ln(8)

    body = bytes(pdf.output())
    key = f"companies/{company}/orders/{order}.pdf"
    s3.put_object(Bucket=BUCKET, Key=key, Body=body, ContentType="application/pdf")

    print(f"Wrote s3://{BUCKET}/{key} ({len(body)} bytes)")
    return {"bucket": BUCKET, "key": key}
