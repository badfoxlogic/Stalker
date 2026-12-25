# Источники 3D-ассетов

## AK-74M — FJH

- Автор модели: FJH.
- Исходная карточка: https://sketchfab.com/3d-models/ak-74m-assault-rifle-9084c3bae8224d338103997bc3101480
- Публичное зеркало исходного GLB: https://github.com/nclamvn/duong-ve-sai-gon-public/blob/main/public/assets/weapons/ak74m.glb
- Лицензия исходной модели: CC BY 4.0.
- Размер исходного GLB: 4 430 648 байт.
- Геометрия: 36 отдельных mesh-узлов, около 17 595 треугольников.
- Габаритная длина в исходной системе координат: 0,943 м.
- Исходная текстура содержит Base Color, Normal и Metallic/Roughness; после декодирования каждая карта имеет размер 2048×2048.

### Runtime-ресурсы Godot

- `files/source/ak74m_fjh_original.zip` — архив исходного GLB из публичного зеркала.
- `assets/weapons/ak74m_fjh_geometry.glb` — runtime-геометрия без Meshopt/quantization/KTX2-расширений.
- `assets/weapons/ak74m_material.tres` — StandardMaterial3D с Base Color, Normal, Metallic, Roughness и AO.
- `assets/weapons/textures/ak74m_basecolor_1.png` — цветовая карта.
- `assets/weapons/textures/ak74m_normal_2.png` — карта нормалей.
- `assets/weapons/textures/ak74m_metallic_roughness_3.png` — packed PBR-карта: AO в красном канале, Roughness в зелёном, Metallic в синем.
- `assets/weapons/ak74m_viewmodel.json` — длина, система координат, точки хвата и исходные параметры размещения.
- `scripts/player_controller.gd` — подключение модели и позиционирование рук.
- Runtime-масштаб FPS-модели: 1,0; длина в игровой сцене около 0,944 м.
- Точки хвата в координатах модели: правая `(0.0, -0.085, 0.19)`, левая `(0.0, -0.03, -0.13)`.

### Подготовка модели

Исходный GLB использует EXT_meshopt_compression, KHR_mesh_quantization и KHR_texture_basisu. Для Godot Compatibility выполнено декодирование геометрии без уменьшения количества полигонов и транскодирование Basis/KTX2 в PNG. В игровом проекте не требуется сторонний glTF-плагин.

Стандартный PBR-шейдер Godot получает отдельные карты цвета и нормалей, а также каналы упакованной карты металличности/шероховатости/окклюзии. Силуэт модели формируется исходной геометрией; normal map отвечает за мелкий рельеф поверхности.

## AK-12 — momsboxtv

- Название исходной модели: `AK12 - 3D Model Assault Rifle`.
- Автор: momsboxtv.
- Исходная карточка Sketchfab: https://sketchfab.com/3d-models/ak12-3d-model-assault-rifle-d431b6b4931743a79536b1308da21c7e
- Профиль автора: https://sketchfab.com/momsboxtv
- Публичное зеркало оригинального GLB и подготовленного варианта: https://github.com/Jerry-Hang/steel-front/tree/master/assets/guns
- Лицензия: CC BY 4.0. Поля автора, лицензии, названия и исходной карточки записаны в `asset.extras` оригинального GLB.
- Оригинальная геометрия: 2 mesh-узла, 23 493 треугольника.
- Подготовленный вариант содержит `COLOR_0` для обеих mesh-групп; исходные индексы и число треугольников сохранены.
- Нормализованная длина в первом лице: около 0,940 м.

### Runtime-ресурсы Godot

- `files/source/ak12_momsboxtv_source.zip` — ZIP с оригинальным GLB и upstream-производным GLB с запечёнными vertex colors.
- `assets/weapons/ak12_momsboxtv_baked.glb` — импортируемая runtime-геометрия с vertex colors.
- `scripts/player_controller.gd` — центрирование, ориентация вдоль -Z камеры, масштабирование и подключение модели.
- Runtime-длина после нормализации: около 0,940 м.
- Источники точек хвата в координатах оригинальной геометрии: правая `(-1.0, 0.0, 5.0)`, левая `(-1.0, 28.0, -5.0)`.
- `tools/verify_ak74m_runtime.gd` — headless-проверка обеих моделей, материалов, геометрии, ориентации и переключения клавишами.

### Подготовка модели

Runtime-модель основана на upstream-производном `ak12_baked.glb` из публичного зеркала. Производный GLB сохраняет исходную геометрию и добавляет baked vertex colors; отдельных карт изображений в нём нет. В Godot используются два StandardMaterial3D с включённым `vertex_color_use_as_albedo`, отдельными параметрами metallic/roughness и отключённым backface culling.

Исходная ось ствола направлена вдоль +Y. Геометрия центрируется по исходному AABB, поворачивается на -90° вокруг X, затем разворачивается на 180° вокруг полученной оси ствола. В результате ствол направлен вдоль -Z камеры, а магазин — вниз. Масштаб соответствует длине около 0,94 м. Оружие располагается под тем же узлом камеры, что и AK-74M; отдельный FPS-контроллер не создаётся.

При распространении модели сохраняется атрибуция: **AK12 - 3D Model Assault Rifle by momsboxtv**, лицензия **CC BY 4.0**, исходная карточка Sketchfab приведена выше. Runtime-ресурс использует upstream-производный файл с запечёнными цветами.

## Тело игрока — BAMEN

- Модель: **FREE [Military Soldier] RIGGED**.
- Автор: BAMEN.
- Исходная карточка Sketchfab: https://sketchfab.com/3d-models/free-military-soldier-rigged-e9c56308a67d4a3db62e914fafa4d198
- Публичный источник runtime-варианта: https://github.com/cktang88/3d-fps
- Лицензия модели: CC BY 4.0.
- Исходный архив: `files/source/soldier_bamen_rigged_source.zip`.
- Runtime-файл: `assets/characters/soldier_bamen.glb`.
- Геометрия: 78 костей скелета, 11 104 треугольника и 11 material surfaces.
- Модель содержит скелетные анимации `aim_idle`, `aim_walk`, `aim_run`, `walk`, `run` и дополнительные игровые действия.
- В контроллере тела используется масштаб 0,90 и поворот на 180° вокруг Y для направления модели по -Z игрока.
- Для FPS-вида кости головы, шеи, плеч и верхних частей рук получают масштаб 0,001; корпус и ноги остаются частью единой skinned-модели.
- Анимационные наборы: Quaternius Universal Animation Library 1/2 — CC0 (https://quaternius.com); locomotion clips из 100STYLE dataset — CC BY 4.0 (https://zenodo.org/records/8127870), в составе подготовленного upstream-ресурса.

## FPS-руки и перчатки — bumstrum / ccransh

- Модель рук: **Fps arms** by bumstrum (DJMaesen).
- Исходная карточка: https://sketchfab.com/3d-models/fps-arms-9452ce4cddde4110a4fd73e555a8e412
- Риг и хват для автомата основаны на **FPS AK-74m animations** by ccransh: https://sketchfab.com/3d-models/fps-ak-74m-animations-94be8385c402474cacd39bc096c6ca14
- Источник подготовленного набора: https://github.com/cktang88/3d-fps
- Лицензия ассетов в upstream-кредите: CC BY 4.0.
- Исходный GLB и внешние текстуры рук: `files/source/fp_ak47_ccby_source.zip`.
- Runtime-файл: `assets/characters/fp_ak47_arms.glb`.
- Геометрия рук: 68 костей и 14 852 треугольника.
- В runtime используется skinned mesh `FPArms`; встроенная модель AK-47 скрыта, потому что игровые AK-74M и AK-12 загружаются отдельно.
- Узлы `GripR` и `GripL` задают точки хвата. Их расстояние и ориентация совмещаются с индивидуальными точками каждого оружия.
- Совмещение учитывает направление линии между кистями и вертикальную плоскость хвата; обе точки кистей пересчитываются при переключении автомата.
- Анимация `grip_vgrip` удерживает позу левой поддерживающей кисти.
- Положение и ориентация кистей проверяются отдельно для АК-74М и АК-12 в `tools/verify_player_body_runtime.gd`.

## Предыдущий generic AK

Generic AK от loafbrr_1 с OpenGameArt использовался как первый placeholder. После интеграции точной модели AK-74M он больше не является активным оружием стартового персонажа.

- Источник: https://opengameart.org/content/ak
- Автор: loafbrr_1.
- Лицензия: CC0.
- Архив-источник: `files/ak_godotfiles.zip`.


## Материалы города Припять — Poly Haven

Все шесть наборов текстур выпущены под лицензией **CC0 1.0 Universal**. Для бетона, штукатурки и асфальта используются карты 2K JPG; для коры, лесной почвы и сухой листвы — карты 1K JPG. Каждый набор включает albedo/diffuse, OpenGL normal, roughness и ambient occlusion.

### Concrete

- Название: **Concrete**.
- Автор: Rob Tuytel.
- Источник: https://polyhaven.com/a/concrete
- Лицензия: CC0.
- Runtime-карты: `assets/environment/pripyat/concrete_albedo.jpg`, `concrete_normal.jpg`, `concrete_roughness.jpg`, `concrete_ao.jpg`.
- Использование: панели фасадов, тёмные бетонные поверхности и архитектурные детали.

### Concrete Wall 001

- Название: **Concrete Wall 001**.
- Авторы: Dimitrios Savva (Photography), Rico Cilliers (Processing).
- Источник: https://polyhaven.com/a/concrete_wall_001
- Лицензия: CC0.
- Runtime-карты: `assets/environment/pripyat/concrete_wall_001_albedo.jpg`, `concrete_wall_001_normal.jpg`, `concrete_wall_001_roughness.jpg`, `concrete_wall_001_ao.jpg`.
- Использование: светлая окрашенная штукатурка и повреждённые бетонные фасады.

### Asphalt Floor

- Название: **Asphalt Floor**.
- Автор: eye-candy.xyz.
- Источник: https://polyhaven.com/a/asphalt_floor
- Лицензия: CC0.
- Runtime-карты: `assets/environment/pripyat/asphalt_floor_albedo.jpg`, `asphalt_floor_normal.jpg`, `asphalt_floor_roughness.jpg`, `asphalt_floor_ao.jpg`.
- Использование: дорожное покрытие и битумные поверхности.

### Bark Brown 02

- Название: **Bark Brown 02**.
- Автор: Rob Tuytel.
- Источник: https://polyhaven.com/a/bark_brown_02
- Лицензия: CC0.
- Runtime-карты: `assets/environment/pripyat/bark_brown_02_albedo.jpg`, `bark_brown_02_normal.jpg`, `bark_brown_02_roughness.jpg`, `bark_brown_02_ao.jpg`.
- Использование: кора стволов и ветвей лиственных деревьев.

### Forest Ground 05

- Название: **Forest Ground 05**.
- Автор: Charlotte Baglioni.
- Источник: https://polyhaven.com/a/forest_ground_05
- Лицензия: CC0.
- Runtime-карты: `assets/environment/pripyat/forest_ground_05_albedo.jpg`, `forest_ground_05_normal.jpg`, `forest_ground_05_roughness.jpg`, `forest_ground_05_ao.jpg`.
- Использование: лесная почва под деревьями и дальним древесным массивом.

### Dry Decay Leaves

- Название: **Dry Decay Leaves**.
- Автор: Amal Kumar.
- Источник: https://polyhaven.com/a/dry_decay_leaves
- Лицензия: CC0.
- Runtime-карты: `assets/environment/pripyat/dry_decay_leaves_albedo.jpg`, `dry_decay_leaves_normal.jpg`, `dry_decay_leaves_roughness.jpg`, `dry_decay_leaves_ao.jpg`.
- Использование: батченные пятна сухой опавшей листвы на лесном полу.

PBR-карты подключаются через `StandardMaterial3D` с triplanar-проекцией. Карты нормалей используют OpenGL-ориентацию.


## Небо Припяти — Poly Haven

- Название: **Kloofendal Overcast (Pure Sky)**.
- Автор: Greg Zaal.
- Источник: https://polyhaven.com/a/kloofendal_overcast_puresky
- Лицензия: CC0 1.0 Universal.
- Runtime-ресурс: `assets/environment/pripyat/kloofendal_overcast_puresky_2k.hdr`.
- Использование: панорамное HDR-окружение, облачный свет, освещение и отражения в городской сцене.


## Модульный фасад жилых домов — Poly Haven

- Название: **Modular Urban Apartments Facade**.
- Автор: James Ray Cock.
- Источник: https://polyhaven.com/a/modular_urban_apartments_facade
- Лицензия: CC0 1.0 Universal.
- Формат: glTF 2.0, версия ресурсов 1K.
- Runtime-сцена: `assets/environment/facades/modular_urban_apartments_facade/modular_urban_apartments_facade_1k.gltf`.
- Геометрия: 147 исходных модулей, включая штукатурные панели с оконными проёмами, оконные блоки со стеклом, двери, цокольные элементы, карнизы и угловые секции.
- Материалы: PBR-атласы albedo, OpenGL normal и ARM для штукатурки, стекла, оконных/дверных элементов и декоративной отделки.
- Использование: пакетированные фасадные панели, оконные блоки, межэтажные карнизы и цоколи зданий Припяти.
