# EXIF Timestamp Sync (`exif-timestamp.sh`)

Recursively syncs filesystem modification and access timestamps (`touch -t`) of photos and videos to match their embedded EXIF/metadata creation timestamps.

## Prerequisites
- `exiftool` installed and available in `PATH`
- GNU `date` (supports `date -d`) and `sed`

## Supported File Types
- **Images** (reads `DateTimeOriginal`): `.jpg`, `.jpeg`, `.png`, `.heic` (case-insensitive)
- **Videos** (reads `CreateDate`): `.mp4`, `.mov`, `.avi`, `.mkv` (case-insensitive)

## Usage

```bash
./exif-timestamp.sh <directory>
```

### Example

```bash
./exif-timestamp.sh ~/Pictures/2026
```

## Notes
- Files missing the target metadata tag (`DateTimeOriginal` or `CreateDate`) or with an unparseable date string are skipped with a message.
