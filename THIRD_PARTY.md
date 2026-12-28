# Runtime and tools

Godot Engine, copyright Godot Engine contributors, Juan Linietsky and Ariel Manzur.
[MIT license and notices](https://godotengine.org/license/). The input action map
is generated with Godot 4.8 OpenXRActionMap.create_default_action_sets().
Include the engine and bundled dependency notices in distribution builds.

The game art and synthesized sounds in this game are generated from project
sources. Blender is a production tool. No source game files or screenshot are bundled.

The Quest test build uses the official Khronos OpenXR Android loader 1.1.65.
The build imports the ARM64 library and its license from Maven Central. Notices
are packaged in assets/licenses/Khronos.txt and assets/licenses/Godot.txt.
The Godot 4.8 stock Android template supplies icons and Android resource IDs.
The custom launcher artwork is in game/assets/icon.svg.

The optional Python session server and network tests depend on
[websockets 16.0](https://pypi.org/project/websockets/16.0/) (BSD-3-Clause).
The Quest APK does not contain this package. The optional PC kit bundles its Python sources with the original BSD license at server/websockets/LICENSE.

## Quest 101 profiles

- [Godot OpenXR Vendors 5.2.1](https://github.com/GodotVR/godot_openxr_vendors/releases/tag/5.2.1-stable). Both builds use the GDExtension subset installed by `tools/xr66.py` from the pinned archive.
- [Godot WebRTC Native 1.2.2](https://github.com/godotengine/webrtc-native/releases/tag/1.2.2-stable). The itch build uses the ARM64 extension and the bundled license notices, including libdatachannel and usrsctp. See `tools/rtc83.py` and `tools/itch82.py`.
- PeerJS Server (`peer` 1.0.2) and PulseAudio run locally for integration tests only. Neither server is included in the APK.
