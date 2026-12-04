# Secbird Battery (Noctalia v5)

Batterie-Symbol für Razer-Mäuse in der Leiste, gespeist aus `secbird battery`.

## Installation

    mkdir -p ~/.local/share/noctalia/plugins
    cp -r secbird-battery ~/.local/share/noctalia/plugins/
    noctalia msg plugins enable sven/secbird-battery

Danach in den Einstellungen bei der Leiste "Widget hinzufügen" und "Secbird Battery" wählen,
oder in der Konfiguration:

    [widget.mouse_battery]
    type = "sven/secbird-battery:battery"

und `mouse_battery` in die gewünschte Widget-Liste der Leiste eintragen.

## Bedienung

- Linksklick: sofort neu abfragen
- Mittelklick: Widget-Einstellungen
- Rot: Akku unter der Warnschwelle
- Ausgegraut: Maus nicht erreichbar (letzter bekannter Wert)
- IPC: `noctalia msg plugin sven/secbird-battery:battery all refresh`
