# Power BI Desktop Build Guide — Task 2: Data Visualization and Storytelling

> **Why no `.pbix` file is pre-bundled:** Power BI `.pbix` files use Microsoft's proprietary binary VertiPaq format and must be saved directly from Power BI Desktop. Everything you need to recreate and save the exact `.pbix` file in **~15 minutes** is ready in this folder!

---

## Step 1: Load & Clean the Data in Power BI Desktop
You have two options (both produce the exact same **9,993 clean rows**):

- **Option A — Reproducible Power Query Pipeline (Best for Interviews!):**
  1. Open **Power BI Desktop** → **Home** → **Transform data**.
  2. In Power Query Editor: **New Source** → **Blank Query**.
  3. Open **Advanced Editor** → paste the contents of `PowerBI/Power_Query_M_Code.m`.
  4. Update `FilePath` on line 10 to point to your `Dataset\Sample_Superstore.csv`.
  5. Rename the query to `Orders` → click **Close & Apply**.

- **Option B — Quick Load (Pre-Cleaned CSV):**
  1. **Home** → **Get data** → **Text/CSV** → select `Dataset\Sample_Superstore_Cleaned.csv`.
  2. Confirm **File Origin** = `65001: Unicode (UTF-8)` and **Delimiter** = `Comma`.
  3. Click **Transform Data**, verify `Postal Code` is **Text** (not Whole Number, so leading zeros stay intact!), rename the query to `Orders`, and click **Close & Apply**.

---

## Step 2: Apply the Executive Theme
1. In Power BI Desktop: **View** tab → click the dropdown arrow under **Themes**.
2. Choose **Browse for themes** → select `PowerBI/Superstore_Theme.json`.
3. Your canvas immediately adopts the cohesive **Navy (`#1E3A5F`), Teal (`#0D9488`), Amber (`#F59E0B`), and Alert Coral (`#DC2626`)** executive palette.

---

## Step 3: Build the Star-Schema Date Table & Measures
1. **Modeling** tab → **New table** → paste the `Date = ...` formula from `PowerBI/DAX_Measures.dax`.
2. Select the `Date` table → **Table tools** → **Mark as date table** → pick `[Date]`.
3. Click `[Month Name]` → **Column tools** → **Sort by column** → select `[Month Number]` (so months sort Jan → Dec, not alphabetically!).
4. Open **Model view** → drag `Date[Date]` onto `Orders[Order Date]` to create a **1-to-Many single-direction** relationship.
5. **Home** → **Enter data** → create a blank table named `_Measures` → click **Load**.
6. Add each KPI measure from `PowerBI/DAX_Measures.dax` into `_Measures` (`Modeling` → `New measure`).
   - Verify these exact totals on Card visuals before adding any slicers:
     - **Total Sales:** `$2,296,919.49`
     - **Total Profit:** `$286,409.08`
     - **Profit Margin %:** `12.47%`
     - **Total Orders:** `5,009`
     - **Total Quantity:** `37,871`
     - **Average Order Value:** `$458.56`

---

## Step 4: Assemble the 3-Page Interactive Report (16:9 Canvas — 1280 × 720)

### Page 1 — Executive Sales & Profit Overview
- **Top Header Band:** Title *"Superstore Sales Performance & Profitability Analysis (2017–2020)"* + dynamic subtitle card using `[Executive Subtitle]` + horizontal slicers: `Date[Year]`, `Orders[Region]`, `Orders[Category]`, `Orders[Segment]`.
- **KPI Strip (6 Card Visuals):** `Total Sales`, `Total Profit`, `Profit Margin %`, `Total Orders`, `Average Order Value`, `Loss Line Rate %`.
- **Row 1:**
  - *Left (65%):* **Line Chart** — *Monthly Sales & Profit Trend (2017–2020)* (`Date[Year-Month]` on X-axis, `[Total Sales]` & `[Total Profit]` on Y-axis).
  - *Right (35%):* **Donut Chart** — *Sales Share by Customer Segment* (`Orders[Segment]` Legend, `[Total Sales]` Values, callout showing % & value).
- **Row 2:**
  - *Left (33%):* **Clustered Bar Chart** — *Sales vs. Profit by Category* (`Orders[Category]` Y-axis, `[Total Sales]` and `[Total Profit]` X-axis).
  - *Middle (33%):* **Clustered Column Chart** — *Profit & Margin by Region* (`Orders[Region]` X-axis, `[Total Profit]` Y-axis, conditional color using `[Profit Color]`).
  - *Right (34%):* **Stacked/Horizontal Bar Chart** — *Top 10 Products by Sales* (`Orders[Product Name]` filtered Top N = 10 by `[Total Sales]`, tooltip showing `[Total Profit]` & `[Profit Margin %]`).

### Page 2 — Root-Cause Diagnostic: The Discount Profit Leak
- **Headline Insight Banner:** *"Transactions discounted 30%+ lose money 90%–100% of the time — wiping out $135,364 in profit."*
- *Left (50%):* **Combo Chart (Line and Clustered Column)** — *Profit & Loss Rate by Discount Band* (`Orders[Discount Band]` sorted by `[Discount Band Sort]`, `[Total Profit]` Column colored via `[Profit Color]`, `[Loss Line Rate %]` Line on secondary axis).
- *Right (50%):* **Clustered Bar Chart** — *Total Profit by Sub-Category* (all 17 sub-categories sorted descending by `[Total Profit]`, conditional color via `[Profit Color]`).
- *Bottom Left (50%):* **Scatter Chart** — *Sales vs. Profit by Sub-Category (Bubble Size = Avg Discount)* (`Sub-Category` Details, `[Total Sales]` X-axis, `[Total Profit]` Y-axis, `[Avg Discount %]` Size, `Category` Legend).
- *Bottom Right (50%):* **Matrix / Table** — *Top 10 Loss-Making Products* (filtered Bottom N = 10 by `[Total Profit]`) with `Sub-Category`, `Sales`, `Profit`, `Avg Discount %`.

### Page 3 — Regional Performance & Strategic Storyboard
- *Left (45%):* **Filled Map / Horizontal Bar** — *Profit by State (Top 5 vs. Bottom 5)* (`Orders[State]`, `[Total Profit]` colored with `[Profit Color]`; highlight TX, OH, PA, IL losses vs. CA, NY, WA gains).
- *Right (55%):* **Matrix Heatmap** — *Tables & Binders Profitability by Region* (`Region` Rows, `Sub-Category` Columns, `[Profit Margin %]` & `[Avg Discount %]` Values with diverging red-white-teal background scale).
- *Bottom Full Width:* **3 Action Cards (Executive Recommendations)** — (1) Cap Routine Discounts at 20%, (2) Fix Central Region & Tables/Bookcases Pricing, (3) Expand Home Office & Copier/Paper Mix.

---

## Step 5: Save & Export
1. Save as `PowerBI/Superstore_Dashboard.pbix`.
2. Export high-res screenshots to `Screenshots/` or click **File → Export → Export to PDF**!
3. Add `Superstore_Dashboard.pbix` to your GitHub repo alongside the other deliverables.
