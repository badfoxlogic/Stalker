# TODO

## Development workflow
- Never use a shared-desktop screenshot or screen capture to inspect gameplay, character animation, camera placement, or rendering. Diagnose these issues from source code, imported rig data, animation tracks, transform measurements, and deterministic runtime tests. Do not repeat screenshot-based visual checks unless explicitly requested.

## Player animation and camera
- [x] Isolate the player's idle animation library, disable idle root-motion and upper-body/head transform tracks, and attach the first-person camera to the `mixamorig_Head` facial surface. Verify the entire 2.5-second idle cycle with deterministic runtime samples.

## Startup and scene flow
- [x] Launch the project through the main menu and verify the Start button switches the active scene to the battlefield with the player body, head camera, survival HUD, weapon HUD, AK-74M, and AK-12 initialized.

## Weapon fire feedback
- [x] Attach a timed emissive muzzle flash and light pulse to the imported AK-74M and AK-12 muzzle positions, play the rifle shot audio on every fired round, and verify both weapons through deterministic runtime checks.
