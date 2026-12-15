# Input assumptions (recorded BEFORE any change; all data is synthetic)
Source: original/practice-data.csv (24 records, 5 fields). Never edited; checksum in original/SHA256SUMS.
Working copy: work/working-copy.csv (all processing reads the copy; the original stays untouched).

| Field | Example | Type / unit | Documented constraint |
|---|---|---|---|
| run_id | RUN-0001 | text (kept as text) | pattern RUN-####, unique |
| stage | processing | text | received / processing / shipped / complete (inferred from the 24 rows) |
| status | pending | text | open / pending / closed (inferred from the 24 rows) |
| duration_seconds | 41 | integer, seconds | whole number >= 0 |
| version | Version 1 | text | pattern "Version N" |

Initial observations: 24 rows, 5 columns, no missing values, no duplicate run_id (checked by validator, test T01).
Missing-value policy: missing or invalid values are REPORTED and the run fails; nothing is imputed or silently replaced.
Assumptions to flag: allowed stage/status values come from observed data, not from an authoritative spec.
