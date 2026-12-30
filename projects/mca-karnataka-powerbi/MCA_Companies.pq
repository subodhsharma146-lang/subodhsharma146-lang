let
    // Replace this with the full path to the downloaded Karnataka CSV.
    CsvPath = "/path/to/your/Karnataka_Company_Master_Data.csv",

    Source = Csv.Document(
        File.Contents(CsvPath),
        [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]
    ),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    TextColumns = {
        "CIN",
        "CompanyName",
        "CompanyROCcode",
        "CompanyCategory",
        "CompanySubCategory",
        "CompanyClass",
        "CompanyRegistrationdate_date",
        "Listingstatus",
        "CompanyStatus",
        "CompanyStateCode",
        "CompanyIndian/Foreign Company",
        "nic_code",
        "CompanyIndustrialClassification"
    },
    TrimmedText = Table.TransformColumns(
        PromotedHeaders,
        List.Transform(
            TextColumns,
            (columnName) => {
                columnName,
                each if _ = null then null else Text.Trim(Text.From(_)),
                type nullable text
            }
        ),
        null,
        MissingField.Ignore
    ),
    KarnatakaRows = Table.SelectRows(
        TrimmedText,
        each
            Text.Lower(Text.From(Record.FieldOrDefault(_, "CompanyStateCode", ""))) = "karnataka"
            and Text.Trim(Text.From(Record.FieldOrDefault(_, "CIN", ""))) <> ""
    ),
    ToNumber = (value as any) as nullable number =>
        let
            TextValue = if value = null then "" else Text.Trim(Text.From(value)),
            Parsed =
                if TextValue = "" or Text.Upper(TextValue) = "NA"
                then null
                else try Number.FromText(TextValue, "en-US") otherwise null
        in
            Parsed,
    ToRegistrationDate = (value as any) as nullable date =>
        let
            TextValue = if value = null then "" else Text.Trim(Text.From(value)),
            Parsed =
                if TextValue = "" or Text.Upper(TextValue) = "NA"
                then null
                else try Date.FromText(TextValue, [Format = "yyyy-MM-dd", Culture = "en-US"]) otherwise null,
            Validated =
                if Parsed = null then
                    null
                else if Date.Year(Parsed) < 1800 then
                    null
                else
                    Parsed
        in
            Validated,
    ParsedValues = Table.TransformColumns(
        KarnatakaRows,
        {
            {"AuthorizedCapital", each ToNumber(_), type nullable number},
            {"PaidupCapital", each ToNumber(_), type nullable number},
            {"CompanyRegistrationdate_date", each ToRegistrationDate(_), type nullable date}
        },
        null,
        MissingField.Ignore
    ),
    RemovedAddress = Table.RemoveColumns(
        ParsedValues,
        {"Registered_Office_Address"},
        MissingField.Ignore
    ),
    RenamedColumns = Table.RenameColumns(
        RemovedAddress,
        {
            {"CompanyName", "Company Name"},
            {"CompanyROCcode", "Registrar"},
            {"CompanyCategory", "Company Category"},
            {"CompanySubCategory", "Company Subcategory"},
            {"CompanyClass", "Company Class"},
            {"AuthorizedCapital", "Authorized Capital"},
            {"PaidupCapital", "Paid-up Capital"},
            {"CompanyRegistrationdate_date", "Registration Date"},
            {"Listingstatus", "Listing Status"},
            {"CompanyStatus", "Company Status"},
            {"CompanyStateCode", "State"},
            {"CompanyIndian/Foreign Company", "Indian/Foreign Company"},
            {"nic_code", "NIC Code"},
            {"CompanyIndustrialClassification", "Industry"}
        },
        MissingField.Ignore
    ),
    TypedColumns = Table.TransformColumnTypes(
        RenamedColumns,
        {
            {"CIN", type text},
            {"Company Name", type text},
            {"Registrar", type text},
            {"Company Category", type text},
            {"Company Subcategory", type text},
            {"Company Class", type text},
            {"Authorized Capital", Currency.Type},
            {"Paid-up Capital", Currency.Type},
            {"Registration Date", type date},
            {"Listing Status", type text},
            {"Company Status", type text},
            {"State", type text},
            {"Indian/Foreign Company", type text},
            {"NIC Code", type text},
            {"Industry", type text}
        },
        "en-US"
    )
in
    TypedColumns
