# Loslegen

## Datensätze herunterladen
* Spiegel: https://ilias.studium.kit.edu/ilias.php?baseClass=ilrepositorygui&cmdNode=xu:ng&cmdClass=ilObjFileGUI&cmd=sendfile&ref_id=3084161

* Guardian: https://bwsyncandshare.kit.edu/s/LjxGXoZZR3EWS6T
  Alternativ kann der Guardian-Datensatz selbst über die Guardian-API erzeugt werden, siehe [guardian_data.md](guardian_data.md).

Beide Archive entpacken nach `data/spiegel_articles/*.json` bzw. `data/guardian_articles/*.json`.


## Abhängigkeiten installieren
**Mit uv**
````
uv sync
````
**Alternativ**
````
pip install -r requirements.txt
````

## Ordnerstruktur
```
.
├── data
│   ├── guardian_articles
│   │   └── *.json
│   └── spiegel_articles
│       └── *.json
├── docker
│   ├── Dockerfile
│   └── docker-compose.yaml
├── sql
│   ├── queries_guardian
│   │   └── *.sql
│   ├── queries_spiegel
│   │   └── *.sql
│   ├── templates_guardian
│   │   └── *.sql
│   ├── templates_spiegel
│   │   └── *.sql
│   └── all_pgbench_templates.sql
├── src
│   └── *.py
├── .env_example
├── .gitignore
├── .python-version
├── guardian_data.md
├── pyproject.toml
├── README.md
├── requirements.txt
└── uv.lock
```

* `sql/queries_*`: die Anfragen zu den Informationsanforderungen (je eine Datei pro Anforderung, plus drei eigene: `author_profile`, `top_topics_per_month`, `topic_pairs`)
* `sql/templates_*`: die zugehörigen pgbench-Templates mit zufälligen Parametern
* `sql/all_pgbench_templates.sql`: alle 26 Templates in einer Datei (Abgabeform)


## Docker Container bauen (nur einmal nötig)
````
cd docker
docker compose up -d --build
````

## Docker Container starten
````
cd docker
docker compose up -d
````

## Dokumentendatenbank bauen
**Mit uv**
````
cd ..
uv run src/build_tables.py
````
**Alternativ**
````
cd ..
python3 src/build_tables.py
````
Der Import liest alle JSON-Dateien aus `data/` und legt die Tabellen `Spiegel` (37.052 Artikel) und `Guardian` (37.000 Artikel) mit je einer JSONB-Spalte an. Er dauert je nach Rechner 15–30 Minuten.

## Relationale Datenbank bauen
**Mit uv**
````
uv run src/build_relational_db.py
````
**Alternativ**
````
python3 src/build_relational_db.py
````
Das Skript liest die Tabellen `Spiegel` und `Guardian` aus der Dokumentendatenbank und legt die relationalen Tabellen an. Mehr Informationen zu den Tabellen siehe [hier](relational_database.md).

## Beispiel PGBench Template Starten
**Template:** sql/templates_guardian/simple_filtering.sql
````
docker compose -f docker/docker-compose.yaml exec -T db pgbench -U postgres -n -f /dev/stdin -c 4 -T 30 -r postgres < sql/templates_guardian/simple_filtering.sql
````
**Windows (cmd / Anaconda Prompt):** statt `< datei.sql` am Ende `type datei.sql |` am Anfang:
````
type sql\templates_guardian\simple_filtering.sql | docker compose -f docker/docker-compose.yaml exec -T db pgbench -U postgres -n -f /dev/stdin -c 4 -T 30 -r postgres
````
pgbench führt eine Datei als ein Skript aus. Zum Messen einzelner Anfragen daher die Einzeldateien verwenden, `sql/all_pgbench_templates.sql` dient als Gesamtübersicht.

## Docker Container stoppen
````
cd docker
docker compose down
````
Mit `docker compose down -v` wird zusätzlich das Datenvolume gelöscht, die Tabellen müssen dann neu gebaut werden.
