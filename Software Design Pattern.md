# Software Design Pattern

In der Anwendung werden mehrere Design Pattern umgesetzt.

## Factory Pattern

```mermaid
%%{init: {'theme':'forest'}}%%
classDiagram

PluginFactory --> IPlugin
PluginFactory ..|> IPluginFactory : implements
Core --> "0..n" IPlugin

Loader --> "1" IPluginFactory
Loader --> "1" Core

Core --> "1" IPluginFactory





class Loader{
    +loadPlugins()
    +init()
}

class IPluginFactory{
    <<interface>>
    +createPlugin(String className)
}

class Core{
    + List<IPlugin> loadedPlugins
    + IPluginFactory pluginFactory
    + ...
    + Core(plugins, pluginFactory, configuration, initialState, publisher, receiver)
    + ...()
    }


class IPlugin{
    <<interface>>
    +load()
    +unload()
}
```

Im Kern Programmteil wurde eine Factory in der Klasse [PluginFactory](https://github.com/DerBurri/smarthome-bridge/commit/92d95b9b602404d301e60ca55ec0bd73f21b95c4#diff-540f3577cd003d73c4ce87986dec9b8a9904fc15f3dcda31d84c8c4639adaa58) umgesetzt. Die [Loader](https://github.com/DerBurri/smarthome-bridge/commit/92d95b9b602404d301e60ca55ec0bd73f21b95c4#diff-38dfacc66e23f9be8438934e7978d8bd75a9665289d8ed35aed6b278a3745346) Klasse verwendet eine Factory Klasse, um die [IPlugin](https://github.com/DerBurri/smarthome-bridge/commit/92d95b9b602404d301e60ca55ec0bd73f21b95c4#diff-50c18d409e441b9188e15809e03c52c4b1fa00e41fddbc72027f05a46a6e231c) Objekte zu erstellen und an den Kern zu übergeben. Die Verwendung der Factory ermöglicht es, zur Laufzeit Plugins zu laden und zu erstellen. Damit müssen die neuen Plugins nicht im Kern instanziiert werden, sondern die Aufgabe kann durch die Factory durchgeführt werden. Dazu wird über das [IPluginFactory](https://github.com/DerBurri/smarthome-bridge/commit/92d95b9b602404d301e60ca55ec0bd73f21b95c4#diff-ffe57f64aad1e41b9cf1987a9fd33be1bd8b25edb6f50a7a809a7343a4e694e2) eine Instanz der [PluginFactory](https://github.com/DerBurri/smarthome-bridge/commit/92d95b9b602404d301e60ca55ec0bd73f21b95c4#diff-540f3577cd003d73c4ce87986dec9b8a9904fc15f3dcda31d84c8c4639adaa58) an die [Core](https://github.com/DerBurri/smarthome-bridge/commit/92d95b9b602404d301e60ca55ec0bd73f21b95c4#diff-5af001c8aa241046a0047be323eca831b886b2ff2d1160a6e24c2a1b10dc6ef4) Klasse übergeben.

Im aktuellen Zustand gibt es nur eine Art von Plugin, später sollen noch mit einer Vererbungsstruktur feinere Unterteilungen von Plugin Arten durchgeführt werden; beispielsweise in Plugins für Frontends, SmartHome Systemen oder Funktionalitätserweiterungen des Kerns. Dazu würden dann weitere "SubTypePluginFactories" angelegt werden, die ebenso das IPluginFactory implementieren.

Im aktuellen Zustand kann die Loader Klasse, die die Klassendateien der Plugins sucht, nur Plugin.class Dateien laden, die im Java Classpath an der richtigen Stelle liegen. Um die Erweiterung durch unterschiedliche Plugins zu ermöglichen, müsste diese Klasse ebenso umgebaut werden.

PluginFactory:

```java
package pluginmanager;


import java.lang.reflect.InvocationTargetException;

public class PluginFactory implements IPluginFactory {
    public IPlugin createPlugin(String className) throws IllegalAccessException,

     InstantiationException, NoSuchMethodException,
     
      InvocationTargetException, ClassNotFoundException {
        Class<?> clazz = Class.forName(className);
        if (IPlugin.class.isAssignableFrom(clazz)) {
            return (IPlugin) clazz.getDeclaredConstructor().newInstance();
        }
        return null;
    }
}
```

## Dekorierer Pattern

```mermaid
%%{init: {'theme':'forest'}}%%
classDiagram

QueueingBlockUpdater --> "1" BlockUpdater
QueueingBlockUpdater ..|> BlockUpdater : implements
SadBlockUpdater ..|> BlockUpdater : implements
ChunkedBlockUpdater ..|> BlockUpdater : implements
ChunkedBlockUpdater --> "1" BlockUpdater

class BlockUpdater{
    <<interface>>
    +doUpdate(BlockUpdate update)
}

class SadBlockUpdater{
    +SadBlockUpdater()
}

class ChunkedBlockUpdater{
    -BlockUpdater updater
    +ChunckedBlockUpdater(BlockUpdater updater)
    +onChunkload()
}

class QueueingBlockUpdater{
    -BlockUpdater updater
    +QueueingBlockUpdater(BlockUpdater updater)
    +onRedstoneTick()
}
```

Im Minecraft Smarthome werden Zustände von Minecraft-Blöcken geändert, um Outputs zu visualisieren. Daher gibt es im Interface [BlockUpdater](https://github.com/DerBurri/smarthome-bridge/blob/539a999decae7f512d456e631f55386119eb1c9d/plugins/minecraft-plugin/minecraft_adapter/src/main/java/home/smart/minecraft_plugin/minecraft_adapter/api/implement/BlockUpdater.java) eine Methode namens `doUpdate`, die eine BlockUpdate-Instanz mit Informationen wie dem betreffenden Block oder dem neuen Zustand erwartet. Eine Implementierung dieses Interfaces namens [SadBlockUpdater](https://github.com/DerBurri/smarthome-bridge/blob/539a999decae7f512d456e631f55386119eb1c9d/plugins/minecraft-plugin/minecraft_adapter/src/main/java/home/smart/minecraft_plugin/minecraft_adapter/control/SadBlockUpdater.java) implementiert diese Methode und führt beim Aufruf das Update durch. Da Minecraft aber Minecraft ist und Minecraft-Dinge macht, reicht das so nicht aus.

Ein Block-Update wird in der Regel über die Smarthome Bridge ausgelöst. Der entsprechende Aufruf kommt daher aus dem Teil des Minecraft Smarthomes, der für die Netzwerkkommunikation zuständig ist. Es ist sehr wahrscheinlich, dass diese Aufrufe in einem separaten Thread stattfinden und damit nicht synchron zu den sogenannten Ticks des Minecraft Servers sind.

Daher gibt es eine weitere Implementierung von BlockUpdater namens [SadQueueingBlockUpdater](https://github.com/DerBurri/smarthome-bridge/blob/539a999decae7f512d456e631f55386119eb1c9d/plugins/minecraft-plugin/minecraft_adapter/src/main/java/home/smart/minecraft_plugin/minecraft_adapter/control/SadQueueingBlockUpdater.java). Ein Aufruf der `doUpdate` Methode fügt das Update darin nur einer Warteschlange hinzu. Bei jedem Minecraft Tick wird eine weitere Methode namens `doPendingUpdates` aufgerufen, die die gesammelten Updates ausführt und die Warteschlange leert. Zum Ausführen der Updates erwartet der Konstruktor der Klasse mittels Dependency Injection eine weitere Instanz eines BlockUpdaters, die als Attribut gespeichert und beim Abarbeiten der Schlange entsprechend aufgerufen wird.

Neben fehlender Synchronisation muss in Minecraft die Aufteilung der Welt in Chunks (Bereiche) bedacht werden. Nur Chunks im Umkreis von angemeldeten Spielern oder dem Einstiegspunkt der Welt sind geladen. Und nur in geladenen Chunks kann auf Blöcke zugegriffen werden.

Die BlockUpdater-Implementierung namens [SadChunkedBlockUpdater](https://github.com/DerBurri/smarthome-bridge/blob/539a999decae7f512d456e631f55386119eb1c9d/plugins/minecraft-plugin/minecraft_adapter/src/main/java/home/smart/minecraft_plugin/minecraft_adapter/control/SadChunkedBlockUpdater.java) prüft dazu beim Aufruf von `doUpdate` zuerst (mittels eines Objekts, das das kann und per ~~Same Day Delivery~~ Dependency Injection erhalten wurde), ob der betreffende Chunk geladen ist. Ist er das, wird der "Über-Kopf-Pfeil" des Dekorators wieder verwendet und das Update wird ausgeführt. Ist der Chunk nicht geladen, wird es in eine Warteschlange gespeichert, die auf chunkweisen Zugriff ausgelegt wurde. Sobald ein Chunk geladen wird (das wird an anderer Stelle durch einen Observer festgestellt), wird die `doChunkUpdates` Methode mit dem betreffenden Chunk als Parameter aufgerufen und die, für dieses Chunk in der Warteschlange gespeicherten, Updates werden ausgeführt.

Der Einsatz des Dekorierer Patterns an dieser Stelle macht die "Workarounds" um diese Eigenheiten von Minecraft sowohl für die aufrufende Seite als auch die aufgerufene Seite (SadBlockUpdater) transparent. So kann dort der Fokus auf den eigentlichen Aufgaben, nämlich dem Auslösen von Updates beziehungsweise dem Durchführen der Updates an konkreten Blöcken liegen.
