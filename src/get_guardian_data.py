import argparse
import hashlib
import json
import math
import os
import time
from pathlib import Path

import requests
from dotenv import load_dotenv
from tqdm import tqdm

load_dotenv()

parser = argparse.ArgumentParser(description="Fetch articles from The Guardian API")
parser.add_argument(
    "--dataset-size", type=int, default=37_000, help="Number of articles to fetch"
)
parser.add_argument(
    "--page-size", type=int, default=50, help="Number of articles per page"
)
parser.add_argument(
    "--sleep-time", type=float, default=0.1, help="Time to sleep between requests"
)
parser.add_argument(
    "--from-date",
    type=str,
    default="2025-01-01",
    help="Start date for fetching articles",
)
parser.add_argument(
    "--order-by",
    type=str,
    default="oldest",
    help="Order of articles (newest or oldest)",
)

args = parser.parse_args()

GUARDIAN_API_KEY = os.getenv("GUARDIAN_API_KEY")
DATASET_SIZE = args.dataset_size
PAGE_SIZE = args.page_size
SLEEP_TIME = args.sleep_time
NUM_REQUESTS = math.ceil(DATASET_SIZE / PAGE_SIZE)
GUARDIAN_URL = "https://content.guardianapis.com/search"

BASE_DIR = Path(__file__).resolve().parent.parent
OUTPUT_DIR = BASE_DIR / "data" / "guardian_articles"

OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

PARAMS = {
    "api-key": GUARDIAN_API_KEY,
    "show-fields": "headline,byline,bodyText,wordcount,lastModified,thumbnail,trailText,publication,firstPublicationDate,star-rating",
    "page-size": PAGE_SIZE,
    "show-tags": "contributor,keyword,tone",
    "type": "article",
    "from-date": args.from_date,
    "order-by": args.order_by,
}


def get_file_name(article_id):
    file_name = article_id.replace("/", "_") + ".json"
    if len(file_name) <= 180:
        return file_name

    digest = hashlib.sha256(article_id.encode("utf-8")).hexdigest()[:16]
    return f"{file_name[:155]}_{digest}.json"


def main():
    pbar = tqdm(total=DATASET_SIZE, desc="Fetching articles", unit="article")
    for page in range(1, NUM_REQUESTS + 1):
        params = {**PARAMS, "page": page}
        try:
            response = requests.get(GUARDIAN_URL, params=params, timeout=30)
            response.raise_for_status()

        except requests.exceptions.RequestException as e:
            print(f"Error fetching articles: {e}")
            time.sleep(SLEEP_TIME)
            continue

        data = response.json()

        articles = data["response"]["results"]

        for article in articles:
            file_name = get_file_name(article["id"])
            article["fields"]["wordcount"] = int(article["fields"]["wordcount"])
            with open(os.path.join(OUTPUT_DIR, file_name), "w") as f:
                json.dump(article, f, indent=4)

            pbar.update(1)

        time.sleep(args.sleep_time)


if __name__ == "__main__":
    main()
