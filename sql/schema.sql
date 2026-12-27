-- HarvestIQ Phase 1 Database Schema (DuckDB Compatible)
-- Based on Phase 1 Design & Architecture Document

CREATE TABLE IF NOT EXISTS source_file_manifest (
    source_file_id BIGINT PRIMARY KEY,
    ingestion_run_id VARCHAR NOT NULL,
    source_file_name VARCHAR NOT NULL,
    file_checksum VARCHAR NOT NULL,
    run_status VARCHAR NOT NULL CHECK (run_status IN ('STARTED', 'SUCCEEDED', 'FAILED')),
    reporting_month DATE NOT NULL,
    source_row_count INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (ingestion_run_id, source_file_name),
    UNIQUE (ingestion_run_id, file_checksum)
);

CREATE TABLE IF NOT EXISTS raw_transaction (
    source_file_id BIGINT NOT NULL,
    source_record_number INTEGER NOT NULL,
    transaction_number VARCHAR,
    transaction_date VARCHAR,
    payment_date VARCHAR,
    transaction_type VARCHAR,
    party_code VARCHAR,
    farmer_name VARCHAR,
    mobile VARCHAR,
    village VARCHAR,
    market VARCHAR,
    pack VARCHAR,
    grade VARCHAR,
    unit VARCHAR,
    quantity VARCHAR,
    rate VARCHAR,
    amount VARCHAR,
    commission VARCHAR,
    hamali VARCHAR,
    remarks VARCHAR,
    PRIMARY KEY (source_file_id, source_record_number),
    FOREIGN KEY (source_file_id) REFERENCES source_file_manifest(source_file_id)
);

CREATE TABLE IF NOT EXISTS data_quality_issue (
    issue_id BIGINT PRIMARY KEY,
    source_file_id BIGINT NOT NULL,
    source_record_number INTEGER NOT NULL,
    ingestion_run_id VARCHAR NOT NULL,
    issue_code VARCHAR NOT NULL,
    severity VARCHAR NOT NULL,
    affected_column VARCHAR NOT NULL,
    resolution_status VARCHAR NOT NULL,
    observed_value TEXT,
    issue_description TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (source_file_id, source_record_number) REFERENCES raw_transaction(source_file_id, source_record_number),
    UNIQUE (ingestion_run_id, source_file_id, source_record_number, issue_code, affected_column)
);

CREATE TABLE IF NOT EXISTS row_disposition_audit (
    audit_id BIGINT PRIMARY KEY,
    source_file_id BIGINT NOT NULL,
    source_record_number INTEGER NOT NULL,
    ingestion_run_id VARCHAR NOT NULL,
    ingestion_status VARCHAR NOT NULL CHECK (ingestion_status IN ('READ', 'REJECTED')),
    final_disposition VARCHAR NOT NULL CHECK (final_disposition IN ('PENDING_REVIEW', 'LOADED', 'CORRECTED', 'SET_ASIDE')),
    reason_code VARCHAR,
    rule_version VARCHAR NOT NULL,
    processed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (source_file_id, source_record_number) REFERENCES raw_transaction(source_file_id, source_record_number),
    UNIQUE (ingestion_run_id, source_file_id, source_record_number)
);

CREATE TABLE IF NOT EXISTS record_correction (
    correction_id BIGINT PRIMARY KEY,
    source_file_id BIGINT NOT NULL,
    source_record_number INTEGER NOT NULL,
    ingestion_run_id VARCHAR NOT NULL,
    column_name VARCHAR NOT NULL,
    reason_code VARCHAR NOT NULL,
    rule_version VARCHAR NOT NULL,
    approved_by VARCHAR NOT NULL,
    original_value TEXT NOT NULL,
    corrected_value TEXT NOT NULL,
    approved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (source_file_id, source_record_number) REFERENCES raw_transaction(source_file_id, source_record_number),
    UNIQUE (ingestion_run_id, source_file_id, source_record_number, column_name)
);

-- Proposed Payment Event Model Tables (Page 8-9)
CREATE TABLE IF NOT EXISTS farmer_payment_event (
    payment_id BIGINT PRIMARY KEY,
    settlement_id VARCHAR,
    farmer_code VARCHAR NOT NULL,
    trader_code VARCHAR NOT NULL,
    paid_date DATE NOT NULL,
    amount DECIMAL(12, 2) NOT NULL CHECK (amount > 0)
);

CREATE TABLE IF NOT EXISTS trader_receipt_event (
    receipt_id BIGINT PRIMARY KEY,
    trader_code VARCHAR NOT NULL,
    settlement_id VARCHAR,
    received_date DATE NOT NULL,
    amount DECIMAL(12, 2) NOT NULL CHECK (amount > 0)
);

CREATE TABLE IF NOT EXISTS receipt_allocation (
    allocation_id BIGINT PRIMARY KEY,
    receipt_id BIGINT NOT NULL,
    payment_id BIGINT NOT NULL,
    allocated_amount DECIMAL(12, 2) NOT NULL CHECK (allocated_amount > 0),
    rule_version VARCHAR NOT NULL,
    FOREIGN KEY (receipt_id) REFERENCES trader_receipt_event(receipt_id),
    FOREIGN KEY (payment_id) REFERENCES farmer_payment_event(payment_id),
    UNIQUE (receipt_id, payment_id, rule_version)
);
