STALKER: 2030 — experimental first-person prototype

Engine: Godot 4.8 Stable
Renderer: Compatibility (OpenGL 3.3)
Language: GDScript

Launch:
- Double-click Play.bat to run the current main menu and battlefield flow.
- Double-click PlayCity.bat to launch the standalone Pripyat-inspired city panorama.
- Double-click Editor.bat to open the project in the Godot editor.
- The launch scripts first look for ..\GODOT\Godot_v4.8-stable_win64.exe relative to the project directory, then use ..\..\TOOLS\Godot_4.8\Godot_v4.8-stable_win64.exe as the alternate installation path.

Audio output startup:
- The main menu checks AudioServer.get_driver_name() and AudioServer.get_output_device_list() during startup.
- If the active driver is Dummy or no output devices are detected, a blocking audio warning appears before the startup splash screens.
- The warning screen is displayed entirely in Russian, regardless of the selected menu language.
- It explains that the game will run without sound and asks the player to connect speakers/headphones or resolve the output-device problem.
- Enter, Escape, or Continue Without Sound proceeds to the startup splash screens. Restoring audio requires fixing the device and restarting the game.
- The warning is checked once per game process. Returning from gameplay to the main menu does not display the warning again.

Startup splash screens:
- Two localized title cards appear after the audio warning, or immediately when audio output is available.
- Each card remains visible for 3.2 seconds. Enter, Escape, or any mouse button immediately starts a 0.32-second fade-out.
- The same fade-out runs when a card's display timer expires. The next card fades in, and the second card opens the main menu after fading out.
- Repeated input during a transition is ignored. The startup sequence is marked complete after the second card closes.
- Returning to the main menu does not replay the splash screens. Launching the game again starts the sequence from the beginning.

Interface font and language:
- The game interface uses the bundled Roboto Condensed variable font for Latin and Cyrillic text.
- Font file: assets/fonts/RobotoCondensed.ttf.
- Font licence: SIL Open Font License 1.1, included at assets/fonts/OFL.txt.
- Russian and English are selectable from the flag buttons at the upper-right corner of the main menu.
- The selected language is stored immediately in user://settings.cfg and is restored on the next game launch.
- The selected language applies to the main menu, startup splash screens, and all settings categories.
- Flag textures: assets/ui/flag_ru.svg and assets/ui/flag_en.svg.

Settings:
- Graphics: four quality presets, render scale, MSAA, shadows, and fog.
- Audio: master output volume and mute state, applied immediately and saved.
- Controls: keyboard keys and gamepad buttons/axes can be remapped per player action.
- Default keyboard controls: W/A/S/D movement, Left Ctrl crouch, Left Shift sprint, Space jump, right mouse aim, 1/2 weapon selection.
- Default gamepad controls: left stick movement, right stick look, A jump, right shoulder aim, left stick click sprint, D-pad left/right weapon selection.
- Keyboard and gamepad overrides, language, audio volume, mute state, and graphics profile share user://settings.cfg.

Survival status HUD:
- Health, fatigue, and hunger meters are displayed in the lower-left corner and start at 100 points.
- The upper-right HUD window displays a live 3D side view of the player's full soldier model, always facing left.
- The preview renders in its own isolated 3D world and copies every local bone transform from the live 78-bone skeleton, including locomotion, crouch, head and torso pitch, arm IK, and finger contacts.
- The preview root remains fixed in place and keeps its facing direction during jump animations; only the skeletal pose changes.
- The condition ring displays normal skin tone, red fever, blue hypothermia, toxic green poison, or gray-black death.
- Damage calls trigger a white-centered red radial flash at the supplied normalized point over the 3D preview.
- PlayerController.set_survival_status(health, fatigue, hunger) updates the three meters.
- PlayerController.set_character_condition(condition) selects the environmental or medical condition shown by the emblem.
- PlayerController.apply_damage(amount, hit_position) reduces health and triggers the localized damage flash. Setting all three survival values and condition effects is exposed to gameplay systems; passive fatigue and hunger drain rates are not assigned yet.

Gamepad compatibility:
- Gameplay uses Godot InputMap actions and accepts InputEventJoypadButton and InputEventJoypadMotion events.
- Gamepad buttons and analog axes can be reassigned from Settings > Controls.
- Godot 4.8 on Windows uses SDL 3 and the XInput backend, with a documented limit of four connected controllers.
- A DirectInput-only device may require Steam Input or an XInput translation layer before Godot exposes it as a gamepad. The in-game remapper can configure devices that Godot actually detects; it cannot enumerate a device hidden from the engine.

Default graphics:
- Very Low profile is selected by default.
- 3D render scale: 60%.
- MSAA: disabled.
- Dynamic shadows: disabled.
- Environment fog: disabled.
- The selected profile is saved in the Godot user settings.

Graphics profiles:
- Очень низкий: 60%, no MSAA, no dynamic shadows, no distance fog, glow, rain, or smoke.
- Низкий: 75%, no MSAA or dynamic shadows; distance fog and ground mist, 16 smoke particles per emitter, no rain.
- Средний: 85%, 2x MSAA, shadows, fog, glow, 120 rain particles, and 36 smoke particles per emitter.
- Высокий: 100%, 4x MSAA, shadows, fog, glow, 240 rain particles, and 68 smoke particles per emitter.
- The selected profile also controls the Pripyat scene's atmospheric planes, bloom, and CPU particle budgets.

Battlefield controls:
W A S D — movement
Left Ctrl — crouch movement
Left Shift — sprint
Space — jump
Mouse — look around
Right mouse click — toggle aim down sights
1 — select AK-74M
2 — select AK-12
Escape — single-player pause / network return-to-menu dialog
V — cycle single / burst / automatic fire
R — reload active weapon
Left mouse button — fire / capture mouse cursor again

Weapon handling:
- V cycles the active fire mode: single shot, three-round burst, and automatic fire.
- Left mouse button fires while the mouse cursor is captured. The first click after cursor release recaptures the cursor.
- R starts a timed reload for the active weapon. Each rifle retains its own 30-round magazine and 120-round reserve.
- ADS reduces movement speed progressively to 62% of the normal movement speed.
- Each rifle uses its own ADS crosshair profile. The reticle expands with shot spread and contracts as the weapon recovers.
- Single, burst, and automatic fire use different spread growth and recovery behavior. A burst stops when the magazine is empty.
- Camera-origin hitscan shots resolve against world geometry and soldier hitboxes. Soldier head hits deal three times the weapon's base damage; torso and pelvis hits use base damage.
- Confirmed hits display damage feedback above the target and a localized hit confirmation on the player HUD. Neutralized soldiers stop their animation and no longer accept damage.
- Both first-person rifles play a shared generated shot sound and render barrel-attached emissive muzzle flashes with 55 ms light pulses.
- Trench soldiers carry a visible AK-74M mounted to the right-hand bone with its authored PBR material and a muzzle marker. The imported 0.633-second one-shot shoot animation drives the soldier's right wrist and the attached rifle. Soldiers patrol authored waypoints, detect the player within their forward view, hear player weapon reports within 55 metres, pursue the last known position, and enter an aim-ready stance within 10 metres. NPC weapon attacks and ragdoll death physics are not connected yet.
Menu keyboard controls:
- Up/Down arrows move focus through menu buttons and settings controls.
- Enter activates the focused button or opens the focused parameter selector.
- Escape returns from settings to the main menu.
- Escape on the root main menu opens the quit confirmation. Press Escape again to close it.
- The bottom Exit menu item opens the same quit confirmation.
- Enter or Escape continues from the startup audio warning to the splash screens.

Gameplay pause and exit:
- In offline single-player, Escape opens the pause and return-to-menu confirmation and pauses the SceneTree.
- The pause dialog remains responsive while the SceneTree is paused.
- A second Escape or the Continue button closes the dialog and resumes single-player gameplay.
- In a multiplayer session, Escape opens the return-to-menu confirmation without setting SceneTree.paused, so the shared game simulation continues.
- In the multiplayer dialog, Escape closes the dialog without pausing the session. Confirming the return-to-menu action disconnects the local multiplayer peer and opens the main menu.

Project structure:
- scenes/main_menu.tscn — localized startup audio warning, two splash screens, main menu, language picker, and settings.
- scenes/battlefield.tscn — trench battlefield and the current main playable scene.
- scenes/pripyat_city.tscn — separate visual-development scene with an elevated rooftop view of the abandoned city, Ferris wheel, residential towers, civic buildings, and leafless forest.
- scripts/graphics_settings.gd — graphics profiles and persistence.
- scripts/game_settings.gd — language, master audio, keyboard/gamepad InputMap bindings, and settings persistence.
- scripts/main_menu.gd — localized menus, audio warning, language flags, graphics/audio/control settings, input remapping, keyboard navigation, and quit confirmation.
- scripts/weapon_crosshair.gd — weapon-specific ADS reticle geometry, visibility, and spread response.
- scripts/soldier_target.gd — soldier health, head/torso/pelvis hitboxes, damage feedback, and neutralized state.
- scripts/soldier_ai.gd — 28-metre forward vision, 55-metre gunfire awareness, two-point trench patrol, last-known-position pursuit, 10-metre aim-ready engagement, one-shot firing animation contract, and neutralized state.
- scripts/player_controller.gd — smoothed movement aligned with the soldier's anatomical front, relaxed crouch and sprint locomotion, idle lower-body track isolation for a stationary standing pose, face-anchored camera, animation-pose restoration before each distributed spine/neck/head pitch update, torso-anchored two-handed rifle IK with outward elbow poles and bounded torso pitch, camera-aligned ADS, scene-specific clean city panorama camera mode, survival status HUD, single-player pause, and multiplayer return-to-menu confirmation.
- scripts/status_emblem.gd — isolated stationary side-view 3D player pose preview with live skeletal IK synchronization, matching AK-74M/AK-12 weapon transforms and active-slot visibility, condition ring, and localized radial damage flash.
- scripts/battlefield.gd — battlefield geometry, generated PBR environment textures, AI-controlled trench guard and patrol soldier, right-hand AK-74M mounting, and localized gameplay hints.
- scripts/pripyat_city.gd — Pripyat city composition with overcast HDRI lighting, imported 1K modular plaster/window/cornice/base modules, 816 front and 816 side windows, 113 balconies, damaged glazing, panel seams, concrete water streaks, 92 AC units, drainage pipes, roof ventilation, water tanks, antennas, 2K/1K PBR concrete/asphalt/bark/forest-floor textures, tapered trees with radial branches, batched dry-leaf patches, roadway puddles, animated ground mist, smoke, rain, filmic tonemapping, corrected unit-length architectural rods, corrected foreground roof parapet elevations, a 25-metre open observation deck with four steel support legs, a clean downward city panorama view, and a medium-quality city preview profile.
- assets/environment/pripyat/ — six Poly Haven CC0 PBR texture sets for concrete, painted plaster, asphalt, tree bark, forest soil, and dry leaves; building and road maps are 2K, forest maps are 1K, and each set includes albedo, OpenGL normal, roughness, and AO maps; includes the 2K overcast HDRI panorama.
- assets/environment/facades/modular_urban_apartments_facade/ — 1K Poly Haven CC0 glTF modular apartment facade kit with 147 imported modules and 12 PBR texture maps.
- Play.bat — launches the main menu and trench gameplay flow using the Mobile renderer.
- PlayCity.bat — launches the standalone Pripyat city scene using the Mobile renderer.
- PlayGame.bat — launches the original main menu and trench gameplay flow using the Mobile renderer.
- assets/audio/ak_rifle_shot.wav — generated mono 44.1 kHz, 16-bit PCM first-person rifle shot sound.
- assets/fonts/RobotoCondensed.ttf — bundled Latin and Cyrillic interface font (SIL Open Font License 1.1).
- assets/ui/flag_ru.svg and assets/ui/flag_en.svg — language selection flags.
- tools/verify_audio_output_warning.gd — headless verification of the missing-audio warning, both splash screens, and the one-time startup flow across menu reloads.
- tools/verify_menu_settings_runtime.gd — headless verification of persisted language, audio and graphics settings, settings categories, and input remapping.
- tools/verify_pause_dialog_runtime.gd — headless verification of single-player pausing, Escape dialog toggling, and multiplayer non-pausing behavior.
- assets/weapons/ — first-person weapon geometry, PBR material, textures, and view-model anchors.
- assets/characters/ — rigged soldier body and first-person arm view model.
- design/STORY_OUTLINE.md — separate story outline.
- design/WEAPON_ROSTER.md — planned weapon set and imported first-person models.
- design/ASSET_CREDITS.md — third-party asset sources and licences.
- tools/verify_ak74m_runtime.gd — headless validation of both first-person weapons, materials, geometry, orientation, and switching.
- tools/verify_soldier_ai_runtime.gd — headless verification of soldier patrol, visual recognition, gunfire awareness, pursuit, engagement, and neutralized state.
- tools/verify_soldier_weapon_runtime.gd — headless verification of both AK-74M hand attachments, PBR geometry, muzzle alignment, palm contact, and imported aim/shoot animation transforms.
- tools/verify_weapon_runtime.gd — headless validation of ADS shadow configuration, weapon reticles, movement scaling, fire modes, burst length, and ballistic spread.
- tools/verify_combat_runtime.gd — headless validation of hitscan damage, soldier hit zones, magazine consumption, reload timing, and reserve ammunition.
- tools/verify_pripyat_city_runtime.gd — headless validation of city architecture, front and side window modules, facade MultiMesh batching, balconies, damaged glazing, AC units, roof equipment, water tanks, antennas, bark and forest-floor PBR maps, leaf-litter instancing, puddles, rain, fog sheets, smoke emitters, graphics profiles, rod lengths, roof parapet elevations, clean camera visibility layers, and the elevated observation deck panorama.
- tools/verify_player_body_runtime.gd — headless validation of relaxed player and NPC stances, isolated side-view HUD preview, camera motion, ADS, weapon grip alignment, movement, and jumping.
- tools/verify_player_look_stability_runtime.gd — headless verification that 120 repeated look updates at neutral, upward, and downward pitch retain the same spine, neck, and head pose across idle, walk, run, and crouch-walk animations.
- tools/verify_player_idle_stance_runtime.gd — headless verification of stationary thigh, knee, foot, and toe transforms across the complete 2.5-second idle clip and active lower-body motion in the walk clip.

Current first-person weapons:

AK-74M:
- Model by FJH.
- Source: https://sketchfab.com/3d-models/ak-74m-assault-rifle-9084c3bae8224d338103997bc3101480
- Public source mirror: https://github.com/nclamvn/duong-ve-sai-gon-public
- Licence: CC BY 4.0.
- Original source GLB archive: files/source/ak74m_fjh_original.zip.
- Runtime model: assets/weapons/ak74m_fjh_geometry.glb.
- Geometry: 36 mesh nodes, approximately 17,595 triangles, 0.943 m source length.
- PBR textures: 2048x2048 base color, normal, and packed AO/roughness/metallic.
- Material: assets/weapons/ak74m_material.tres.

AK-12:
- Model "AK12 - 3D Model Assault Rifle" by momsboxtv.
- Source: https://sketchfab.com/3d-models/ak12-3d-model-assault-rifle-d431b6b4931743a79536b1308da21c7e
- Public source mirror: https://github.com/Jerry-Hang/steel-front/tree/master/assets/guns
- Licence: CC BY 4.0; author and licence are embedded in the original GLB metadata.
- Original and upstream baked source files: files/source/ak12_momsboxtv_source.zip.
- Runtime model: assets/weapons/ak12_momsboxtv_baked.glb.
- Geometry: 2 mesh nodes, 23,493 triangles, approximately 0.940 m after first-person normalisation.
- Shading: baked vertex colors, displayed with Godot StandardMaterial3D.
- The model is centered and rotated to align its barrel with the weapon attachment. Its direction follows the upper torso while carried and the camera while ADS is active.

Weapon selection:
- Press 1 to select the AK-74M.
- Press 2 to select the AK-12.
- Both weapons share the player, camera, collision, and rigged first-person arms.
- AK-74M first-person length: 0.944 m.
- AK-12 first-person length: 0.940 m.
- The AK-12 view model is rolled around its barrel axis so the magazine faces down and the barrel remains aligned with camera forward.
- Each rifle has its own right-hand and support-hand grip anchors resolved from the triangles of its pistol grip and handguard.
- Both rifles are parented to the separate weapon-pose attachment, not the camera. The active weapon remains aligned with the anatomical hand contacts while the attachment follows the upper torso in hip-fire and the camera in ADS.
- Grip positions are stored in each weapon's local coordinate space and follow the rifle during aiming transitions.

Player body, anatomical hands, and first-person weapons:
- Full-body soldier model: "FREE [Military Soldier] RIGGED" by BAMEN, CC BY 4.0.
- Source: https://sketchfab.com/3d-models/free-military-soldier-rigged-e9c56308a67d4a3db62e914fafa4d198
- Source repository: https://github.com/cktang88/3d-fps
- Original source archive: files/source/soldier_bamen_rigged_source.zip.
- Runtime body: assets/characters/soldier_bamen.glb.
- Body geometry: one skinned soldier mesh with 78 skeleton bones, 11,104 triangles, and 11 material surfaces.
- The same mesh and skeleton provide the visible torso, shoulders, upper arms, elbows, forearms, wrists, hands, fingers, hips, knees, feet, and boots.
- The player body uses relaxed idle, walk, run, sprint, crouch_idle, crouch_walk, jump_start, jump, and jump_land animation clips.
- The player and both battlefield soldiers use the same imported anatomical rig. The player and NPCs use relaxed idle and locomotion clips by default; weapon-ready aim_* clips are not used as their standing or walking poses. A first-person hands mesh is generated from the Soldier_Skin surface and uses the original skin and skeleton bindings.
- The complete player body remains at its anatomical bone scales on render layer 2. In hip-fire mode the camera renders layers 1 and 2; in ADS it renders layer 1 and the isolated skinned hands, leaving the torso and head out of the first-person view.
- The first-person camera is a child of a BoneAttachment3D targeting mixamorig_Head. Its position is anchored to a measured eye-level point on the facial mesh and offset 25 mm outward from the face surface.
- Spine, Spine1, Spine2, Neck, and Head use their imported global rest orientations as the locomotion-stabilization base, so Hips animation does not rotate the head. Mouse pitch is distributed across this chain with weights 0.16, 0.20, 0.24, 0.18, and 0.22; the upper torso contributes 60 percent of the total bend while the neck and head complete the look direction.
- The camera follows the facial surface anchor through head-bone translation and receives the full mouse pitch. In hip-fire mode the weapon attachment follows the upper-torso pitch and the animated hand contacts, without being driven by the camera. During ADS it smoothly aligns its orientation with the camera while keeping the weapon pivot near the anatomical shoulder position. The camera near plane is 0.015 m.
- Both rifle grips are positioned against the proximal finger-bone centers of the animated soldier hands. The weapon model retains its authored scale and base orientation.
- The right palm anchors the pistol grip. The left shoulder, upper arm, and forearm chain solves toward the support-hand grip on the handguard.
- Each finger is represented by its own anatomical bone chain. Five right-hand and five left-hand chains receive separate weapon-local fingertip targets.
- Fingertip targets are projected onto the actual pistol-grip and handguard triangles with a 3 mm surface clearance. A shortest-arc cyclic coordinate descent solver updates each finger joint against its stored contact point.
- Both weapon models use the same soldier skeleton and anatomical hand chains. Switching rifles rebuilds neither the body mesh nor its skeleton.
- Headless validation checks the 78-bone body, arm and leg landmarks, palm-to-grip distance, ten fingertip surface contacts, camera stabilization, torso-driven hip-fire weapon pose, camera-aligned ADS, the stationary side-view HUD skeleton, both weapon scales, movement, and jumping.
- The first-person rifle models are positioned in the forward view while their authored geometry retains the 0.944 m AK-74M and 0.940 m AK-12 lengths.
- A right mouse click toggles ADS on and off. Releasing the button does not change the selected mode; the next click returns to hip fire.
- The first captured mouse-motion event is ignored after launch or cursor recapture to prevent an initial camera jump.


The story outline is intentionally not referenced by gameplay scripts or scenes.

The trench terrain, earth walls, timber, and sandbags use seamless generated albedo and normal textures.
The 24 trench floor boards share the floor surface height so the soldier boots stand on the walkable ground.
The battlefield, tank, and UAV silhouettes remain prototype geometry.
The Pripyat city panorama uses procedural architecture, Ferris wheel, and leafless forest geometry. Its concrete, painted-plaster, and asphalt materials use 2K CC0 PBR maps from Poly Haven; local puddles, rain, smoke, and animated fog use lightweight scene effects.
