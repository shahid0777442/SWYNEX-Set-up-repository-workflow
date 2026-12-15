# Short explanation of changes (original -> output)
- Data changes: NONE. validated-data.csv has the same 24 rows and values as the original; the validator only checks and copies. (compare with: diff original/practice-data.csv output/validated-data.csv, ignoring line endings)
- Added: release-manifest.json (row count + SHA-256 of the input) for traceability.
- Line endings: the original uses CRLF; the output is written by Python csv and may use CRLF as well; values are identical.
- Test-only inputs (empty CSV, invalid CSV, corrupted release branch in T07) are synthetic and are created in a temporary folder, not stored as inputs.
