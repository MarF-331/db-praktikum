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
├── data/                      Datensätze (nicht im Repo)
├── docker/                    Dockerfile, docker-compose.yaml
├── sql
│   ├── queries_a1/            Assignment 1: Queries und Templates auf den JSONB-Tabellen
│   └── queries_a2/            Assignment 2: relationales Schema
│       ├── build_relational_schema.sql   Tabellen, Typen, Schlüssel, Indexe
│       ├── fill_relational_tables.sql    Befüllung aus den JSONB-Tabellen
│       ├── queries_spiegel/              Informationsanforderungen aus A1, relational (Spiegel)
│       ├── queries_guardian/             dito Guardian
│       ├── queries_new/                  3 neue, relational passende Anforderungen (beide Quellen)
│       ├── templates_spiegel/            pgbench-Templates Spiegel
│       ├── templates_guardian/           pgbench-Templates Guardian
│       ├── templates_new/                pgbench-Templates der 3 neuen Anforderungen
│       └── all_pgbench_templates.sql     alle 24 Templates in einer Datei (Abgabeform)
├── src/                       build_tables.py (A1-Import), build_relational_db.py (A2)
├── relational_database.md     ER-Diagramm, Mapping JSON → Tabellen, Designentscheidungen
└── README.md
```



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

Voraussetzung: Die Tabellen `Spiegel` und `Guardian` aus Assignment 1 sind vorhanden. Das Skript legt zuerst die Tabellen und den Typ `source_names` an und befüllt sie dann in einer Transaktion direkt per `INSERT … SELECT` aus den JSONB-Spalten; die Rohdateien werden nicht erneut gelesen. Dauer ca. 1–3 Minuten.

Falls die Tabellen schon existieren (zweiter Lauf), vorher in pgAdmin oder psql löschen:
````sql
DROP TABLE IF EXISTS article_breadcrumbs, article_departments, article_tones, article_authors, article_topics,
                     departments, tones, topics, authors, articles CASCADE;
DROP TYPE IF EXISTS source_names;
````

## Beispiel PGBench Template Starten
**Template:** sql/queries_a2/templates_guardian/simple_filtering.sql
````
docker compose -f docker/docker-compose.yaml exec -T db pgbench -U postgres -n -f /dev/stdin -c 4 -T 30 -r postgres < sql/queries_a2/templates_guardian/simple_filtering.sql
````
**Windows (cmd / Anaconda Prompt):** statt `< datei.sql` am Ende `type datei.sql |` am Anfang:
````
type sql\queries_a2\templates_guardian\simple_filtering.sql | docker compose -f docker/docker-compose.yaml exec -T db pgbench -U postgres -n -f /dev/stdin -c 4 -T 30 -r postgres
````
pgbench führt eine Datei als ein Skript aus. Zum Messen einzelner Anfragen daher die Einzeldateien verwenden, `sql/queries_a2/all_pgbench_templates.sql` dient als Gesamtübersicht.

## Docker Container stoppen
````
cd docker
docker compose down
````
Mit `docker compose down -v` wird zusätzlich das Datenvolume gelöscht, die Tabellen müssen dann neu gebaut werden.
