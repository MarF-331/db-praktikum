# Dokumentation für das relationale Datenbankschema

## ER-Diagramm
![ER-Diagramm](db-prak-a2-schema.png)

## Mapping der JSON-Daten auf die relationale Datenbank

### Tabelle: Articles
| Spalte | Spiegel JSON-Pfad | Guardian JSON-Pfad | Anmerkung |
| :--- | :---: | :---: | ---: |
| id | - | - | Eindeutige ID des Artikels |
| source | - | - | Quelle des Artikels ("spiegel" oder "guardian") |
| id_from_source | $.id | $.id | Eindeutige ID des Artikels in der jeweiligen Quelle |
| web_url | $.url | $.webUrl | URL des Artikels |
| thumbnail_url | - | $.fields.thumbnail | URL des Vorschaubildes **(nur bei Guardian)** |
| channel | $.channel | $.sectionName | Name des Kanals, in dem der Artikel veröffentlicht wurde |
| subchannel | $.subchannel | - | Name des Unterkanals, in dem der Artikel veröffentlicht wurde **(nur bei Spiegel)** |
| created_date | $.date_created | - | Datum der Erstellung des Artikels **(nur bei Spiegel)** |
| publication_date | $.date_published | $.fields.firstPublicationDate | Datum der Veröffentlichung des Artikels |
| last_modified_date | $.date_modified | $.fields.lastModified | Datum der letzten Änderung des Artikels |
| author_abbreviation | $.author.abbreviation | - | Abkürzung des Autors **(nur bei Spiegel)** |
| wordcount | - | $.fields.wordcount | Anzahl der Wörter im Artikel **(nur bei Guardian)** |
| headline | $.headline.main | $.fields.headline | Überschrift des Artikels |
| headline_social | $.headline.social | - | Überschrift für soziale Medien **(nur bei Spiegel)** |
| intro | $.intro | $.fields.trailText | Einleitung des Artikels |
| text_body | $.text | $.fields.bodyText | Volltext des Artikels |


### Tabelle: Authors
| Spalte | Spiegel JSON-Pfad | Guardian JSON-Pfad | Anmerkung |
| :--- | :---: | :---: | ---: |
| id | - | - | Eindeutige ID des Autors |
| name | $.author.names[*] | $.tags[?@.type == "keyword"].webTitle | Name des Autors |
| source | - | - | Quelle des Autors ("spiegel" oder "guardian") |


### Tabelle: Topics
| Spalte | Spiegel JSON-Pfad | Guardian JSON-Pfad | Anmerkung |
| :--- | :---: | :---: | ---: |
| id | - | - | Eindeutige ID des Themas |
| name | $.topics[*].name | $.tags[?@.type == "keyword"].webTitle | Name des Themas |


### Tabelle: Tones
| Spalte | Spiegel JSON-Pfad | Guardian JSON-Pfad | Anmerkung |
| :--- | :---: | :---: | ---: |
| id | - | - | Eindeutige ID der journalistischen Form |
| name | - | $.tags[?@.type == "tone"].webTitle | Name der journalistischen Form |


### Tabelle: Departments
| Spalte | Spiegel JSON-Pfad | Guardian JSON-Pfad | Anmerkung |
| :--- | :---: | :---: | ---: |
| id | - | - | Eindeutige ID der Abteilung |
| name | $.author.departments[*] | - | Name der Abteilung, die den Artikel erstellt hat **(nur bei Spiegel)** |


### Tabelle: Breadcrumbs
| Spalte | Spiegel JSON-Pfad | Guardian JSON-Pfad | Anmerkung |
| :--- | :---: | :---: | ---: |
| article_id | - | - | Eindeutige ID des Artikels (Fremdschlüssel) |
| position | - | - | Position des Breadcrumbs in der Liste aus mehreren Breadcrumbs (beginnt bei 1) |
| name | $.breadcrumbs[*] | - | Name des Breadcrumbs **(nur bei Spiegel)** |


### Tabelle: Article_Authors
| Spalte | Spiegel JSON-Pfad | Guardian JSON-Pfad | Anmerkung |
| :--- | :---: | :---: | ---: |
| article_id | - | - | Eindeutige ID des Artikels (Fremdschlüssel) |
| author_id | - | - | Eindeutige ID des Autors (Fremdschlüssel) |


### Tabelle: Article_Topics
| Spalte | Spiegel JSON-Pfad | Guardian JSON-Pfad | Anmerkung |
| :--- | :---: | :---: | ---: |
| article_id | - | - | Eindeutige ID des Artikels (Fremdschlüssel) |
| topic_id | - | - | Eindeutige ID des Themas (Fremdschlüssel) |


### Tabelle: Article_Tones
| Spalte | Spiegel JSON-Pfad | Guardian JSON-Pfad | Anmerkung |
| :--- | :---: | :---: | ---: |
| article_id | - | - | Eindeutige ID des Artikels (Fremdschlüssel) |
| tone_id | - | - | Eindeutige ID der journalistischen Form (Fremdschlüssel) |


### Tabelle: Article_Departments
| Spalte | Spiegel JSON-Pfad | Guardian JSON-Pfad | Anmerkung |
| :--- | :---: | :---: | ---: |
| article_id | - | - | Eindeutige ID des Artikels (Fremdschlüssel) |
| department_id | - | - | Eindeutige ID der Abteilung (Fremdschlüssel) |

## Designentscheidungen
### Einheitliches Schema
- Für beide Quellen (Spiegel und Guardian), da beide Quellen ähnliche Informationen bereitstellen. Mit Attribut "source" in der Tabelle Articles kann die Quelle jedes Artikels identifiziert werden.

- Tabelle Articles als zentrale Tabelle, die die wichtigsten Informationen über jeden Artikel enthält.

### Normalisierung
- Verwendung von Lookup-Tabellen (Authors, Topics, Tones, Departments) und Junction-Tabellen (Article_Authors, Article_Topics, Article_Tones, Article_Departments), um m:n Beziehungen zwischen Artikeln und ihren zugehörigen Entitäten mit wenig Redundanz zu modellieren.


### Weitere Designentscheidungen
- Tabelle Authors enthält zusätzlich ein Attribut "source", um die Quelle des Authors zu identifizieren, da der selbe Autorname in beiden Quellen vorkommen kann, es sich aber um unterschiedliche Personen handeln kann. Für Topics wird das Attribut "source" nicht benötigt, da gleiche Themen aus beiden Quellen zusammengeführt werden sollen. Für Tones und Departments wird ebenfalls kein Attribut "source" benötigt, da diese Entitäten nur in einer Quelle vorkommen.

- Tabelle Breadcrumbs modelliert die hierarchische Struktur der Breadcrumbs für Spiegel-Artikel, wobei die Position des Breadcrumbs in der Liste durch die Spalte "position" bestimmt wird. Der Name des Breadcrumbs wird in der Spalte "name" gespeichert, um einen schnellen Zugriff auf die Breadcrumb-Namen zu ermöglichen, ohne dass eine zusätzliche Join-Operation erforderlich ist.