// FactPublication: map the SJR percentile (publication year) to a journal quartile.
// Missing or non-numeric percentiles stay null and are shown as "Tidak Diketahui" (unknown).
let
    value = try Number.From([#"SJR percentile (publication year) *"]) otherwise null
in
    if value = null then null
    else if value >= 75 then "Q1"
    else if value >= 50 then "Q2"
    else if value >= 25 then "Q3"
    else "Q4"
