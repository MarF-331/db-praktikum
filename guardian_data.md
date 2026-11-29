# Datensatz mit Artikel von The Guardian generieren

## **Option 1:** Direkt über **bwSync&Share** herunterladen:
Lade die Zip Datei unter [https://bwsyncandshare.kit.edu/s/LjxGXoZZR3EWS6T](https://bwsyncandshare.kit.edu/s/LjxGXoZZR3EWS6T) herunter und entpacke sie in das Verzeichnis `data/` in deinem Projektverzeichnis. Die JSON-Dateien müssen im Verzeichnis `data/guardian_articles` liegen.


## **Option 2:** Über die Guardian API mit dem Python-Skript `get_guardian_data.py` abfragen:

### **Schritt 1:** Guardian API Key generieren:
1. Gehe zu [https://open-platform.theguardian.com/access/](https://open-platform.theguardian.com/access/) und registriere dich mit deinen Daten. Unter "Register developer key" kannst du kostenlos einen API-Key generieren.

2. Erstelle eine Datei namens `.env` im Stammverzeichnis deines Projekts und füge deinen API-Key hinzu:
    ```
    GUARDIAN_API_KEY="dein_api_key"
    ```
    Ein Beispiel für die `.env` Datei findest du in der Datei `.env.example`.


### **Schritt 2:** Python-Skript ausführen:
Führe das Python-Skript `get_guardian_data.py` aus, um die Artikel von The Guardian über die API abzurufen und in das Verzeichnis `data/guardian_articles` zu speichern. Beachte, dass die Datei `.env` mit deinem API-Key im Stammverzeichnis deines Projekts vorhanden sein muss.

**Mit uv:**
```bash
uv run src/get_guardian_data.py
```

**Alternativ mit Python:**
```bash
python src/get_guardian_data.py
```

**Argumente:**
- `--dataset_size`: Anzahl der Artikel, die abgerufen werden sollen (Standard: 37000)
- `--page_size`: Anzahl der Artikel pro Anfrage (Standard: 50)
- `--sleep_time`: Zeit in Sekunden, die zwischen den Anfragen gewartet wird (Standard: 1)
- `--from_date`: Wähle das Datum, ab dem die Artikel abgerufen werden sollen (Format: YYYY-MM-DD, Standard: 2025-01-01)
- `--order_by`: Sortierreihenfolge der Artikel (Standard: oldest, Optionen: newest, oldest)

### Felder
Folgende Felder werden für jeden Artikel abgerufen:
- `headline`: Überschrift des Artikels
- `trailText`: Einleitungstext des Artikels
- `wordcount`: Anzahl der Wörter im Artikel
- `firstPublicationDate`: Veröffentlichungsdatum des Artikels
- `lastModified`: Datum der letzten Änderung des Artikels
- `publication`: Veröffentlichungsinformationen des Artikels
- `thumbnail`: URL zum Vorschaubild des Artikels
- `bodyText`: Vollständiger Text des Artikels

### Tags
Zusätzlich werden folgende Tags für jeden Artikel abgerufen:
- `contributor`: Informationen über den Autor des Artikels
- `keyword`: Schlüsselwörter, die den Artikel beschreiben
- `tone`: Journalistische Form des Artikels (z.B. "Feature", "News", "Comment", "Review", etc.)

Eine vollständige Liste der möglichen Tags und deren Beschreibung findest du in der Guardian API Dokumentation unter [https://open-platform.theguardian.com/documentation/](https://open-platform.theguardian.com/documentation/).