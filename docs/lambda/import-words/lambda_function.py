"""Check a Khmer word list uploaded to S3 and save the good words to RDS.

Trigger: s3:ObjectCreated:* on imports/words/*.json
Output:  RDS table `words`, and a report at imports/reports/<file>.report.json

Same checks as the mobile game (mobile/lib/app/game/dictionary.dart,
validateWords) and the admin Add / Edit word form.
"""
import json
import os
import unicodedata
from urllib.parse import unquote_plus

import boto3

s3 = boto3.client("s3")

TRIGGER_PREFIX = "imports/words/"
REPORT_PREFIX = "imports/reports/"
MAX_BYTES = int(os.environ.get("MAX_BYTES", 1024 * 1024))
FIELDS = ("word", "part1", "part2", "meaning", "roman", "tier")

# Zero-width space / non-joiner / joiner, byte order mark, dotted circle
INVISIBLE = dict.fromkeys(map(ord, "\u200b\u200c\u200d\ufeff\u25cc"))


def lambda_handler(event, context):
    for record in event["Records"]:
        bucket = record["s3"]["bucket"]["name"]
        key = unquote_plus(record["s3"]["object"]["key"])
        process(bucket, key, record["s3"]["object"].get("size", 0))


def process(bucket, key, size):
    if not key.startswith(TRIGGER_PREFIX):
        print(f"Skipped {key}: not under {TRIGGER_PREFIX}")  # loop guard
        return

    if size > MAX_BYTES:
        return reject_file(bucket, key, "too large")

    body = s3.get_object(Bucket=bucket, Key=key)["Body"].read()
    try:
        items = json.loads(body.decode("utf-8"))
    except (UnicodeDecodeError, json.JSONDecodeError):
        return reject_file(bucket, key, "not a JSON list")
    if not isinstance(items, list):
        return reject_file(bucket, key, "not a JSON list")

    good, problems = check_words(items)
    save_words(good)  # errors propagate, so Lambda retries
    write_report(bucket, key, {"saved": len(good), "rejected": len(problems),
                               "problems": problems})
    print(f"Imported {key}: saved={len(good)} rejected={len(problems)}")


def clean(text):
    """Remove invisible characters and the dotted circle, normalize, trim."""
    return unicodedata.normalize("NFC", str(text).translate(INVISIBLE)).strip()


def starts_with_dependent(piece):
    """Vowel signs and COENG (U+17B6–U+17D3) can never start a word."""
    return bool(piece) and 0x17B6 <= ord(piece[0]) <= 0x17D3


def check_words(items):
    """Returns (good words, list of problems). Pure function, easy to test."""
    good, problems, seen = [], [], set()
    for index, item in enumerate(items, start=1):
        label = f"#{index}"
        if not isinstance(item, dict) or any(f not in item for f in FIELDS):
            problems.append(f"{label}: missing fields (need {', '.join(FIELDS)})")
            continue

        word, p1, p2 = clean(item["word"]), clean(item["part1"]), clean(item["part2"])
        label = f"#{index} {word}"
        if not word or not p1 or not p2:
            problems.append(f"{label}: word or a piece is empty")
        elif p1 + p2 != word:
            problems.append(f'{label}: "{p1}" + "{p2}" does not make "{word}"')
        elif starts_with_dependent(p1):
            problems.append(f'{label}: part1 "{p1}" starts with a dependent sign')
        elif type(item["tier"]) is not int or item["tier"] not in (1, 2, 3):
            problems.append(f"{label}: tier must be 1, 2 or 3")
        elif word in seen:
            problems.append(f"{label}: duplicate word in this file")
        else:
            seen.add(word)
            good.append({"word": word, "part1": p1, "part2": p2,
                         "meaning": str(item["meaning"]).strip(),
                         "roman": str(item["roman"]).strip(),
                         "tier": item["tier"]})
    return good, problems


def save_words(words):
    """Insert or update every word in one transaction (safe to retry)."""
    if not words:
        return
    import pg8000.native  # imported here so check_words() can be tested without it

    conn = pg8000.native.Connection(
        host=os.environ["DB_HOST"],
        port=int(os.environ.get("DB_PORT", "5432")),
        database=os.environ["DB_NAME"],
        user=os.environ["DB_USERNAME"],
        password=os.environ["DB_PASSWORD"],
    )
    try:
        conn.run("BEGIN")
        for w in words:
            conn.run(
                "INSERT INTO words (word, part1, part2, meaning, roman, tier) "
                "VALUES (:word, :part1, :part2, :meaning, :roman, :tier) "
                "ON CONFLICT (word) DO UPDATE SET part1 = EXCLUDED.part1, "
                "part2 = EXCLUDED.part2, meaning = EXCLUDED.meaning, "
                "roman = EXCLUDED.roman, tier = EXCLUDED.tier",
                **w,
            )
        conn.run("COMMIT")
    except Exception:
        conn.run("ROLLBACK")
        raise
    finally:
        conn.close()


def report_key(key):
    return REPORT_PREFIX + key.rsplit("/", 1)[-1] + ".report.json"


def write_report(bucket, key, report):
    s3.put_object(Bucket=bucket, Key=report_key(key),
                  Body=json.dumps(report, ensure_ascii=False, indent=2).encode("utf-8"),
                  ContentType="application/json; charset=utf-8")


def reject_file(bucket, key, reason):
    print(f"Rejected {key}: {reason}")
    write_report(bucket, key, {"saved": 0, "rejected": "whole file", "problems": [reason]})
