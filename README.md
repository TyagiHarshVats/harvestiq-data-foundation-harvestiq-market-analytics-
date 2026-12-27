# 🌾 HarvestIQ: Data Foundation & Market Analytics

**HarvestIQ** is an end-to-end data engineering, quality audit, and market analytics platform built to transform agricultural auction, sales, payment, and public market-price records into a reliable, traceable analytical system.

---

## 🎯 Business Objectives
HarvestIQ processes 12 months of agricultural trade records (**4,254+ source records**) to answer three core commercial questions:
1. **Auction Fairness:** Are local auction prices fair compared to same-day public wholesale market prices (AGMARKNET) for matching colour grades?
2. **Working Capital & Interest Cost:** How much capital remains blocked when farmers are paid before traders settle, and what interest cost does this incur (calculated at an 11% annual BRD rate)?
3. **Product & Grade Performance:** Which jaggery packs and colour grades deliver stronger sales volume, revenue, and commission margins?

---

## 🏗️ System Architecture & Tech Stack
* **Data Ingestion:** Python, Polars / Pandas (with SHA-256 file checksums for run and version tracking)
* **Validation & Audit:** Pandera (automated schema checks, duplicate detection, and anomaly flagging)
* **Storage & Data Modeling:** Parquet, DuckDB (5-table traceable relational schema + payment event model)
* **Visualization & Reporting:** Streamlit (interactive analytical dashboard and executive reports)

---

## 🗄️ Core Data Model & Business Rules
* **Traceable 5-Table Core Schema:** `source_file_manifest`, `raw_transaction`, `data_quality_issue`, `row_disposition_audit`, and `record_correction` ensure original records are never overwritten.
* **FIFO Patti-to-Sale Matching:** Matches farmer *Patti* records to trader *Sale* records using exact auction date, pack, grade, and quantity—resolving ties via First-In, First-Out (FIFO).
* **Payment Allocation & Interest:** Tracks part-payments separately and computes daily interest on blocked principal (`Principal × 11% × Days / 365`).
* **Grade Isolation:** Evaluates *Powder* grade independently without skewing benchmark comparisons across standard jaggery grades.

---

## 📂 Repository Structure
```text
├── docs/
│   └── HarvestIQ_Phase1_Design_Document.pdf   # Phase 1 Architecture, Audit Findings & Specs
├── sql/
│   └── schema.sql                             # DuckDB relational & payment event DDL schemas
├── src/
│   ├── validator.py                           # SHA-256 checksums, Pandera rules & reconciliation
│   └── matching.py                            # FIFO Patti-to-Sale matching & interest engine
├── .gitignore                                 # Excludes confidential client data & local DBs
├── requirements.txt                           # Python dependencies
└── README.md
```

---

## 📄 Documentation
* **[Phase 1 Design & Architecture Document](docs/HarvestIQ_Phase1_Design_Document.pdf)** — Detailed breakdown of the 4,254-record quality audit, database schema, matching methodology, market data specifications, and acceptance criteria.

---

## 🔒 Data Confidentiality
In strict compliance with client data governance, raw transactional datasets, farmer names, and contact numbers are excluded from this repository via `.gitignore`. All analytical outputs reference anonymized party codes.


