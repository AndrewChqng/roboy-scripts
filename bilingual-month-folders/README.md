# Bilingual Month Folders (`chinesefolder.sh`)

Generates 12 monthly directories for a given 4-digit year with bilingual English and Chinese names (`January 一月 <year>` through `December 十二月 <year>`).

## Usage

```bash
./chinesefolder.sh <year>
```

### Example

```bash
./chinesefolder.sh 2026
```

Creates:
- `January 一月 2026`
- `February 二月 2026`
- ...
- `December 十二月 2026`

## Notes
- Validates that `<year>` is a 4-digit integer (`^[0-9]{4}$`).
- Uses `mkdir -p`, so existing directories are preserved without error.
