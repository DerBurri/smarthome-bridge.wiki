# Refactoring

## Code Smells

### Zu lange Methode

In der Klasse [SadMinecraftCommandArgumentParser](https://github.com/DerBurri/smarthome-bridge/blob/2907242c0c1bd41d937f7d6ff7341cafe2304bb5/plugins/minecraft-plugin/minecraft_adapter/src/main/java/home/smart/minecraft_plugin/minecraft_adapter/control/SadMinecraftCommandArgumentParser.java) ist die Methode `extractBlockIdentifier` mit einem 40 Zeilen langen Body (ohne Leerzeilen) relativ lang und unübersichtlich.
