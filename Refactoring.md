# Refactoring

## Doppelter Code

In der Klasse [SadMinecraftCommandArgumentParser](https://github.com/DerBurri/smarthome-bridge/blob/2907242c0c1bd41d937f7d6ff7341cafe2304bb5/plugins/minecraft-plugin/minecraft_adapter/src/main/java/home/smart/minecraft_plugin/minecraft_adapter/control/SadMinecraftCommandArgumentParser.java) wird in der Methode `extractStateType` ein String zu einem int konvertiert. Dasselbe wurde in der Methode `extractBlockIdentifier` mehrfach getan und daher bereits in eine Methode `parseInt` ausgelagert. `extractStateType` verwendet diese nicht und hat in der Dopplung dieses Codes auch noch einen Fehler eingebaut, indem die falsche Exception abgefangen wird um auf nicht konvertierbare Strings zu prüfen.

### Zusammenführen des Codes

`extractStateType` wurde so umgeschrieben, dass es die Methode `parseInt` verwendet. Da das verwenden eines OptionalInt in `extractStateType` als sinnvoller als ein Optional\<Integer> erachtet wurde, wurde zusätzlich die Methode `parseInt` und deren Aufrufe in `extractBlockIdentifier` entsprechend geändert.

## Zu lange Methode

In der Klasse [SadMinecraftCommandArgumentParser](https://github.com/DerBurri/smarthome-bridge/blob/5b056084f5ef1f6bbf17202df93fd476d32bf559/plugins/minecraft-plugin/minecraft_adapter/src/main/java/home/smart/minecraft_plugin/minecraft_adapter/control/SadMinecraftCommandArgumentParser.java) ist die Methode `extractBlockIdentifier` mit einem 40 Zeilen langen Body (ohne Leerzeilen) relativ lang und unübersichtlich.
