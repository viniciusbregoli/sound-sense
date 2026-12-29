# SoundSense

A Flutter prototype that makes a doorbell visible. When the app receives a ring from one ESP32, it displays **Campainha tocada** on the phone and asks a second ESP32 to turn on an LED.

<p>
  <img src="docs/home.png" width="300" alt="Minha casa home screen with the Campainha button and two sensor buttons">
  <img src="docs/add.png" width="300" alt="Device discovery dialog with Bluetooth and Wi-fi options">
</p>

These Flutter widget captures show the initial screen and the **+** menu without hardware attached. The readings and device count in the orange panel are fixed examples.

## How it works

```mermaid
flowchart LR
    bell["Doorbell ESP32"] -- "WebSocket /ws<br/>heartbeat every 1 s, campainha" --> app["SoundSense app<br/>(Flutter)"]
    app -- "HTTP GET /led" --> led["Alert ESP32"]
    app -- "dialog: Campainha tocada" --> user(("User"))
    led -- "LED on GPIO 2" --> user
```

Connect the phone and both boards to the same Wi-Fi network.

1. The [doorbell](firmware/src/doorbell/main.cpp) sends `heartbeat` once a second over WebSocket at `/ws`.
2. Tap **Campainha** in the [Flutter app](lib/devices.dart) to connect. The button turns green and returns to orange after five seconds without a message.
3. On `campainha`, the phone requests `GET /led` on the [alert board](firmware/src/alert/main.cpp), then shows a dialog. The alert board turns on GPIO 2 and responds with `LED ligado`.

**Prototype limitation** · The doorbell drives GPIO 2 high at startup and sends the ring only once per boot. A phone that connects later can receive heartbeats and still miss the ring. There is no physical button handler yet.

The Bluetooth screen can scan for nearby devices and show a local notification when a subscribed characteristic changes. The Wi-Fi device list contains sample entries.

## Set up the boards

Follow the [firmware instructions](firmware/README.md) to build and flash each board separately. Copy the IP addresses from the serial monitors into [lib/devices.dart](lib/devices.dart) before starting Flutter.

## Run the app

From the repository root, run the Flutter commands below.

```sh
flutter pub get
flutter run
```

### Debug builds

Flutter 3.24.5 reports competing `Expanded` widgets when rendering the home screen in a widget test. [MyApp](lib/main.dart) wraps `Devices` in `Expanded`, and [Devices](lib/devices.dart) returns another `Expanded`. The screens above rendered during that test. The hardware connection was outside its scope.
