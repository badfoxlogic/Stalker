# TODO

## Development workflow
- Never use a shared-desktop screenshot or screen capture to inspect gameplay, character animation, camera placement, or rendering. Diagnose these issues from source code, imported rig data, animation tracks, transform measurements, and deterministic runtime tests. Do not repeat screenshot-based visual checks unless explicitly requested.

## Player animation and camera
- [x] Isolate the player's idle animation library, disable idle root-motion and upper-body/head transform tracks, and attach the first-person camera to the `mixamorig_Head` facial surface. Verify the entire 2.5-second idle cycle with deterministic runtime samples.
- [x] Restore the current animation pose before each spine/neck/head look update so camera pitch never accumulates on the previous frame. Verify 120 repeated updates at neutral, upward, and downward pitch across idle, walk, run, and crouch-walk clips.
- [x] Disable the imported idle animation's thigh, knee, foot, and toe transform tracks so the standing lower body remains stationary while walk/run locomotion tracks remain active. Verify all 151 samples across the complete idle cycle.
- [x] Add a spherical third-person inspection orbit that rotates independently of the player, preserve first-person mouse look on the player, and support zooming to 0.65 metres. Verify both input modes, orbit yaw/pitch, and zoom limits through deterministic runtime tests.
- [x] Keep the live 3D player pose in a transparent centre, draw the rotating cardinal compass only on its outer ring, and preserve condition and damage feedback.
- [x] Apply back-face culling to all imported player body, face, and first-person hand surfaces, including the compass preview and shadow proxy. Verify every surface material through deterministic runtime checks.

## Startup and scene flow
- [x] Launch the project through the main menu and verify the Start button switches the active scene to the battlefield with the player body, head camera, survival HUD, weapon HUD, AK-74M, and AK-12 initialized.

## Weapon fire feedback
- [x] Attach a timed emissive muzzle flash and light pulse to the imported AK-74M and AK-12 muzzle positions, play the rifle shot audio on every fired round, and verify both weapons through deterministic runtime checks.

## Soldier awareness, equipment, and movement
- [x] Add a two-point trench patrol, 28-metre forward-view player detection, 55-metre player gunfire awareness, last-known-position pursuit, 10-metre aim-ready engagement stance, and a neutralized stop. Verify every state transition with deterministic runtime checks.
- [x] Mount the imported AK-74M to each soldier's right-hand bone with shared PBR material, palm-aligned grip, muzzle marker, and the imported one-shot 0.633-second `shoot` clip. Verify both weapon mounts, aim alignment, and firing animation through deterministic transform checks.
- [ ] Connect NPC weapon-fire timing, muzzle feedback, audio, and player damage.
- [ ] Add ragdoll death physics for neutralized soldiers.
