# KingdomWar

Godot 4 Android-first medieval strategy game. Stage 1 establishes the procedural island world, isometric camera, and terrain selection.

## Requirements
- Godot 4.3
- Android export templates for APK export
- Android SDK / Java 17 for Android builds

## Run
Open this folder in Godot 4.3 and press Play.

## Controls
- Desktop: left mouse drag to pan; mouse wheel to zoom; Q/E to rotate; click terrain to select.
- Android: one-finger drag to pan; pinch to zoom; tap terrain to select.

## Stage 1 scope
Procedural island scenery, sky and fog, directional lighting, vegetation, rocks, mountain ring, animated water shader, ambient particles, camera navigation, and terrain raycast selection.

## Android build
The GitHub Actions workflow exports an ARM64 debug APK and uploads it as the `KingdomWar-Android-APK` artifact. A successful workflow run is required before considering the APK verified.

## Current limitations
This initial procedural art pass uses generated primitive meshes and materials. It is a playable foundation, not final photorealistic production art. Water reflections, detailed sculpted terrain, asset-based foliage, and device-specific performance profiling remain quality-pass work.
