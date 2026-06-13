# Security

## Data Access

HWP Filename Fixer has no networking code. It accesses only folders selected
through the macOS folder picker and renames regular `.hwp` and `.hwpx` files.

The app stores security-scoped folder bookmarks in its preferences and recent
rename paths in:

```text
~/Library/Application Support/HWP Filename Fixer/history.json
```

## Reporting a Vulnerability

Do not include private filenames, local paths, documents, or screenshots
containing personal information in a public issue. Open a GitHub issue with a
minimal reproduction that uses placeholder filenames.

## Release Signing

Current binaries are ad-hoc signed and are not notarized by Apple. Verify the
release archive with `SHA256SUMS.txt` before opening it.
