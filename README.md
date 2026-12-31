# Task 2: Data Visualization and Storytelling — Superstore Sales Analysis

A portfolio-grade Data Visualization and Storytelling project completed for the **DataX Labs — Data Analyst Internship (Task 2)**.

This project transforms **9,993 cleaned US retail transactions (Jan 2017 – Dec 2020)** from the public *Sample Superstore* dataset into an interactive multi-page dashboard, verified DAX & Power Query M pipeline, publication-ready screenshots, and an executive PDF visual report.

---

## Business Problem

Strong top-line sales growth can hide severe profitability leaks. Leadership needed clear answers to four questions:
1. How are sales, profit, and order volume trending over time and across seasons?
2. Which product categories, sub-categories, and items generate profit vs. silently lose money?
3. How do discounting practices affect profit margins and loss frequency?
4. Which regions, states, and customer segments offer the biggest opportunities to recover margin?

---

## Repository Structure

```text
Data Visualization and Storytelling/
├── Dataset/
│   ├── Sample_Superstore.csv                # Raw source dataset (9,994 rows, cp1252, DD/MM/YYYY)
│   └── Sample_Superstore_Cleaned.csv        # Cleaned dataset (9,993 rows, UTF-8, ISO dates)
├── PowerBI/
│   ├── Power_Query_M_Code.m                 # Reproducible Power Query cleaning script
│   ├── DAX_Measures.dax                     # Star-schema Date table & verified KPI measures
│   ├── Superstore_Theme.json                # Custom Power BI executive theme
│   └── Dashboard_Build_Guide.md             # Click-by-click guide to save .pbix in Power BI Desktop
├── Dashboard/
│   └── index.html                           # Self-contained offline interactive 3-page dashboard
├── Screenshots/
│   ├── 01_Dashboard_Executive_Overview.png  # Page 1: KPIs, Trends, Segment, Category, Region, Top Products
│   ├── 02_Dashboard_Discount_Leak_Diagnostic.png # Page 2: Discount Leak, Sub-Categories, Scatter, Losses
│   ├── 03_Dashboard_Regional_Storyboard.png # Page 3: States, Margin Heatmap, Strategic Action Plan
│   └── chart_*.png                          # Individual report-ready charts (12 visuals)
├── Report/
│   └── Task_2_Visual_Report.pdf             # 11-page executive visual report + interview appendix
├── Scripts/
│   ├── audit_data.py / audit_part2.py       # Forensic data quality audit scripts
│   ├── clean_and_analyze.py                 # Cleaning pipeline + single-source-of-truth JSON export
│   ├── analysis_results.json                # All verified KPIs & aggregations
│   ├── generate_visuals.py                  # High-DPI chart & dashboard screenshot generator
│   ├── build_interactive_dashboard.py       # Generates offline Dashboard/index.html
│   └── build_pdf_report.py                  # Generates Report/Task_2_Visual_Report.pdf (ReportLab)
└── README.md
```

---

## Dataset & Cleaning Summary

- **Source:** Public *Sample Superstore* CSV (`Sample_Superstore.csv`, 9,994 raw rows × 21 columns, 2017–2020, US retail).
- **Grain:** One product line item per customer order (9,993 cleaned rows across **5,009 unique orders**).
- **Key data-quality fixes (100% documented, zero silent changes):**
  - Decoded explicitly using **Windows-1252 (`cp1252`)** (fixing non-UTF-8 characters and accented customer names).
  - Parsed `Order Date` and `Ship Date` explicitly as **`DD/MM/YYYY`** (`en-GB` locale) to prevent silent day/month swaps.
  - Removed **1 exact business-key duplicate** (`Row ID 3407`: `US-2017-150119`, `FUR-CH-10002965`, Sales `$281.37`, Profit `-$12.06`); intentionally retained 7 legitimate split-line pairs with different quantities/sales.
  - Restored leading zeros on **438 short Postal Codes** (CT, ME, MA, NH, NJ, RI) by storing as 5-character text.
  - Kept **11 missing Postal Codes** (all `Burlington, Vermont`) blank rather than fabricating a ZIP code (Burlington spans multiple ZIPs).
  - Normalized **225 rows** containing non-breaking spaces (`\xa0`) and **32 rows** with double spaces.
  - Documented catalog quirk: **32 `Product ID`s** map to multiple `Product Name`s, so product-level rollups group by `Product Name`.

---

## Verified Key KPIs (2017–2020)

| KPI | Verified Value | Context |
| :--- | ---: | :--- |
| **Total Sales** | **$2,296,919.49** | +51.5% growth from 2017 ($484K) to 2020 ($733K) |
| **Total Profit** | **$286,409.08** | +88.6% growth from 2017 ($49.6K) to 2020 ($93.4K) |
| **Profit Margin %** | **12.47%** | Jumps to **29.51%** on 0%-discount orders |
| **Total Orders** | **5,009** | **37,871** total units sold |
| **Average Order Value (AOV)** | **$458.56** | **$57.18** average profit per order |
| **Customers** | **793** | **98.49%** repeat customer rate (781 repeat buyers) |
| **Loss-Making Lines** | **1,870 (18.71%)** | **-$156,119.23** gross losses (35.3% of positive profit) |
| **Avg. Discount / Ship Days** | **15.62% / 3.96 days** | Discount vs. Margin correlation: **r = -0.864** |

---

## Dashboard Preview

### Page 1 — Executive Sales & Profit Overview
![Executive Overview](Screenshots/01_Dashboard_Executive_Overview.png)

### Page 2 — Root-Cause Diagnostic: Where Is Profit Leaking?
![Discount Leak Diagnostic](Screenshots/02_Dashboard_Discount_Leak_Diagnostic.png)

### Page 3 — Regional Storyboard & Strategic Recommendations
![Regional Storyboard](Screenshots/03_Dashboard_Regional_Storyboard.png)

---

## Key Business Insights

1. **Discounting above 20% destroys profitability (`r = -0.864`):** Full-price orders (0% discount, 4,798 lines) achieved **0% losses** and **$320,988 profit (29.5% margin)**. By contrast, orders discounted **30%–40%** lose money **90.2%** of the time, and **45%–80%** lose money **100%** of the time — erasing **-$135,364** across 1,392 lines.
2. **The Category Paradox:** Sales are evenly split across Technology (36.4%), Furniture (32.3%), and Office Supplies (31.3%), yet **Furniture yields only $18,463 profit (2.49% margin)**. Technology and Office Supplies deliver **93.55%** of total profit.
3. **Sub-Category Winners vs. Losers:** **Copiers** ($55.6K, 37.2% margin) and **Paper** ($34.1K, 43.4%) have zero loss lines, while **Tables** (-$17.7K), **Bookcases** (-$3.5K), and **Supplies** (-$1.2K) post net losses.
4. **Regional Imbalance:** **Central** sells **28% more** than South ($501K vs. $392K) yet earns **$7K less profit** ($39.7K vs. $46.7K), driven by a **24.0% average discount** (more than double West's 10.9%). Four states — **Texas (-$25.7K), Ohio (-$17.0K), Pennsylvania (-$15.6K), and Illinois (-$12.6K)** — account for **-$70.9K** in combined net losses.
5. **Strong Q4 Seasonality:** Demand peaks sharply every September, November, and December (peak month: **Nov 2020 at $118,448**). Only **2 of 48 months** posted net losses (worst: **Jan 2018 at -$3,281**).
6. **Segment Mix:** **Consumer** drives 50.6% of sales (11.55% margin, $449 AOV), while **Home Office** (18.7% share) delivers the highest margin (**14.05%**) and highest AOV (**$472.36**).

---

## Actionable Recommendations

1. **Enforce a 20% Discount Guardrail:** Require manager sign-off for any discount above 20% and shift sales compensation toward gross profit rather than raw revenue — prioritizing TX, OH, PA, and IL.
2. **Reprice Chronically Unprofitable Sub-Categories:** Audit supplier costs, shipping fees, and promo eligibility on Tables, Bookcases, Supplies, and high-ticket loss leaders like *Cubify CubeX 3D Printers*; bundle Tables with profitable Chairs/Accessories.
3. **Expand High-Margin Mix & Home Office Share:** Focus campaigns on zero-loss profit stars (Copiers, Paper, Envelopes, Labels) and high-margin Home Office accounts rather than broad discounting.

---

## How to View & Use This Project

- **Visual Report (PDF):** Open `Report/Task_2_Visual_Report.pdf` directly (11 pages, includes answers to all 7 internship interview questions).
- **Interactive Dashboard (No Software Required):** Double-click `Dashboard/index.html` to explore live filters (**Year, Region, Category, Segment**), hover tooltips, and all 3 storyboard tabs offline.
- **Power BI Desktop (`.pbix` Setup):** Follow `PowerBI/Dashboard_Build_Guide.md` using `Power_Query_M_Code.m`, `DAX_Measures.dax`, and `Superstore_Theme.json` to save your own native `.pbix` file in Power BI Desktop. *(Note: No pre-saved `.pbix` binary is committed here because Power BI `.pbix` files must be saved from Power BI Desktop.)*
- **Reproduce All Analysis & Visuals:** Run in order:
  ```powershell
  python Scripts/clean_and_analyze.py
  python Scripts/generate_visuals.py
  python Scripts/build_interactive_dashboard.py
  python Scripts/build_pdf_report.py
  ```

---

## Tools & Technologies (100% Free)

- **Power BI Desktop** (Power Query M, DAX, JSON Theme)
- **Python 3** (`pandas`, `numpy`, `matplotlib`, `reportlab`, `pillow`)
- **Interactive Web Dashboard** (HTML5, CSS3, inline SVG, vanilla JavaScript — zero external CDNs)
- **Git & GitHub**
