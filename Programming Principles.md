Programming Principles
======================

SOLID
-----

- **S** - Supercode, der offen ist für Erweiterungen.
- **O** - Oma, die keine Angst vor Änderungen hat.
- **L** - Lachendes Interface, das sich nicht ernst nimmt.
- **I** - Inversion of Control: Wenn du denkst, du hast die Kontrolle, aber es ist nur ein IoC-Container.
- **D** - Dependency Injection: Die Kunst, Abhängigkeiten in deine Code-Party einzuladen.


### Single Responsibility Principle

Nach dem Single Responsibility Principle soll eine Klasse nicht zu viele Verantwortlichkeiten aufweisen.


In unserem Programmentwurf wurde das Single Responsibility Principle in Commit [Configuration Commit](https://github.com/DerBurri/smarthome-bridge/commit/741bc5e5bccf22525ae1ef67f4d1b8da208c490b) in der Klasse Configuration umgesetzt.

Jede Klasse der Configuration Architektur hat eine oder höchstens 2 Funktionen.


#### Klasse Configuration

Das Klassenkonstrukt um Configuration ist in mehrere Subklassen aufgebaut, die alle einzelne Aufgaben übernehmen.

Die Klasse Configuration hat die Aufgabe die Konfiguration bereitzustellen, sie implementiert die Schnittstelle zu anderen Programmteilen an über die Plugin Schnittstelle des Kerns. Dies macht sie indem sie das Interface "IConfiguration" implementiert.

Die Aufgabenteilung durch das Single Responsibility Prinzip wird dadurch erreicht, dass Funktionalitäten wie das Speichern der Configuration auf dem Dateisystem und das Laden der jeweiligen Konfiguration in einzelne Klassen ausgelagert wurden. Ebenso wurde die Datenhaltung der Konfiguration in einem Baum in einer extra Klassenstruktur ausgelagert.


```java
class Configuration{}


```

```mermaid
classDiagram

Configuration --> "1" ConfigMap
Configuration --> "1" ConfigurationSerializer
Configuration --> "1" ConfigurationDeserializer
Configuration ..> IConfiguration : implements
Configuration ..> IPlugin : implements
ConfigMap --> "0..n" ConfigKey
ConfigMap --|> ConfigTree
ConfigKey --|> ConfigTree

class ConfigTree{
    +member
}

class Configuration{  
    +configPath:File
}

class IConfiguration{
    <<interface>>
    +getConfiguration()
    +setConfigKey(key:String, value:String)
    +getConfigKey()
}

class ConfigMap{
    +member
}

class ConfigTree{
    +member
}
```

### Open-Closed Principle

![Alt](/images/open-closed.png)

Durch das 'IPlugin' Interface im Kernteil unserer Anwendung wird das Open-Closed Principle umgesetzt.
Da das 'IPlugin' Interface die load Methode bereitstellt, die von jedem Kernplugin implementiert wird. Durch die Implementierung der Load Methode in jedem Kernplugin, wird sichergestellt dass jedes Plugin seine eigene Initialisierung durchführen kann, ohne dass bestehender Code der 'Loader' oder 'Core' Klasse verändert wird.

```java

package pluginmanager;


public interface IPlugin {

    void load(ICore core);

    void unload();

    void receiveNotification(String message);

    String getName();

}
```

Wird die Load Methode aufgerufen initialisiert sich jedes Kernplugin selbst mit einer angepassten Loadmethode.

### Liskov Substitution Principle

In der `Configuration`Klassenhierachie, die bereits in [Klasse Configuration](#klasse-configuration) beschrieben wurde, wird das Liskovo Substituion Principle umgesetzt. Der Commit in der das Liskov Substitution Principle umgesetzt wurde ist der gleiche wie der Commit in dem das Single Responsibility Principle umgesetzt wurde.

Die Klassen `ConfigMap` und `ConfigKey` erben von der Klasse `ConfigTree`. Die einzelnen Klassen haben dabei folgende Funktion.

1. Basisklasse ConfigTree: Die abstrakte Klasse ConfigTree stellt die Basisklasse dar. Sie definiert eine gemeinsame Schnittstelle für verschiedene Arten von Konfigurationsknoten.

2. Abgeleitete Klasse ConfigMap: Die Klasse ConfigMap erweitert die Basisklasse ConfigTree. Sie fügt eine spezifische Implementierung hinzu, um eine Konfigurationsstruktur als Map von Schlüssel-Wert-Paaren darzustellen. Sie stellt die Methode getConfigSubmap bereit, um eine Teilmenge der Konfigurationsmap als neue ConfigMap abzurufen, und die Methode getConfigKey, um einen spezifischen Konfigurationsschlüssel als ConfigKey abzurufen.

3. Abgeleitete Klasse ConfigKey: Die Klasse ConfigKey erweitert ebenfalls die Basisklasse ConfigTree. Sie repräsentiert einen einzelnen Konfigurationsschlüssel mit einem Wert.

Zusammenfassend lässt sich sagen, dass das gezeigte Codebeispiel das Liskov-Substitutionsprinzip einhält, da die abgeleiteten Klassen die Verträge der Basisklasse einhalten und deren Funktionen erweitern, ohne das erwartete Verhalten zu ändern.
### Interface Segregation Principle

Die im Abschnitt "[Dekorierer Pattern](#Dekorierer Pattern)" beschriebenen Klassen [SadQueueingBlockUpdater](https://github.com/DerBurri/smarthome-bridge/blob/539a999decae7f512d456e631f55386119eb1c9d/plugins/minecraft-plugin/minecraft_adapter/src/main/java/home/smart/minecraft_plugin/minecraft_adapter/control/SadQueueingBlockUpdater.java) und [SadChunkedBlockUpdater](https://github.com/DerBurri/smarthome-bridge/blob/539a999decae7f512d456e631f55386119eb1c9d/plugins/minecraft-plugin/minecraft_adapter/src/main/java/home/smart/minecraft_plugin/minecraft_adapter/control/SadChunkedBlockUpdater.java) implementieren beide das [BlockUpdater](https://github.com/DerBurri/smarthome-bridge/blob/539a999decae7f512d456e631f55386119eb1c9d/plugins/minecraft-plugin/minecraft_adapter/src/main/java/home/smart/minecraft_plugin/minecraft_adapter/api/implement/BlockUpdater.java) Interface. Beide besitzen jedoch noch eine weitere Schnittstelle, da auf Minecraft-Ticks beziehungsweise Chunk Load Events reagiert werden muss. Wären die entsprechenden Methoden im BlockUpdater Interface deklariert, würde das Dekorierer Pattern so nicht mehr funktionieren, da jede Implementierungen auf Ticks und Chunk Loads reagieren müsste. Stattdessen sind diese Methoden daher in eigenen Interfaces namens [RedstoneTickListener](https://github.com/DerBurri/smarthome-bridge/blob/539a999decae7f512d456e631f55386119eb1c9d/plugins/minecraft-plugin/minecraft_adapter/src/main/java/home/smart/minecraft_plugin/minecraft_adapter/api/call/RedstoneTickListener.java) und [ChunkLoadListener](https://github.com/DerBurri/smarthome-bridge/blob/539a999decae7f512d456e631f55386119eb1c9d/plugins/minecraft-plugin/minecraft_adapter/src/main/java/home/smart/minecraft_plugin/minecraft_adapter/api/call/ChunkLoadListener.java) deklariert. So kann der aufrufende Code ([SadMinecraftEventUnpacker](https://github.com/DerBurri/smarthome-bridge/blob/539a999decae7f512d456e631f55386119eb1c9d/plugins/minecraft-plugin/minecraft/src/main/java/home/smart/minecraft_plugin/minecraft/control/SadMinecraftEventUnpacker.java)) mit dem jeweils benötigten Interface arbeiten und hat keine unnötig starke Kopplung an andere involvierte Mechaniken wie BlockUpdates.
### Dependency Inversion principle

Das Dependency Inversion Principle wird im Kernteil des Porgammes durch die Verwendung von Interfaces durchgesetzt. 

Desweiteren wird das Inversion of Control (IoC) Muster verwendet.

#### Abhängikeit von abstrakten Schnittstellen

Anstatt Abhängigkeiten zu Implementierungen einer Klasse zu haben, hat die Klasse [Core](https://github.com/DerBurri/smarthome-bridge/commit/6a3570be04b17379ddcd349504a7fa4352c172f1#diff-5af001c8aa241046a0047be323eca831b886b2ff2d1160a6e24c2a1b10dc6ef4) nur Abhängigkeiten zu abstrakten Schnittstellen um das Dependency Inversion Principle umzusetzen.

Die Klasse Core hat eine Abhängigkeit von der abstrakten Schnittstelle IConfiguration. Statt direkt eine konkrete Implementierung von IConfiguration zu instanziieren, wird die konkrete Implementierung über den Konstruktor als Abhängigkeit übergeben. Dadurch hängt Core nicht von einer spezifischen Implementierung ab, sondern von der abstrakten Schnittstelle.
Die Klasse Core hat auch eine Abhängigkeit von der abstrakten Schnittstelle IPluginFactory. Auch hier wird die konkrete Implementierung über den Konstruktor als Abhängigkeit übergeben, anstatt direkt eine spezifische Implementierung zu instanziieren.
Die Klasse Core hat ebenfalls Abhängigkeiten von den abstrakten Schnittstellen IPublisher und IReceiver. Auch hier werden die konkreten Implementierungen über den Konstruktor als Abhängigkeiten übergeben.

Die Abhängigkeit von abstrakten Schnittstellen wird auch in beide Richtungen verwendet, durch die Implementierung des ICore Interfaces kann die Core auch von anderen Plugin Loadern verwendet werden.

```mermaid
classDiagram
    class Core {
        + IConfiguration configuration
        + List<IPlugin> loadedPlugins
        + IPublisher publisher
        + IReceiver receiver
        + IPluginFactory pluginFactory
        + ApplicationState appState
        --
        + Core(plugins, pluginFactory, configuration, initialState, publisher, receiver)
        + getConfiguration()
        + run()
        + getCore()
        + setState(state)
        + getState()
        + getPublisher()
    }
    interface IConfiguration
    interface IPlugin
    interface IPluginFactory
    interface IPublisher
    interface IReceiver
    Core --|> IConfiguration
    Core --|> IPlugin
    Core --|> IPluginFactory
    Core --|> IPublisher
    Core --|> IReceiver
```

#### Inversion of Control (IoC):

Die Klasse Core nimmt die abhängigen Objekte 

- `plugins`
- `pluginFactory`
- `configuration`
- `publisher`
- `receiver`

im Konstruktor entgegen. Dadurch wird die Kontrolle über die Erstellung und Bereitstellung dieser Objekte an den aufrufenden Code (den sogenannten "Inversion of Control Container" oder "IoC Container") übergeben.
Durch die Verwendung eines IoC Containers wird die Erstellung der abhängigen Objekte zentralisiert und die Abhängigkeiten zwischen den Komponenten des Systems werden entkoppelt. Dadurch wird die Flexibilität, Erweiterbarkeit und Austauschbarkeit des Systems verbessert.
Der Inversion of Control Container ist im Falle des Kernteils des Smarthome Bridge Projektes die `Loader` Klasse. Sie stellt die Objekte bereit, die in der Core Klasse verwendet werden.
Im aktuellen Zustand des Projektes werden Basisfunktionalitäten wie Nachrichtenaustausch und Configuration direkt per Objekt übergeben und von der Loader Klasse instanziiert. In den nächsten Schritten sollen nur noch die Plugins übergeben werden, die von der Loader Klasse initialisiert werden. Es werden jedoch nur Interfaces übergeben um eine lose Kopplung zu gewährleisten und nicht von konkreten Implementierung beispielsweise der PluginFactory abhängig zu sein.

