# Book ISBN CSV Lookup (`googlebooks.py`, `openbooksapi.py`)

Python scripts that read a CSV of book titles and authors (`books.csv`), look up each book's ISBN (preferring `ISBN_13`), and write a new CSV with an `ISBN` column prepended.

## Prerequisites

```bash
pip install requests
```

## Input Format (`books.csv`)
Expects a header row followed by rows where column 0 is the title and column 1 is the author:
```csv
Title,Author
Dune,Frank Herbert
```

## Scripts

| Script | API | Concurrency | Output File |
| --- | --- | --- | --- |
| [`googlebooks.py`](./googlebooks.py) | Google Books Volumes API | Multithreaded (`ThreadPoolExecutor`, `max_workers=10`) | `books_with_isbn_google.csv` |
| [`openbooksapi.py`](./openbooksapi.py) | Open Library Search API | Sequential | `books_with_isbn.csv` |

## Usage

Place `books.csv` in the working directory and run either script:
```bash
python3 googlebooks.py
# or
python3 openbooksapi.py
```

> **Note:** `googlebooks.py` uses `concurrent.futures.as_completed`, so output rows in `books_with_isbn_google.csv` are written in completion order rather than input order. Missing ISBNs are recorded as `"ISBN Not Found"`.
