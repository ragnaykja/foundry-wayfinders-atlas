# Changelog

Neue Einträge kommen unter „Unveröffentlicht“; das Release-Skript macht daraus die nächste Version.

## [Unveröffentlicht]

## 0.8.4 – 2026-12-09

**Behoben**
- Routen, Gebiete und Bogen-Beschriftungen mit gewählter Vorlage lassen sich wieder zeichnen: Jeder Klick begann eine neue Linie und verwarf die bisherige, sodass nichts gespeichert wurde.

## 0.8.3 – 2026-12-09

**Neu**
- Live-Vorschau beim Bearbeiten: Jede Änderung im Bearbeiten-Fenster eines Markers oder einer eigenen Notiz zeigt sich sofort auf der Karte – Symbol, Form, Farben, Größe, Schrift, Stil, Wissensstand, auch das Gerücht. So lässt sich in Ruhe ausprobieren. Gespeichert wird erst mit „Speichern“; „Abbrechen“ oder Schließen stellt den alten Stand wieder her. Neue Marker erscheinen schon beim Ausfüllen. Solange das Fenster offen ist, lässt sich der Marker nicht verschieben.

## 0.8.2 – 2026-12-08

**Neu**
- Einstellung „Deckkraft unbekannter Orte (GM)“: wie deutlich der GM Marker sieht, die den Spielern noch unbekannt sind (Standard jetzt 60 % statt fest 35 %).
- Changelog: Nach einem Update zeigt Foundry dem GM einmal, was neu ist. In den Moduleinstellungen lässt sich der Changelog jederzeit öffnen.

**Verbessert**
- Hover-Karte und Info-Fenster zeigen nur noch die Kategorie statt „Kategorie · Ort“; der Typ steht nur noch da, wenn keine Kategorie gesetzt ist.
- Das Kategorie-Feld bleibt ein freies Eingabefeld und hat jetzt eine eigene Auswahl aller vorhandenen Kategorien (Pfeil oder Pfeil-runter, beim Tippen gefiltert).

**Behoben**
- Ein Bild lässt sich wieder vom Marker entfernen (×-Knopf neben dem Bild-Feld).

## 0.8.1 – 2026-12-07

**Leistung**
- Große Wolkendecken zeichnen deutlich schneller: Die Wolkenbälle werden einmal in ein Bild des Bildschirms gezeichnet und nur neu gezeichnet, wenn sie sich ändern, beim Zoomen, bei größeren Verschiebungen oder wenn sich das Licht ändert. Ziehende Wolkenfarben werden ein paar Mal pro Sekunde aufgefrischt statt in jedem Frame.

## 0.8.0 – 2026-12-07

**Leistung**
- Große Wolkendecken (z. B. 80 % der Karte) bremsen Foundry nicht mehr aus: Die Maske wird einmal pro Frame fest eingerechnet, Wolken außerhalb des Bildausschnitts werden in Blöcken ausgeblendet, und die Einfärbung ziehender Wolken verteilt sich über mehrere Frames.
- Erkundungsschritte, die keine Wolken öffnen, werden nicht mehr gespeichert. Bestehende Szenen werden einmal aufgeräumt, wenn der GM die Welt lädt.

**Neu**
- Orts-Marker können eine Szene verlinken (im Reiter Verknüpfungen auswählen oder hineinziehen). Per Rechtsklick auf den Marker kann der GM zur Szene wechseln oder sie für alle aktivieren – die Spieler werden mitgenommen.

## 0.7.1 – 2026-12-02

Modul-ID jetzt wayfinders-atlas (passend zum Namen). Für Foundry ist das ein neues Modul: Wayfinder's Atlas über die Manifest-URL installieren, in der Welt Atlas Markers deaktivieren und Wayfinder's Atlas aktivieren. Beim ersten Laden als GM werden alle Daten (Marker, Wolkennebel, Gipfel, Sichtweiten, Token-Reichweiten, Einstellungen, Vorlagen) automatisch übernommen; die alten Daten bleiben unverändert. Danach kann Atlas Markers deinstalliert werden.

## 0.7.0 – 2026-12-02

Wayfinder's Atlas 0.7.0 – erste Version unter neuem Namen. Enthält alles aus 0.6.x: Marker im Kartenstil, Entdeckung mit Banner und Chat-Karten, Wolkennebel mit Pinsel und Hexfeldern, Erkunden und Entdecken durch Token-Bewegung, Gipfel über den Wolken, ziehende Wolken, Tageslicht nach Spielzeit, Marker-Vorlagen und Spieler-Notizen. Modul-ID unverändert (atlas-markers).

## 0.6.27 – 2026-12-02

Das Modul heißt jetzt „Wayfinder's Atlas“, das Repository foundry-wayfinders-atlas. Die Modul-ID bleibt atlas-markers: Alle Daten bleiben erhalten, bestehende Installationen bekommen weiter Updates (die alte Manifest-URL wird weitergeleitet).

## 0.6.26 – 2026-12-02

Neue Chat-Karte für Entdeckungen: Kopfband mit Anlass in der Farbe des Ortes, Wappen wie auf der Karte, Name in großer Schrift, Kategorie, Kurztext (bei Gerüchten nur der Gerücht-Text) und ein Knopf „Auf der Karte zeigen“, der hinschwenkt und den Ort anpingt.

## 0.6.25 – 2026-12-02

Fix Werkzeugwechsel: Die Pinsel-Umrandung bleibt nicht mehr stehen, und Werkzeuge sind nach dem Wechsel zuverlässig einsatzbereit. Die Einrichtung beim Wechsel läuft jetzt Schritt für Schritt abgesichert – ein Fehler in einem Teil blockiert nicht mehr den Rest.

## 0.6.24 – 2026-12-02

Neu: Aufdecken öffnet den Wolkennebel – wird ein Ort bekannt, ziehen die Wolken dort ab (um Orte, entlang von Routen, über ganzen Gebieten). Neu: Entdecken durch Nähe – erkundende Tokens machen Orte in Sichtweite automatisch bekannt; pro Marker abschaltbar. Feld-Pinsel stempeln jetzt die echte Feldform.

## 0.6.23 – 2026-12-02

Eigene Notizen der Spielleitung sind jetzt standardmäßig nicht mit der Gruppe geteilt (Häkchen lässt sich weiterhin setzen). Bei Spielern bleibt Teilen voreingestellt.

## 0.6.22 – 2026-12-02

Spieler-Notizen: Die Spielleitung sieht jetzt auch private, nicht geteilte Notizen – halb durchsichtig in der Farbe des Spielers. Ein-/Ausblenden per Knopf „Private Spieler-Notizen zeigen“, Deckkraft in den Moduleinstellungen. Andere Spieler sehen fremde private Notizen weiterhin nicht.

## 0.6.21 – 2026-12-02

Performance: Ziehende Wolken laufen jetzt flüssig mit voller Bildrate und bremsen Foundry nicht mehr. Es wird nur noch die Wolkentextur verschoben und nur die sichtbaren Wolken nachgefärbt; Gebietswolken werden nicht mehr ständig neu gezeichnet, die Nebel-Flocken schweben nicht mehr einzeln.

## 0.6.20 – 2026-12-02

Vorlagen sind jetzt direkt bei den Werkzeugen: „Ort markieren“ (und Gebiet, Route, Beschriftung) zeigt daneben ein Fenster mit passenden Vorlagen. Vorlage anklicken, dann setzt jeder Klick einen fertigen Marker. „Ohne Vorlage“ öffnet wie bisher den Dialog. Das separate Werkzeug „Vorlage setzen“ entfällt.

## 0.6.19 – 2026-12-02

Fix: Symbole wurden mit neueren Font-Awesome-Versionen (Foundry v13/v14) als Zeichensalat angezeigt. Neu: mitgelieferte Vorlagen in Kategorien (Siedlungen, Wildnis, Abenteuer, Dienste, Gebiete, Wege & Schrift) im Werkzeug „Vorlage setzen“; eigene Vorlagen bekommen beim Speichern eine Kategorie.

## 0.6.18 – 2026-12-02

Ziehende Wolken deutlich sichtbar: Jetzt zieht die ganze Wolkentextur mit dem Wind (Wolkennebel und Gebietswolken), nicht nur die Färbung der Flocken. Standardtempo 0,5 Felder pro Sekunde, einstellbar bis 3. Aufgedecktes bleibt frei, Gipfel stehen still.

## 0.6.17 – 2026-12-02

Neu: Marker-Vorlagen (im Dialog „Als Vorlage“, mit dem Werkzeug „Vorlage setzen“ per Klick platzieren). Ziehende Wolken: das Wolkenmuster zieht mit dem Wind (Tempo in den Einstellungen). Tageszeit: Licht und Schatten folgen der Foundry-Spielzeit – morgens warm, abends orange, nachts blau, Schatten wandern mit der Sonne.

## 0.6.16 – 2026-12-02

Aufgeräumt: toter Code und doppelte Hilfsfunktionen entfernt, README komplett neu geschrieben. Autor jetzt „Ragna“, freigegeben für Foundry v14.

## 0.6.15 – 2026-12-02

Gipfel: Kleine Gipfel bekommen jetzt eine sichtbar weiche Fußkante (mindestens 0,2 Felder, höchstens 30 % des Gipfels), statt wie eine Gratkante zu wirken. Große Gipfel bleiben unverändert.

## 0.6.14 – 2026-12-02

Gipfel auf das Minimum reduziert: An den Fußkanten wird der Berg nur noch weichgezeichnet – kein Dunst, keine Flocken, keine Wolkenformen mehr. Ausgangspunkt, um von hier gezielt aufzubauen.

## 0.6.13 – 2026-12-02

Gipfel: Der Dunst zeichnet jetzt nur noch den Übergang am Fuß weich – etwa so hoch wie die Ausblendung und an steilen Kanten zusätzlich schmaler.

## 0.6.12 – 2026-12-02

Gipfel: Der Dunstschleier über den unteren Flanken ist jetzt deutlich schwächer (45 % statt 80 %) und reicht weniger hoch.

## 0.6.11 – 2026-12-02

Gipfel: Der Fuß blendet jetzt über einen weichen Verlauf aus, und über den unteren Flanken liegt ein Dunstschleier, der zur Wolkendecke hin dichter wird. So steigt der Berg aus dem Dunst auf, statt wie ausgeschnitten zu wirken. Flocken am Fuß haben eine Mindestgröße.

## 0.6.10 – 2026-12-02

Gipfel: Steile Fußkanten bekommen jetzt deutlich weniger Wolken (45° ≈ 40 %, 60° ≈ 25 %, senkrecht ≈ 12 % der vollen Höhe), mit kleineren Wolkenformen und weniger Flocken. Waagerechte Kanten behalten die volle Höhe.

## 0.6.9 – 2026-12-02

Gipfel: Die Wolkenhöhe am Fuß richtet sich jetzt nach dem Winkel der Fußkante – waagerechte Kanten bekommen die volle Höhe, senkrechte nur gut ein Drittel. Steile Flanken bleiben so klar sichtbar.

## 0.6.8 – 2026-12-02

Gipfel: Der Fuß wird jetzt weich ausgeblendet, sodass die echte Wolkendecke darunter durchscheint – kein heller Kragen und kein dunkler Strich mehr. Darüber liegen ein paar Flocken wie in der Decke.

## 0.6.7 – 2026-12-02

Gipfel: Der Wolkenkragen an den Fußkanten richtet sich jetzt nach der Gipfelgröße (etwa ein Fünftel, kleinere Wolken) und verschluckt den Berg nicht mehr. Unterhalb der Fußkante läuft er weich in die Wolkendecke aus.

## 0.6.6 – 2026-12-02

Gipfel neu: Der Berg wird nicht mehr wegradiert, sondern bleibt ganz und scharf; an den Fußkanten schiebt sich ein Kragen aus der Wolkendecke über ihn, nahtlos zur Decke ringsum. Der Schatten liegt jetzt weich direkt am Berg. Ein Klick auf eine Kante oder ihr „+“ schaltet Fuß/Grat um, nur Ziehen am „+“ fügt einen Punkt ein.

## 0.6.5 – 2026-12-02

Neue Wolkentextur: Das Innere von Wolkennebel und Gebietswolken ist jetzt eine zusammenhängende, beleuchtete Wolkendecke in den Farben der Karte. Die Einzelwolken sind weiche Flocken statt Kugeln, damit kein Blasenmuster mehr entsteht.

## 0.6.4 – 2026-12-02

Erkunden: Die Wolken öffnen sich jetzt entlang des Wegs im Tempo des Tokens, statt den ganzen Weg schon beim Losgehen aufzudecken. Pinselstriche und Hexfelder öffnen weiterhin sofort.

## 0.6.3 – 2026-12-02

Fix Erkunden: Beim Bewegen wird jetzt sofort der ganze neue Weg samt Zielfeld aufgedeckt. Vorher deckte das Modul einen Zug zu spät auf (erst nur das Startfeld, im nächsten Zug den vorherigen Weg).

## 0.6.2 – 2026-12-02

Erkunden: In den Token-Einstellungen (Reiter Sicht) gibt es jetzt eine eigene „Aufdeckungs-Reichweite“. Damit deckt z. B. ein Gruppen-Token auf, auch wenn er dem GM gehört; 0 schaltet einen Token ab. Außerdem wird jetzt der ganze Weg aufgedeckt, auch wenn der GM gerade eine andere Szene ansieht.

## 0.6.1 – 2026-12-02

Erkunden: Die Sichtweite wird jetzt pro Szene festgelegt (im Wolkennebel- und im Pinsel-Fenster) statt für die ganze Welt. Achtung: Ein bisher gesetzter Wert muss pro Szene neu eingetragen werden. Gipfel: Mit dem Gipfel-Werkzeug einen Gipfel auswählen und eine Kante anklicken, um sie zwischen Fuß (versinkt in den Wolken) und Grat (bleibt scharf) umzuschalten.

## 0.6.0 – 2026-12-01

Neu: Hexfeld-Pinsel – im Pinsel-Fenster auf Hexfelder (bzw. Felder) umschalten, dann deckt ein Klick genau ein Feld auf oder zu, Ziehen mehrere. Neu: Erkunden durch Bewegung – mit der Einstellung „Erkunden: Sichtweite der Gruppe“ ziehen die Wolken entlang des Wegs von Spieler-Tokens automatisch ab. Nebel-Änderungen werden jetzt nacheinander gespeichert, damit nichts verloren geht.

## 0.5.6 – 2026-12-01

Performance: Schatten werden nur noch einmal weichgezeichnet statt in jedem Frame, die Nebel-Grundfläche braucht keine Masken-Berechnung mehr, die GM-Sicht nutzt einen einzigen Filter für alle Wolken, und Wolken außerhalb des Bildausschnitts werden übersprungen. Die Größenmischung der Wolken ist etwas kleiner.

## 0.5.5 – 2026-12-01

Wolken: Jede Wolke ist jetzt von links oben beleuchtet, große Ballen mischen sich mit kleineren Wolken, und helle Wolkenberge und graue Täler zeichnen sich deutlicher ab. Der Wolkenschatten auf der Karte ist weicher, etwas weiter versetzt und besser sichtbar.

## 0.5.4 – 2026-12-01

Gipfel: Die Kante von Spitze und Flanken ist jetzt sauberer und weicher (feinere Maske, leichte Kantenglättung), statt beim Hineinzoomen treppig und hart zu wirken.

## 0.5.3 – 2026-12-01

Gipfel: Der Fuß löst sich jetzt unregelmäßig in Wolken auf statt mit gerader Kante, einzelne Schwaden hängen an den Flanken, und der Gipfel wirft einen schrägen Schatten über die Wolken. Wolken übernehmen einen leichten Farbstich aus dem Kartenbild, damit sie zur Karte passen.

## 0.5.2 – 2026-12-01

Gipfel überarbeitet: Spitze und Flanken werden jetzt scharf entlang des Umrisses gezeigt, nur der Fuß blendet weich in die Wolken aus. Nebelschwaden nur noch am Fuß, statt des großen Schattenflecks ein kleiner, dezenter Schatten in Form des Gipfels.

## 0.5.1 – 2026-12-01

Gipfel lassen sich nachträglich bearbeiten: mit dem Gipfel-Werkzeug hineinklicken, dann Punkte ziehen, „+“ einfügen, Punkte per Rechtsklick löschen oder den ganzen Gipfel verschieben. Bearbeitungspunkte liegen jetzt über den Wolken (auch bei Gebieten und Routen).

## 0.5.0 – 2026-12-01

Neu: Gipfel über den Wolken. Mit dem Berg-Werkzeug umrandest du einen Gipfel auf dem Kartenbild; liegen Wolken darunter, ragt genau dieses Stück Karte aus der Wolkendecke heraus – mit weichem Rand, Schatten auf den Wolken und Nebelkragen. Ohne Wolken darunter bleibt er unsichtbar. Rechtsklick mit dem Werkzeug löscht einen Gipfel.

## 0.4.8 – 2026-12-01

Fix: Die Wolkenschatten des Nebels waren fast deckend dunkel. Jetzt sind sie weich und dezent, liegen dicht an der Wolkenkontur (etwa ein halbes Feld versetzt) und folgen beim Malen und Wegpusten dem sichtbaren Wolkenrand.

## 0.4.7 – 2026-12-01

Wolken liegen jetzt über Tokens, Markern und Notizen; Marker unter Wolken reagieren für Spieler nicht und fehlen in ihrer Markerliste, bis die Stelle freigelegt ist. Neu: Wolkenschatten auf der Karte, damit die Wolken schweben. Fix: GM-Sicht-Schalter springt nicht mehr zurück und gilt auch beim Pinseln.

## 0.4.6 – 2026-12-01

Deckkraft der GM-Sicht aufgeräumt: Es gibt nur noch eine Welt-Einstellung in den Moduleinstellungen, gleich für alle GMs und alle Wolken. Der Deckkraft-Regler im Pinsel-Fenster entfällt. Hinweis: Der Wert startet nach dem Update wieder bei 30 %.

## 0.4.5 – 2026-12-01

Wolkennebel: Wolken sind jetzt etwa ein Feld groß statt mit der Karte zu wachsen, der Pinsel räumt genau so groß frei wie sein Kreis. Neuer Look mit hellen Wolkenbergen und grauen Tälern statt Watte (auch bei Gebietswolken). Neues Pinsel-Fenster mit Größe, GM-Deckkraft, Rückgängig, Alles bedecken/freigeben.

## 0.4.4 – 2026-12-01

Beim Malen mit dem Nebel-Pinsel gilt jetzt dieselbe Deckkraft wie in der GM-Sicht (einstellbar), statt fast unsichtbarer Wolken. Spieler sehen die Wolken weiterhin immer voll deckend.

## 0.4.3 – 2026-12-01

Fixes: Der Wegwisch-Pinsel erzeugt auf Karten ohne Nebel keine Wolken mehr (Hinweis statt dessen). GM-Sicht ist jetzt wirklich durchscheinend: Die Wolkendecke wird als Ganzes transparent, statt dass sich überlappende Wolken wieder aufaddieren.

## 0.4.2 – 2026-12-01

Neu: GM-Sicht. Umschalter (Auge) macht Gebietswolken und Wolkennebel für den GM durchscheinend, Deckkraft einstellbar; aus = Spielersicht. Beim Malen mit dem Nebel-Pinsel werden die Wolken automatisch fast durchsichtig.

## 0.4.1 – 2026-12-01

Wolkennebel überarbeitet: Der Nebel besteht jetzt aus einzelnen Wolken wie bei den Gebietswolken. Wegwischen lässt die getroffenen Wolken davonziehen, Malen lässt sie hereinrollen, der Rand bleibt wolkig. Rückgängig und „Alles bedecken“ sind ebenfalls animiert.

## 0.4.0 – 2026-12-01

Neu: Wolkennebel – ein Kriegsnebel aus Wolken über der ganzen Karte. Pinsel zum Wegwischen (Wolken wehen davon) und Malen, [ ] für Pinselgröße, Strg+Z, Knopf zum Bedecken/Freigeben.

Fixes: Spieler-Notizen können keine GM-Marker mehr überschreiben; Speichern im Dialog setzt zwischenzeitliche Änderungen nicht mehr zurück; Form bleibt nach Punkt-Ziehen ohne Änderung nicht mehr blass; leere Zahlenfelder werden nicht mehr als leer gespeichert.

## 0.3.5 – 2026-12-01

Fix: Wolken springen beim Wechsel Gerücht → Bekannt nicht mehr erst auf Unbekannt zurück. Der gelichtete Gerücht-Zustand bleibt stabil, Animationen setzen an der sichtbaren Dichte an.

## 0.3.4 – 2026-11-30

Neu: Wolken über unbekannten Gebieten.

Mit der Option „Wolken, solange unbekannt“ (Gebiet bearbeiten → Entdeckung) liegt für Spieler eine wabernde Wolkendecke über dem Gebiet. Bei „Gerücht“ lichten sich die Wolken, beim Aufdecken ziehen sie für alle sichtbar ab. Die Spielleitung sieht durch die Wolken hindurch.

## 0.3.3 – 2026-11-30

Neu: Punkte von Routen, Gebieten und Bogen-Beschriftungen lassen sich nachträglich bearbeiten.

Im Auswahl-Werkzeug: Klick wählt die Form aus und zeigt Griffpunkte · Punkt ziehen verschiebt ihn · „+“ auf einer Kante fügt einen Punkt ein · Rechtsklick auf einen Punkt löscht ihn · erneuter Klick öffnet die Einstellungen.

## 0.3.2 – 2026-11-30

Fix: Routen lassen sich wieder zuverlässig anklicken und bearbeiten – die Trefferzone ist unabhängig vom Zoom mindestens 10 Bildschirmpixel breit, und auch die Beschriftung der Route ist klickbar.

## 0.3.1 – 2026-11-30

Fix: Marker ließen sich nach dem Erstellen im Auswahl-Werkzeug erst nach einem Neuladen anklicken und verschieben.

## 0.3.0 – 2026-11-30

Neu: Kartografen-Optik und Marker als Knotenpunkt.

**Optik**
- 44 einheitliche Symbole, Pin-Formen (Stecknadel, Wappenschild, Raute …) und Abzeichen (Auftrag, Gefahr, Handel …)
- Gebietsstile: Territorium mit weichem Rand, schraffiert, gestrichelt
- Bogen-Beschriftungen, die einer Linie folgen; Schriftarten, Zeichenabstand, Banner-Stil
- Detailstufen: Marker erscheinen je nach Zoom
- Legende mit Kategorien, die jeder Spieler ein- und ausblenden kann

**Knotenpunkt**
- Hover-Karte mit Bild, Kurztext, Aufträgen, Personen und Szene
- Verknüpfte Szene: ansehen oder für alle aktivieren
- Personen vor Ort und Aufträge (offen / erledigt / gescheitert, optional geheim)
- Routen mit Entfernung und Reisezeit
- Spieler-Notizen, privat oder für die Gruppe

Bestehende Marker bleiben unverändert sichtbar.

## 0.2.0 – 2026-11-30

Neu: Entdeckungs-System (Unbekannt / Gerücht / Bekannt / Besucht) mit Ankündigung für alle Spieler. Fix: Marker lassen sich auf Gebieten platzieren.

Hinweis: Das Modul nutzt jetzt einen Socket – nach dem Update die Welt einmal neu starten.

## 0.1.0 – 2026-11-30

Erste Version: Orte (Pins), Gebiete (Polygone) und Beschriftungen auf Karten markieren.
