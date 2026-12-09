
import csv
import json
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent

input_file = BASE / "scripts" / "english_turkish.csv"
output_file = BASE / "assets" / "data" / "words.json"

words = []
seen = set()

with open(input_file, encoding="utf-8-sig", newline="") as file:
    reader = csv.DictReader(file)

    for row in reader:
        english = row["english"].strip()
        turkish = row["turkish"].strip()

        key = english.casefold()

        if not english or not turkish or key in seen:
            continue

        seen.add(key)

        words.append({
            "id": len(words) + 1,
            "word": english,
            "meaning": turkish,
            "pronunciation": "",
            "partOfSpeech": "",
            "level": "",
            "category": "",
            "example": "",
            "exampleTranslation": ""
        })

output_file.parent.mkdir(parents=True, exist_ok=True)

with open(output_file, "w", encoding="utf-8") as file:
    json.dump(
        words,
        file,
        ensure_ascii=False,
        indent=2
    )

print(f"{len(words)} kelime oluşturuldu.")
