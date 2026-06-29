# AXA_PNC_UNDERWRITING_AUDIT_QUERIES.SQL
Production-level SQL portfolio auditing Property &amp; Casualty (P&amp;C) insurance underwriting metrics, agent performance, financial leakages, and high-risk claim trends using PostgreSQL.

# AXA Property & Casualty (P&C) Insurance Portfolio Audit & Underwriting Analytics

## 📋 Project Overview
This production-level SQL project performs a comprehensive programmatic audit of AXA's Property & Casualty (P&C) insurance portfolio using **PostgreSQL**. The core objective is to evaluate underwriting margins, detect systemic data discrepancies, optimize risk-adjusted pricing frameworks, identify high-risk distribution channels, and flag potentially fraudulent or volatile claim clusters.

---

## 📈 All-Round Business Impact & Value (For Executive & Non-Technical Leaders)
If you are a Business Manager or Executive, here is the all-round value this data project delivers to the company's bottom line without going into technical jargon:

* **Plugging Cash Leakage & Protecting Profits:** The project directly identifies underperforming agents and brokers whose customer portfolios are costing the company more in claim payouts than the premium revenue they bring in. Flagging these zones allows management to freeze losses instantly.
* **Environmental & Catastrophe Risk Control:** By cross-referencing properties sitting in active hazard areas (like heavy Flood and Earthquake zones), this analysis ensures our pricing matches the actual real-world risk. This safeguards the company's core financial reserves from hitting a crisis during major natural disasters.
* **Smart Customer Profiling:** It segments the entire customer base using clear wealth and financial credit scores. This tells our sales and marketing teams exactly where our most secure, low-risk, and highly profitable clients are for future campaigns.
* **Predictable Revenue Forecasting:** By measuring dynamic revenue shifts and sales growth metrics month-over-month, this system provides upper management with a clear, predictable map of future corporate cash flows and liquidity needs.

---

## 🧠 Strategic Operational Takeaways
By executing advanced analytical architectures across multi-table transactional layers, this project delivers high-impact commercial outcomes:
* **Risk & Pricing Alignment:** Evaluated whether policyholders in catastrophic geographies match correct risk-adjusted baseline criteria.
* **Agency Performance Optimization:** Isolated high-risk brokers/agents driving claims loss ratios beyond the critical corporate thresholds.
* **Macro-Credit Concentration Management:** Segmented active policy distribution across client credit score matrices to analyze subprime exposure.
* **Revenue Trend Analytics:** Modeled month-over-month (MoW) gross premium sales variations to anticipate operational cash health.

---

## 📊 Data Architecture & Schema Structure
The analytical engine joins and aggregates structured relational data across five primary dimensions:
1. `AXA_CUSTOMERS`: Master ledger tracking age, annual income, credit history, and demographics.
2. `AXA_POLICY_SALES`: Transactional layer recording premium volumes, risk factors, bound dates, and policy status.
3. `AXA_PROPERTIES_DETAILS`: Geographic and structural asset metrics tracking environmental risk zones.
4. `AXA_AGENT_DETAILS`: Distribution roster mapping agent names, office regions, and professional experience levels.
5. `AXA_CLAIM_TABLE`: Claims operational log registering claim statuses, causes, fraud flags, and payout metrics.

> ⚠️ **Note on Dataset:** The underlying dataset consists of simulated insurance variables designed to reflect complex real-world database topologies. Due to intentional catastrophic loss simulations embedded in the dummy architecture, certain localized loss ratios naturally scale past standard operational limits (e.g., >1000%), providing a robust test for automated risk-flagging queries.

---

## 🛠️ Technical Stack & Key SQL Competencies
* **Dialect:** PostgreSQL (pgAdmin)
* **Advanced Aggregations:** Complex conditional routing (`CASE WHEN`), boundary protections (`>=`), and multi-layer filtering via `HAVING`.
* **Subqueries & Modularity:** Common Table Expressions (CTEs) for virtual data isolation, nesting, and modular optimization metrics.
* **Relational Engineering:** Deep multi-table joining structures (`INNER JOIN`, `LEFT JOIN`) managing zero-hit/orphan records.
* **Window Architectures:** Temporal lag offsets (`LAG()`), partition ranking (`DENSE_RANK()`), and dynamic statistical row numbers (`ROW_NUMBER()`).

---

## 📂 File Directory Structure
* `README.md` -> Full business objective summary, strategic project blueprint, and operational metrics.
* `axa_underwriting_audit_queries.sql` -> Complete production-ready optimized SQL analytical codebase script.

---
*Developed by Moawiz Rahman — Data Analyst & Insurance Analytics Specialist.*
