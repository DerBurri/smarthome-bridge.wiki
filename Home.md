# Advanced Software Engineering Smarthome Bridge

- [Advanced Software Engineering Smarthome Bridge](#advanced-software-engineering-smarthome-bridge)
  - [Authors](#authors)
- [Einleitung](#einleitung)
  - [Software Design Core](#software-design-core)

## Authors

Maximilian Burr + Cedrick Becker

# Einleitung

Eine Smarthome Bridge, ermöglicht es verschiedene Smarthome Systeme unterschiedlicher Hersteller durch Plugins anzubinden. Dies bedeutet, dass die Benutzer dieser Bridge die Freiheit haben Geräte unterschiedlicher Marken und Modelle miteinander zu verbinden. Dadurch kann ein nahtloses Smarthome-Erlebnis geschaffen werden und hilft den Dschungel an am Markt erhätlichen Systemem etwas zu lichten. Die Smarthome Bridge bietet durch die Plugin Funktionalität eigene Möglichkeiten ein Frontend anzubinden. Dazu bietet die Bridge ein Interface an, was von anderen Programmteilen implementiert werden kann, um an die Bridge anzukoppeln.


## Software Design Core

The UML Design

```mermaid
classDiagram

Loader --> Core : creates
Loader ..> ICore : communicates
Core "1" --> "0..n" IPlugin : communicates
Loader --> Plugin1 : creates
Loader --> Plugin2 : creates
Core ..|> ICore : implements
Plugin1 ..|> IPlugin : implements
Plugin1 --> EventBus
Plugin2 ..|> IPlugin : implements
EventBus ..|> IPublisher : implements
EventBus ..|> IReceiver : implements
Loader --> EventBus : creates

class Core{
 +dummy()
}

class ICore{
    <<interface>>
    +run()
    +getCore()
}

class IPlugin {
    <<interface>>
    +load()
}

class Loader {
    +ICore core
}

class IPublisher {
+dummy()
}

class IReceiver {
  +dummy()
}


class EventBus {
  +dummy()
}


```

