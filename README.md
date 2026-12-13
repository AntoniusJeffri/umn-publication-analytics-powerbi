# UMN Research Publication Analytics: Star Schema + Power BI Dashboard

An end-to-end ETL and BI case study on research publications by lecturers at Universitas Multimedia
Nusantara (UMN), 2020–2025. Two raw Excel files (a publication export and a lecturer directory)
are cleaned and standardised in Power Query, modelled as a **star schema with a bridge table** for
many-to-many authorship, and analysed in a four-page Power BI report: quartile performance,
study-program trends, cross-program collaboration and an overview.

![Overview page](assets/04_overview.png)

## Highlights

- **601 unique publications, 335 researchers, 4 faculties.** Author strings are split into one row per
  author and matched to the lecturer directory, so every chart can be filtered by faculty or study
  program.
- **Name standardisation in M.** Lecturer names are trimmed, Proper-Cased and stripped of 28 academic
  title variants (Dr., Prof., S.Kom., M.Si., Ph.D. …). Author names in "Last, First" form are
  reversed to match ([`powerquery/`](powerquery)).
- **Star schema with a bridge table.** `FactPublicationAuthor` resolves the many-to-many link
  between publications and lecturers, so counts stay distinct when a paper has several authors.
- **Collaboration matrix in DAX.** A disconnected `ProdiFilter` table plus `INTERSECT` counts the
  publications shared by any two study programs ([`dax/measures.dax`](dax/measures.dax)).
- **Journal quartiles** (Q1–Q4) derived from the SJR percentile, with an explicit "unknown" bucket
  instead of dropping unranked outputs.

## Pipeline

```mermaid
flowchart LR
    P[Publication export<br/>.xlsx, 602 rows] --> PQ[Power Query]
    L[Lecturer directory<br/>.xlsx, 4 faculties] --> PQ
    PQ --> C1[Trim, type fixes,<br/>dedupe, PublicationID index]
    PQ --> C2[Split authors to rows<br/>Authors_Clean]
    PQ --> C3[Nama_Clean:<br/>remove academic titles]
    PQ --> C4[Quartil from<br/>SJR percentile]
    C1 & C2 & C3 & C4 --> M[Star schema<br/>surrogate keys, SCD Type 1]
    M --> D[DAX measures]
    D --> R[Power BI report<br/>4 pages]
```

## Data model

```mermaid
erDiagram
    DimDate ||--o{ FactPublication : DateKey
    DimPublicationType ||--o{ FactPublication : PublicationTypeID
    DimVenue ||--o{ FactPublication : VenueID
    DimCiteScoreRank ||--o{ FactPublication : QuartilID
    FactPublication ||--o{ FactPublicationAuthor : PublicationID
    DimLecturer ||--o{ FactPublicationAuthor : LecturerID
    DimStudyProgram ||--o{ DimLecturer : ProgramStudiID
    DimFaculty ||--o{ DimStudyProgram : FakultasID
```

| Table | Grain / role | Key |
|---|---|---|
| `FactPublication` | One row per publication | `PublicationID` |
| `FactPublicationAuthor` | Bridge: one row per (publication, lecturer) | `PublicationID`, `LecturerID` |
| `DimLecturer` | Lecturer, cleaned name, program, faculty (SCD Type 1) | `LecturerID` |
| `DimStudyProgram` | Study program | `StudyProgramID` |
| `DimFaculty` | Faculty | `FakultasID` |
| `DimPublicationType` | Article, Chapter, Conference Paper, Data Paper … | `PublicationTypeID` |
| `DimVenue` | Journal / conference / source | `VenueID` |
| `DimDate` | Year, quarter, month | `DateKey` |
| `DimCiteScoreRank` | Q1, Q2, Q3, Q4, Tidak Diketahui (unknown) | `QuartilID` |
| `ProdiFilter` | Disconnected copy of study programs for the matrix columns | — |

All relationships filter in one direction, from dimensions to facts. Dimensions use surrogate keys.

## Report pages

| Page | Question it answers | Visuals |
|---|---|---|
| Quartile Performance | What share of each faculty's and program's output is Q1? | 100% stacked columns; faculty, year, quartile and program slicers |
| Program Trends | How has each study program's output changed by year? | Line chart; year–quarter–month hierarchy slicer |
| Collaboration Analysis | Which study programs publish together? | Program × program matrix (`JointPublicationCount`) |
| Overview | How much, when, where? | KPI cards, publications per year, quartile mix and treemap by faculty |

![Quartile performance](assets/01_quartile_performance.png)

![Program trends](assets/02_program_trends.png)

![Collaboration matrix](assets/03_collaboration_matrix.png)

## Findings

- **Output peaked in 2023.** Publications rose from about 55 in 2020 to more than 160 in 2023 and
  stayed near that level in 2024 (about 155), then fell to about 100 in 2025.
- **The Faculty of Art and Design produces the most publications**, followed by the Faculty of
  Communication (treemap on the overview page).
- **Many outputs have no journal quartile.** Publications without an SJR percentile land in
  "Tidak Diketahui" (unknown). The quartile charts keep them visible rather than hiding them.
- **Collaboration is mostly within a program.** The matrix diagonal dominates (e.g. Management,
  Communication Science). Cross-program links such as Informatics–Journalism or Architecture–MMT are rare.
- **Some authors could not be mapped to a faculty**, shown as "(Blank)": author names that did not
  match any entry in the lecturer directory.

## Repository layout

```
powerquery/   M code for the custom columns (Nama_Clean, Authors_Clean, Quartil)
dax/          measures used in the report
assets/       report page screenshots
```

The `.pbix` file and the two source spreadsheets are **not** published. The lecturer directory contains
internal university data, and a `.pbix` embeds its data. Screenshots show aggregates only.

## Context

Final project for the Data Warehouse Lab course, Information Systems Study Program, Universitas
Multimedia Nusantara (group project). Built with Power BI Desktop and Power Query (M).

**My contribution:** data cleaning and standardisation in Power Query, star-schema design, DAX measures
and the dashboard.
