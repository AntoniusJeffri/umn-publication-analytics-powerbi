// FactPublicationAuthor: one author per row after "Split Column by Delimiter (|) -> Rows".
// Turns "Lastname, Firstname" into "Firstname Lastname" so it matches DimLecturer[Nama_Clean].
let
    a = Text.Trim([Authors])
in
    if Text.Contains(a, ",")
    then Text.Trim(Text.Combine(List.Reverse(Text.Split(a, ",")), " "))
    else a
