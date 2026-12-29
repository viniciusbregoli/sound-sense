# SoundSense firmware

The [Flutter app](../README.md) relays a WebSocket event from one ESP32 to an HTTP endpoint on the other. Both boards use the same [PlatformIO project](platformio.ini). Each environment compiles its own sketch.

| Environment | Source | Role |
| --- | --- | --- |
| `doorbell` | [main.cpp](src/doorbell/main.cpp) | Broadcasts `heartbeat` and the one-time `campainha` event at `/ws` |
| `alert` | [main.cpp](src/alert/main.cpp) | Turns on the LED on GPIO 2 when the phone requests `/led` |

## Build both targets

Install PlatformIO Core. From the repository root, create a local configuration on the first run.

```sh
cd firmware
cp -n include/wifi_config.example.h include/wifi_config.h
```

Set `ssid` and `password` in the ignored `include/wifi_config.h`. Keep network details out of the example file. Run `pio run` to build both targets.

## Flash one board at a time

Connect the doorbell board and run the following commands.

```sh
pio run -e doorbell -t upload
pio device monitor -e doorbell
```

Record the IP address, close the monitor and connect the alert board.

```sh
pio run -e alert -t upload
pio device monitor -e alert
```

Both monitors use 9600 baud. Set the WebSocket and HTTP addresses in [devices.dart](../lib/devices.dart) to match the boards. Open the app and tap **Campainha** to start receiving heartbeats.

The [original firmware revision](https://github.com/viniciusbregoli/soundsense-esp32/commit/b18922932141edfa74c163a6d1ccf4e8d6a9fb66) used two sketches in the same source folder. The environment filters here let you keep both in place.

## Check the build without hardware

From `firmware/`, run `./test/build.sh`. It builds both targets in a temporary directory with blank Wi-Fi settings and checks that each board has a firmware binary.
