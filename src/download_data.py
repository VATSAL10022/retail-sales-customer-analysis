"""Step 1: download the UCI Online Retail II dataset into data/raw/.

Source: https://archive.ics.uci.edu/dataset/502/online+retail+ii (CC BY 4.0)
"""
import io
import zipfile
from pathlib import Path
from urllib.request import urlopen

URL = "https://archive.ics.uci.edu/static/public/502/online+retail+ii.zip"
RAW_DIR = Path(__file__).resolve().parents[1] / "data" / "raw"


def main():
    RAW_DIR.mkdir(parents=True, exist_ok=True)
    target = RAW_DIR / "online_retail_II.xlsx"
    if target.exists():
        print(f"Already downloaded: {target}")
        return
    print(f"Downloading {URL} (about 45 MB) ...")
    with urlopen(URL) as resp:
        archive = zipfile.ZipFile(io.BytesIO(resp.read()))
    xlsx_name = next(n for n in archive.namelist() if n.lower().endswith(".xlsx"))
    target.write_bytes(archive.read(xlsx_name))
    print(f"Saved {target}")


if __name__ == "__main__":
    main()
