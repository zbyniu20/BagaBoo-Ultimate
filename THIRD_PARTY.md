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
