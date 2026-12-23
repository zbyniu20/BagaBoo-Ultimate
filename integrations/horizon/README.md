# Optional age adapter for a separate, authorized integration build

APK 110 omits this plugin, its dependencies and any platform ID. The project is for **Teens and Adults (13+)**. Resolve the jurisdiction and distribution requirements before requesting access. Verify [Meta setup](https://developers.meta.com/vr/documentation/android-apps/ps-setup-kotlin/) and [the response contract](https://developers.meta.com/vr/documentation/android-apps/ps-get-age-category-api/) against the approved SDK.

BagaAge.kt compiles against the unmodified Godot 4.8 Android library and Meta Horizon Platform 0.2.2. A classpath build checks the interface only. To repeat the compilation use JDK 21, Kotlin 2.2.21, the Android 36 platform jar and the following Maven Central artifacts. Extract classes.jar from each AAR into a separate file.

| Artifact | Version |
| --- | --- |
| org.godotengine:godot | 4.8.0.stable |
| com.meta.horizon.platform.sdk:core-kotlin | 0.2.2 |
| com.meta.horizon.platform.sdk:user-age-category-kotlin | 0.2.2 |
| org.jetbrains.kotlinx:kotlinx-coroutines-core-jvm | 1.9.0 |

```sh
kotlinc -jvm-target 17 -cp "$ANDROID_HOME/platforms/android-36/android.jar:godot.jar:core.jar:user.jar:kotlinx-coroutines-core-jvm-1.9.0.jar" -d bridge.jar BagaAge.kt
```

For runtime testing, package a Godot v2 plugin with Gradle, depend on the age AAR and the Android coroutines dispatcher, include transitive serialization dependencies and register the plugin as `org.godotengine.plugin.v2.BagaAge` with class `game.bagaboo.horizon.BagaAge`. Provide `bagaboo.horizon.application` as a local Android string resource with the approved application ID. Never add an app secret. Do not copy integration settings into public code. The current non-Gradle export cannot load a jar by itself.

The Godot client requests a code on session start and retries failures. It discards stale callbacks. Version 0.2.2 exposes ageCategory and JSON. The new detailed field is read opportunistically. Its day-one payload and casing require hardware verification. Check cold start, service disconnect, resume, invalid app ID, SDK error and account switches with platform test users. A positive age signal alone never unlocks a room. No identity API, reporting callback or consent verification is provided by this adapter.
