# HarvestIQ: Data Foundation & Market Analytics

An end-to-end data ingestion, validation, audit, and market analytics platform designed to organize agricultural auction, sales, payment, and public market-price records into a reliable analytical system.

## 📌 Project Overview & Business Objectives
HarvestIQ processes monthly trade records (4,254+ records across 12 months) to answer three core commercial questions:
1. **Auction Fairness:** Comparing local auction prices against same-day public market prices (AGMARKNET) for matching grades.
2. **Working Capital & Interest Cost:** Measuring blocked capital and interest costs when farmers are paid prior to trader settlements (FIFO matching & part-payment allocation).
3. **Product Performance:** Evaluating jaggery packs and colour grades by sales volume, value, and margins.

## 🛠️ Tech Stack & Architecture
* **Ingestion:** Python, Polars / Pandas
* **Data Validation & Audit:** Pandera (SHA-256 file checksums, duplicate & anomaly detection)
* **Storage & Analytics:** Parquet, DuckDB (5-table traceable relational schema)
* **Presentation:** Streamlit (Interactive Dashboard & Reports)

## 📄 Documentation
* **[Phase 1 Design & Architecture Document](HarvestIQ_Phase1_Design_Document.pdf)** — Contains data quality audit findings, 5-table database schema, FIFO Patti-to-Sale matching rules, payment event model, and acceptance criteria.

---
*Developed by Team 14 — HarvestIQ Project Team*
