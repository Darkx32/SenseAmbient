# SenseAmbient

[Português](README.md) | **English**

Interactive sensory application built with **Godot Engine 4.7** targeting mobile devices. The project brings together themed screens that explore different emotional states through procedural visuals, particles, ambient audio, and touch interactions.

---

## Screens & Experiences

Users navigate between screens by swiping horizontally:

1. **Joy (`joyScreen`)**
   - Procedurally generated grass terrain using `TileMapLayer` with flower and rock variations.
   - Tapping the screen spawns flower bursts (`GPUParticles2D`) paired with sound effects and ambient music.

2. **Sad (`sadScreen`)**
   - Nighttime cityscape with oscillating lights, ambient music, and continuous rain audio.
   - Tapping triggers a procedural lightning bolt (`Line2D`) with a screen flash, followed by a delayed thunder sound and haptic vibration.

3. **Anxiety (`anxietyScreen`)**
   - Paper-like background where each tap draws a procedural tangle of lines progressively in real time, accompanied by paper sound effects and vibration.

4. **Relax (`relaxScreen`)**
   - Soft bubbles spawn within a safe area (avoiding rounded phone corners) to be popped with sound and particles.
   - After popping between 30 and 50 bubbles, a chaotic event fills the screen with many bubbles at once until all of them are popped, then returns to the normal pace.

---

## Architecture

- **`scripts/main.gd`**: manages the horizontal carousel (`ScreenContainer`), handles swipe gestures (`InputEventScreenDrag`) with edge resistance, smooth `Tween` transitions, audio/state activation (`selected`), and tap dispatching (`on_tap`) exclusively to the active screen.
- **Independent screens**: each screen implements `on_tap(local_position)`, `selected(is_selected)`, and `clear()`, cleaning up particles, audio players, and animations when switching pages.

### Folder Structure

```text
├── addons/      # Project plugins
├── assets/      # Sprites, audio, fonts, and visual resources
├── prefabs/     # Reusable scenes (particles, lights, and sound effects)
├── scenes/      # Main scene (main.tscn) and themed screens
├── scripts/     # GDScript files for screens and effects
└── shaders/     # Custom shaders
```

---

## How to Run

1. Open the project in **Godot Engine 4.7** (or a compatible newer version).
2. Run the main scene (`scenes/main.tscn`) — mouse-to-touch emulation is enabled in `project.godot` for desktop testing.
3. To build the Android APK, use the **Android** export preset configured in `export_presets.cfg`.
