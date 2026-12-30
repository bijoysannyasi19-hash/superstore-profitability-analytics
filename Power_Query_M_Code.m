// =============================================================================
// Power Query M Script: Sample Superstore Data Cleaning Pipeline
// File Source: Dataset/Sample_Superstore.csv (9,994 raw rows -> 9,993 clean rows)
// How to use:
//   1. In Power BI Desktop: Home -> Transform Data -> New Source -> Blank Query
//   2. Home -> Advanced Editor -> Paste this script -> Update FilePath below
//   3. Rename the query to "Orders" -> Close & Apply
// =============================================================================

let
    // 1. Update this path to match your local computer
    FilePath = "C:\Users\sanny\Desktop\Data Visualization and Storytelling\Dataset\Sample_Superstore.csv",

    // 2. Import CSV with explicit Windows-1252 encoding (fixes accented names & non-breaking spaces)
    Source = Csv.Document(
        File.Contents(FilePath),
        [Delimiter = ",", Columns = 21, Encoding = 1252, QuoteStyle = QuoteStyle.None]
    ),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),

    // 3. Preserve Postal Code as TEXT BEFORE numeric parsing so leading zeros (e.g. 05401) are never lost
    //    Parse Order Date & Ship Date explicitly using "en-GB" locale because raw dates are DD/MM/YYYY
    TypedColumns = Table.TransformColumnTypes(
        PromotedHeaders,
        {
            {"Row ID", Int64.Type},
            {"Order ID", type text},
            {"Ship Mode", type text},
            {"Customer ID", type text},
            {"Customer Name", type text},
            {"Segment", type text},
            {"Country/Region", type text},
            {"City", type text},
            {"State", type text},
            {"Postal Code", type text},
            {"Region", type text},
            {"Product ID", type text},
            {"Category", type text},
            {"Sub-Category", type text},
            {"Product Name", type text},
            {"Sales", type number},
            {"Quantity", Int64.Type},
            {"Discount", type number},
            {"Profit", type number}
        },
        "en-US"
    ),
    ParsedDates = Table.TransformColumnTypes(
        TypedColumns,
        {
            {"Order Date", type date},
            {"Ship Date", type date}
        },
        "en-GB"
    ),

    // 4. Clean text columns: replace non-breaking spaces (Char 160), collapse double spaces, trim
    CleanText = (val as nullable text) as nullable text =>
        if val = null then null
        else
            let
                NoNbsp = Text.Replace(val, Character.FromNumber(160), " "),
                Trimmed = Text.Trim(NoNbsp),
                Collapsed = Text.Combine(List.Select(Text.Split(Trimmed, " "), each _ <> ""), " ")
            in
                Collapsed,

    TextCleaned = Table.TransformColumns(
        ParsedDates,
        {
            {"Order ID", CleanText, type text},
            {"Ship Mode", CleanText, type text},
            {"Customer ID", CleanText, type text},
            {"Customer Name", CleanText, type text},
            {"Segment", CleanText, type text},
            {"Country/Region", CleanText, type text},
            {"City", CleanText, type text},
            {"State", CleanText, type text},
            {"Region", CleanText, type text},
            {"Product ID", CleanText, type text},
            {"Category", CleanText, type text},
            {"Sub-Category", CleanText, type text},
            {"Product Name", CleanText, type text}
        }
    ),

    // 5. Pad short Postal Codes to 5 characters (438 rows in CT, ME, MA, NH, NJ, RI);
    //    leave the 11 missing Burlington, VT values as null (not fabricated)
    FixedPostalCode = Table.TransformColumns(
        TextCleaned,
        {
            {
                "Postal Code",
                each if _ = null or Text.Trim(_) = "" then null else Text.PadStart(Text.Trim(_), 5, "0"),
                type text
            }
        }
    ),

    // 6. Remove exact business-key duplicates (ignoring Row ID)
    //    Removes 1 duplicate: Row ID 3407 (US-2017-150119, FUR-CH-10002965, Sales 281.372, Profit -12.0588)
    //    Preserves 7 other (Order ID, Product ID) pairs that have DIFFERENT quantities/sales
    BusinessColumns = List.RemoveItems(Table.ColumnNames(FixedPostalCode), {"Row ID"}),
    Deduplicated = Table.Distinct(FixedPostalCode, BusinessColumns),

    // 7. Add derived analytical columns
    AddedShipDays = Table.AddColumn(
        Deduplicated,
        "Ship Days",
        each Duration.Days([Ship Date] - [Order Date]),
        Int64.Type
    ),
    AddedDiscountBand = Table.AddColumn(
        AddedShipDays,
        "Discount Band",
        each
            if [Discount] = 0 then "0% (No Discount)"
            else if [Discount] <= 0.15 then "10%–15%"
            else if [Discount] = 0.20 then "20%"
            else if [Discount] <= 0.40 then "30%–40%"
            else "45%–80%",
        type text
    ),
    AddedDiscountBandSort = Table.AddColumn(
        AddedDiscountBand,
        "Discount Band Sort",
        each
            if [Discount] = 0 then 1
            else if [Discount] <= 0.15 then 2
            else if [Discount] = 0.20 then 3
            else if [Discount] <= 0.40 then 4
            else 5,
        Int64.Type
    ),
    AddedIsLoss = Table.AddColumn(
        AddedDiscountBandSort,
        "Is Loss",
        each [Profit] < 0,
        type logical
    )
in
    AddedIsLoss
