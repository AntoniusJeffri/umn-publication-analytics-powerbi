// DimLecturer: canonical lecturer name (custom column)
// Trim, Proper Case, strip leading academic titles, drop trailing degrees after a comma.
let
    raw = [Nama],
    cleaned = Text.Trim(Text.Proper(raw)),
    removeTitles =
        List.Accumulate(
            {"Dr. ", "Dr.", "Dr", "Ir.", "Ir", "Prof.", "Prof", "M.", "MSc.", "MSc", "M.Eng", "Eng.", "S.",
             "S.T.", "S.T", "S.Kom.", "S.Kom", "S.Si.", "S.Si", "S.E.", "S.E", "M.Si.", "M.Si", "M.M.",
             "M.M", "Ph.D.", "PhD", " S.E."},
            cleaned,
            (state, current) =>
                if Text.StartsWith(state, current, Comparer.OrdinalIgnoreCase) then
                    Text.Trim(Text.RemoveRange(state, 0, Text.Length(current)))
                else
                    state
        ),
    before = if Text.Contains(removeTitles, ",")
             then Text.BeforeDelimiter(removeTitles, ",")
             else removeTitles,
    result = Text.Trim(before)
in
    result
