# Banking Data Warehouse Simulation

A synthetic banking data warehouse portfolio project built on PostgreSQL/Supabase to demonstrate expertise in financial data modeling, star-schema architecture, transactional analytics, and daily balance snapshots.

---

## 🔒 Data Privacy & Disclaimer
This project is designed strictly for portfolio and technical demonstration purposes. To fully comply with banking data protection laws and corporate confidentiality standards, **all database schemas, table structures, and transaction records in this repository are 100% synthetically generated** and do not reflect any proprietary or real-world enterprise data.

---

## 📐 Data Architecture & Schema
The data warehouse follows a **Star-Schema** architecture consisting of dimension tables and core financial fact tables:

### Dimension Tables
* `dim_customer`: Customer demographic and segmentation data.
* `dim_customer_type`: Customer categorization (Individual, VIP, SME).
* `dim_account_type`, `dim_loan_type`, `dim_deposit_type`: Classification types for financial products.

### Fact Tables
* `fact_account`: Account master records.
* `fact_transaction`: Granular banking transaction logs.
* `fact_loan` & `fact_deposit`: Product contract details.
* `fact_loan_daily_balance`, `fact_deposit_daily_balance`, `fact_account_daily_balance`: Time-series daily balance snapshots for longitudinal financial reporting.

---

## 🚀 How to Reproduce
1. Run the DDL scripts to create the relational schema in your PostgreSQL / Supabase instance.
2. Execute the synthetic data generation script to populate dimensions, transactions, and 90-day daily balance snapshots.
