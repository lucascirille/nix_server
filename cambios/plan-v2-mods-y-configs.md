# Plan v2.0 — Qué Entra, Qué No Entra y Por Qué

Documento de referencia para la actualización v2.0 de **`neit-fabric`** (Minecraft `1.21.1` NeoForge, VPS **4 vCPU ARM64 / 24 GB RAM**) y **ShulkerSync `v0.2.5`**, diseñado para:
- **Correr fluido en PCs gama baja** (incluyendo equipos de 2 núcleos / 8 GB RAM como Intel Celeron N4020 + UHD 600).
- **Mantener 20 TPS estables en el VPS** junto con `Distant Horizons`.
- **Evitar incompatibilidades, duplicidad de sistemas y builds `alpha` inestables.**

---

# PARTE 1: QUÉ ENTRA (y por qué)

## 1.1 Nuevos mods en el Servidor — 100% Server-Side *(0 MB / 0 RAM en clientes)*
Todos van declarados en `side_overrides = { ... = "server"; }` en `modules/shulkersync.nix` para no cargar las PCs gama baja.

| Mod | Versión (`1.21.1`) | Modrinth ID | Por qué entra |
| :--- | :--- | :--- | :--- |
| **Terralith** | `2.6.2` | `terralith:IY93YaEe` | +85 biomas espectaculares usando **100% bloques vanilla** (coherente con shaders, resourcepacks y Distant Horizons; 0 peso en clientes). |
| **Tectonic** | `3.0.28` | `tectonic:n4iyW7aB` | Montañas realistas, continentes, ríos y cuevas enormes usando terreno vanilla. Ideal junto a Distant Horizons. |
| **Lithostitched** | `1.8.1` | `lithostitched:cZu4cHY3` | Librería server-only requerida por `Tectonic` y `Terralith`. |
| **Nullscape** | `1.2.14` | `nullscape:3fv8O3xX` | Rediseña el End con paisajes verticales impresionantes (mismo autor que Terralith y Incendium; compatible con `End Remastered`). |
| **Incendium** *(reemplaza `Amplified Nether`)* | `5.4.4` | CF `incendium:5962249` | Rediseña el Nether a 192 bloques con 8 biomas nuevos, castillos y mobs tácticos (Stardust Labs; 100% server-side). **Reemplaza a `Amplified Nether`** porque Stardust Labs declara ambos estrictamente incompatibles entre sí. |
| **Towns and Towers** | `1.13.11` | `towns-and-towers:DZxwgj6V` | Aldeas y puestos pillager detallados por bioma usando bloques vanilla. Complementa a `Tidal Towns` y `Dungeons & Taverns`. |
| **Cristel Lib** | `3.1.7` | `cristel-lib:Sduz0AWP` | Dependencia server-side de `Towns and Towers` *(usa `Cloth Config`, ahora sincronizada para `BetterF3`)*. |
| **YUNG's Better Mineshafts** | `5.1.1` | `yungs-better-mineshafts:Go3nbneL` | Completa la suite de YUNG's con minas muy superiores, 100% server-side y compatible con `Lootr`. |
| **YUNG's Better Desert Temples** | `4.1.5` | `yungs-better-desert-temples:GQ9iNWkI` | Templos del desierto rediseñados (server-side). |
| **YUNG's Better Jungle Temples** | `3.1.2` | `yungs-better-jungle-temples:P00i2hJn` | Templos de jungla rediseñados (server-side). |
| **YUNG's Better Witch Huts** | `4.1.1` | `yungs-better-witch-huts:AvedwcIe` | Cabañas de brujas rediseñadas (server-side). |
| **YUNG's Better End Island** | `3.1.2` | `yungs-better-end-island:I52NZ1qK` | Rediseño de la isla del dragón, compatible con `Nullscape` y `End Remastered` (server-side). |

---

## 1.2 Nuevos mods en el Servidor — Obligatorios (`both`: Servidor + Cliente)

| Mod | Versión (`1.21.1`) | ID | Dependencias | Por qué entra |
| :--- | :--- | :--- | :--- | :--- |
| **Mowzie's Mobs** | `1.8.2` | `mowzies-mobs:xgAXTl17` | `GeckoLib` *(ya instalada)* | Jefes y criaturas icónicas (Ferrous Wroughtnaut, Umvuthi, Frostmaw, Sculptor) con animaciones AAA y peso moderado (~10 MB). |
| **L_Ender's Cataclysm** | `3.33` | `l_enders-cataclysm:PsPYpoCC` | `Lionfish-API` (`fTRMVgyZ`) + `Curios` *(ya instalada)* | El mejor mod de jefes y dungeons endgame de 1.21.1; complementa a `Ice & Fire CE`, `Twilight Forest` y `Aquamirae`. |
| **AllTheLeaks** | `2.0.0` | CF `1091339:10671851` | Ninguna | Corrige fugas de memoria tanto en el VPS como en clientes con poca RAM (4 GB `-Xmx`). |
| **Comforts** | `9.0.5` | `comforts:3kpPjcTc` | Ninguna | Sacos de dormir (pasan la noche sin cambiar tu spawn) y hamacas. Muy liviano y práctico para explorar en grupo. |
| **Elytra Slot** | `9.0.2` | `elytra-slot:RX6A02W1` | `Caelus API` (`KsfI4QsR`) + `Curios` | Permite usar Elytra junto con pechera usando nuestro `Curios` actual (sin instalar `Accessories`). |
| **Charm of Undying** | `9.1.0` | `charm-of-undying:bfg1ghkD` | `Curios` | Slot dedicado en `Curios` para llevar el Tótem de Inmortalidad sin ocupar la mano secundaria. |
| **Easy Anvils** | `21.1.0` | `easy-anvils:fSQSKhdF` | `Puzzles Lib` (`kmN5PWk9`) | Elimina el límite artificial *"Too Expensive!"* en yunques y permite reparar yunques con hierro. |
| **Apothic Enchanting** + **Apothic Attributes** *(reemplaza `Easy Magic`)* | `1.6.4` / `2.11.0` | `apothic-enchanting:JAQJkLJ1` · `apothic-attributes:64fZbLnj` | `Placebo` (`B5zbSVlT`) + `Patchouli` | Estanterías progresivas, Biblioteca de Encantamientos y panel de estadísticas en el inventario, sin meter gemas/afijos rotos de `Apotheosis` Aventura. |
| **Easy Shulker Boxes** | `21.1.3` | `easy-shulker-boxes:OBp8ltOS` | `Puzzles Lib` | Permite abrir/meter/sacar ítems de Shulker Boxes directo desde el inventario. |
| **Visual Workbench** | `21.1.2` | `visual-workbench:3646RfLS` | `Puzzles Lib` | Los ítems quedan guardados sobre la mesa de crafteo y se renderizan en 3D. |
| **Supplementaries** + **Amendments** | `4.1.10` / `2.3.8` | `supplementaries:J8GtmkEY` · `amendments:wlX22zbF` | `Moonlight Lib` (`KHSPaB1X`) | Decoración Vanilla+ de altísima calidad (carteles, linternas colgadas, frascos, redstone útil). *(Nota: si se busca máxima ligereza en Celeron N4020, es el único opcional de esta tabla que podría omitirse).* |
| **Sophisticated Storage** | `1.6.33` | `sophisticated-storage:Ei1U3QCK` | `Sophisticated Core` *(ya instalada)* | Cofres y barriles mejorables (cobre→netherite) con mejoras de stacks, filtros y *Storage Controller*. Reemplaza con creces a `Iron Chests` sin librerías nuevas. |
| **Construction Sticks** | `1.5.1` | `construction-sticks:HVUkpyhj` | Ninguna | Varitas para construir y demoler/aplanar rápido usando bloques de inventario, `Sophisticated Backpacks` y `Shulker Boxes`, con función Deshacer. |
| **Just Hammers** | `21.1.4` | `just-hammers:SobtrAG5` | Ninguna | Martillos 3×3 (piedra→netherite) encantables con `Apothic Enchanting` para minar y aplanar sin ensuciar el inventario con piedras/menas raras. |
| **Soul Fire'd** | `6.1.0` | `soul-fire-d:j16Kori6` | `Cobweb` (`c10AZba0`) + `Prometheus` (`zedA2rPJ`) | Fuego azul funcional (doble daño real), `Soul Fire Charge` y encantamientos `Soul Fire Aspect` / `Soul Flame` (sinergia con `Incendium` y `Apothic Enchanting`). |
| **Mutant Monsters** | `21.1.1` | `mutant-monsters:dauEcrnZ` | `Puzzles Lib` *(ya instalada)* | 4 mutantes clásicos con peleas técnicas en Overworld (más reto en noches/cuevas de Mid-Game sin agregar peso en el Celeron). |
| **Illager Invasion** | `21.1.6` | `illager-invasion:9bEpNrvK` | `Puzzles Lib` *(ya instalada)* | Nuevos Illagers (Necromancer, Alchemist, Firecaller, Invoker) que hacen desafiantes las raids y puestos de `Towns and Towers`. |
| **Better Combat** | `2.4.0` | `better-combat:VhIOvcXP` | `playerAnimator` (`HJZB6bmA`) + `Cloth Config` | Combos fluidos, animaciones y alcance real por arma (sinergia nativa 10/10 con `Simply Swords` y excelente contra jefes de `Mowzie's` y `Cataclysm`). |
| **Jade Addons** | `6.1.2` | `jade-addons-forge:O3F6Dkle` | `Jade` *(ya instalada)* | Agrega información útil en el HUD de Jade para `Lootr` y `Waystones`. |
| **Xaero's Map x Waystones Compat** *(reemplaza `1.0.1` client-only)* | `2.1.0` | `xaeros-minimap-world-map-waystones-compatibility-forge:k8wIAiWT` | `Xaero's Minimap` + `Waystones` | Sincroniza waypoints de Waystones/Warp Plates con Xaero `26.6.0` (corrige el crash `NoSuchFieldError: ENCHANT_COLORS` de la `1.0.1`). Requiere estar en **servidor y cliente** (`WaystoneActivatedPayload`). |

### Actualizaciones y reemplazos directos de mods ya instalados
- **`Noisium` `2.3.0` → `NoisiumForked` `2.7.0`** (`noisiumforked:VviuomrA`, 100% server-side) — reemplazo directo del fork mantenido activamente; acelera generación de terreno con `Terralith + Tectonic + Lithium`.
- **`ModernFix`**: `5.28.0` → `5.29.2` (`sKWZJdbL`) — más correcciones de rendimiento/memoria.
- **`Sophisticated Core` / `Backpacks`**: `1.5.51 / 3.26.27` → `1.5.56 / 3.26.30` (`PeNbsoQ2` / `xzuJatcv`) — alineados con `Sophisticated Storage 1.6.33`.
- **`Kotlin for Forge`**: `5.13.0` → `5.14.0` (`v0NdfFtE`) y **`MezzConfig`**: `0.7.5` → `0.7.6` (`SRjy4ICI`).

---

## 1.3 Nuevos mods en el Cliente (ShulkerSync) — Separados por Perfil

### Perfil `Más FPS` *(PCs gama baja / Celeron N4020 — heredado en los demás perfiles)*
| Mod | Versión | Modrinth ID | Por qué entra |
| :--- | :--- | :--- | :--- |
| **Entity Culling** | `1.12.3` | `pp9lpd91` | Evita renderizar entidades/cofres ocultos tras paredes. Gran salto de FPS en bases y establos SWEM. |
| **ImmediatelyFast** | `1.6.16` | `I578nxbz` | Optimiza renderizado de HUD, texto, mapas y entidades (+15–30% FPS en gráficas integradas). |
| **Sodium Extra** | `0.9.7` | `EFEzBx1v` | Permite desactivar partículas, niebla y animaciones puntuales en PCs gama baja. |
| **Reese's Sodium Options** | `2.2.9` | `j25gmOs5` | Menú de video de Sodium mucho más ordenado y navegable. |
| **Better Advancements** | `0.4.3.21` | `FjTYILOi` | Pantalla de logros más grande y clara (útil con Twilight, Cataclysm, Bumblezone, etc.). |
| **OK Zoomer** | `10.0.0-beta.15` | `byiGSVuQ` | Zoom suave estilo OptiFine, fijado a la tecla **`X`** (libre de conflictos). |
| **BetterF3** + **`config/betterf3.toml`** | `11.0.3` | `maXNB1dn` *(req. `Cloth Config`)* | Pantalla F3 compacta y con colores (solo FPS, coordenadas, bioma/dimensión y RAM/GPU, rescatando la config limpia de `Downloads/minecraft`). |
| **Sodium Options API** *(actualización)* | `2.2.0` → `2.2.1` | `EmO1J3rE` | Bugfixes de la API de opciones de Sodium. |

### Perfil `Más realismo` *(PCs gama media — heredado en `Ultra`, excluido en `Más FPS`)*
| Mod | Versión | Modrinth ID | Por qué entra |
| :--- | :--- | :--- | :--- |
| **Sound Physics Remastered** | `1.5.5` | `FzWntP3D` | Eco en cuevas y amortiguación tras paredes; **se integra nativamente con Simple Voice Chat** (`simple_voice_chat_integration=true`). 100% client-side. |
| **AmbientSounds 6** + **CreativeCore** | `6.4.1` / `2.13.59` | `T5hbW7m4` · `Z1K0Wxbf` | Sonido ambiental inmersivo por bioma y dimensión (incluye soporte para Twilight Forest). 100% client-side. |
| **Presence Footsteps** | `1.12.0-beta.1` | `f3SxKzof` | Pisadas realistas según el material del suelo. |
| **Falling Leaves** | `2.6.0` | `ZTfOTZtM` | Hojas cayendo de los árboles (gran impacto visual incluso sin shaders). |
| **Subtle Effects** | `1.15.3` | `1Cj3QYAu` | Partículas sutiles en antorchas, agua, fuego y golpes (reutiliza `Fzzy Config`). |
| **Not Enough Animations** + **3D Skin Layers** | `1.12.8` / `1.12.0` | `wu7rqD9A` · `OoBtZ9io` | Animaciones realistas en 3ª persona (comer, remar, mapas) y relieve 3D en skins. |
| **Better Third Person** | `1.9.0` | `aG5y4JUQ` | Cámara libre 360° en 3ª persona (muy cómoda al montar caballos SWEM o dragones). |
| **Fresh Animations: All Extensions** *(resourcepack)* | `1.10.3` | `vrCmJytA` | Pack oficial todo-en-uno de FreshLX (`Details`, `Emissive`, `Objects`, `Quivers`, `Spiders`, `Creepers`) nativo `1.21.1` (junto a `FreshAnimations v1.11.3` `Mhvuk1Hn`). ShulkerSync lo ordena automáticamente encima de `FreshAnimations`. |
| **Better Lanterns** *(resourcepack)* | `1.2 (1.21.1)` | `jRAsb6KQ` | Modelos 3D detallados para faroles y cadenas, nativo `1.21.1` (se apila limpio con `Vanilla Experience+` y `Better Leaves`). |

### Perfil `Ultra (Shaders + Horizonte)` *(PCs gama media-alta/alta)*
- **Preset optimizado de Complementary (`shaderpacks/ComplementaryReimagined_r5.10.1.zip.txt`):** sombras, nubes y reflejos en calidad Baja-Media (`=1`), sombras de entidades y FXAA desactivados (`=-1`), iluminación de cuevas mejorada (`200`) y auroras activas (`2`). Permite correr Complementary fluido incluso en GPUs gama media.

---

## 1.4 Configuraciones y Mejoras de ShulkerSync `v0.2.5` y Servidor

| Cambio | Dónde aplica | Por qué entra |
| :--- | :--- | :--- |
| **GC inteligente en ShulkerSync `v0.2.5`** | Cliente (`Standard` y `Prism`) | Usa **Generational ZGC** solo cuando hay **Distant Horizons** y **≥ 4 hilos de CPU**; en CPUs de **≤ 2 hilos** (como Celeron N4020) o perfil `Más FPS` usa **G1GC liviano** para no saturar los 2 núcleos ni la RAM. |
| **Distant Horizons sin nubes dobles** | Cliente (`config/DistantHorizons.toml`) | Setea `enableCloudRendering = false` cuando hay shaders activos en Iris, evitando nubes duplicadas con Complementary y ahorrando GPU. |
| **DirectAuth `loginTimeout = 300` + `"es"`** | Servidor (`modules/minecraft.nix`) | Da 5 minutos para autenticarse (evita kicks en PCs lentas cargando chunks/mods) y pasa los avisos a español. |
| **Waystones `transportPets = "SAME_DIMENSION"`** | Servidor (`modules/minecraft.nix`) | Permite teletransportar lobos/mascotas al viajar entre Waystones en la misma dimensión. |
| **Conservar nuestras configs superiores** | Servidor / ShulkerSync | Mantenemos nuestro `sodiumdynamiclights-client.toml` (`mode = "FAST"`, `entities = true`, `creeper = "SIMPLE"`) y `lootr-common.toml` (`disable_break = true`, `blast_resistant = true`), que son mejores que los de la instancia de referencia. |

---

# PARTE 2: QUÉ NO ENTRA (y por qué)

## 2.1 Descartados por incompatibilidad, duplicidad de sistemas o riesgo técnico

| Mod / Pack | Dependencias descartadas con él | Por qué NO entra |
| :--- | :--- | :--- |
| **C2ME** (`0.4.0-alpha.0.124`) | — | Build **alpha** en NeoForge 1.21.1. Riesgo de deadlocks y corrupción de chunks junto a `Distant Horizons` y `ModernFix` en servidor productivo. |
| **ScalableLux** (`0.3.0-alpha.0.8`) | — | Build **alpha** que reemplaza el motor de iluminación. Riesgo de glitches de luz con DH sin necesidad real (1.21.1 ya tiene motor de luz vanilla reescrito). |
| **Accessories** (`1.1.0-beta.54`) + **Compat Layer** + **Beltborne Lanterns** + **BL Accessories Layer** | `oωo (owo-lib)`, `MouseTweaks x Accessories Fix` | El servidor ya usa **Curios** (`Artifacts`, `SWEM`, `Cataclysm`, `Elytra Slot`, `Charm of Undying`). Mezclar dos sistemas de slots genera bugs de inventario y requiere capas/parches extra. |
| **Quark** (`4.1-491`) | `Zeta` (`1.1-41`) | Mod gigante (~100 cambios vanilla) que pisa mecánicas y teclas con `Sophisticated Backpacks`, `TrashSlot`, `Sit Anywhere`, `RightClickHarvest`, `Easy*` y `Supplementaries`. |
| **Vein Mining** (`5.0.0-beta.2`) | — | Su config por defecto incluye `#minecraft:logs`, chocando con **`FallingTree`** (que corre 100% server-side). |
| **YUNG's Better Caves** (`3.1.7`) | — | Pisa/solapa el generador de cuevas de **`Tectonic`**. |
| **Amplified Nether** (`1.2.16`) | — | **Estrictamente incompatible con `Incendium`** según Stardust Labs (ambos reescriben altura y biomas 3D del Nether). Reemplazado por `Incendium`. |
| **Easy Magic** (`21.1.4`) | — | Solapa la mesa de encantamientos con **`Apothic Enchanting`**. Reemplazado por `Apothic Enchanting`. |
| **Better Villages** (`3.3.1`) | `Library Ferret` (`4.0.0`) | Duplica y choca estéticamente con **`Towns and Towers`** + **`Tidal Towns`**, sumando una librería extra solo para este mod. |
| **Wakes Reforged** (`1.4.2`) | — | En Modrinth figura como `server = required` (no es client-only puro). Ponerlo opcional en `Más realismo` rompería el login de `Más FPS`, y hacerlo obligatorio sumaría carga innecesaria a PCs gama baja. |
| **Eating Animation** (`6.0.1`) | — | Solo está en CurseForge para `1.21.0` (no en Modrinth `1.21.1` para `client_extras`). Además `Not Enough Animations` ya anima la comida en 3ª persona. |
| **Resourcepacks incompatibles o sin CIT en `1.21.1`** (`Stay True 1.21.5`, `staytrue 1.19`, `FreshAnimations 26.1+`, `Better Lanterns 26.4`, `xali's Enchanted Books` / `Potions`) | — | Versiones de otra rama o dependientes de OptiFine CIT (no soportado en `1.21.1` vanilla/NeoForge sin Sinytra Connector). Ya distribuimos `FreshAnimations v1.11.3`, `FA+All_Extensions v1.10.3`, `Better Lanterns v1.2`, `Vanilla Experience+ v2.1` y `Motschen's Better Leaves 9.6` nativos de `1.21.1`. |
| **Librerías huérfanas** (`GroovyModLoader`) | — | No tiene ningún mod consumidor en el Plan v2.0 *(Cobweb y Prometheus pasaron a Parte 1 como dependencias de `Soul Fire'd`)*. |

---

## 2.2 Excluidos por exigencia de recursos (VPS 4 vCPU o PCs gama baja / Celeron N4020)

| Mod | Lado | Dependencias | Por qué NO entra |
| :--- | :--- | :--- | :--- |
| **Biomes O' Plenty** (`21.1.0.15`) | `both` | `TerraBlender`, `GlitchCore` | Junto a `Terralith` + `Tectonic` dispara el uso de CPU en 4 vCPUs (especialmente generando LODs de DH), carga decenas de maderas/bloques en RAM de clientes gama baja y desordena inventarios. |
| **Regions Unexplored** (`0.6.3`) | `both` | `Lithostitched` | Junto a `Terralith` genera +150 biomas (dificulta hallar jefes de `Mowzie's`/`Cataclysm`/`SWEM`). Incluso en reemplazo de `Terralith`, al ser `both` suma RAM en PCs gama baja y sus bloques/hojas custom desentonan con `Vanilla Experience+` y `Better Leaves`. |
| **Ecologics** (`2.3.12`) | `both` | — | Mod `both` de biomas/bloques que suma RAM a clientes y compite con `Terralith + Tectonic`. |
| **Naturalist** (`2.1.3`) | `both` | `GeckoLib` | ~17 MB y ~30 animales animados nuevos; suma carga de tick y renderizado en PCs gama baja (Celeron N4020) y compite con caps de spawn de `SWEM`. |
| **YUNG's Cave Biomes** (`3.1.1`) | `both` | `YUNG's API` | A diferencia de los otros YUNG's (server-only), este es `both` con bloques/partículas propios. `Tectonic` ya ofrece cuevas excelentes con 0 MB en clientes. |
| **FastSuite** (`6.0.7`) | `both` | `Placebo` (`9.9.4`) | Obliga a cargar `FastSuite` + `Placebo` en todos los clientes para un beneficio mínimo que ya cubren `ModernFix + Lithium + FerriteCore`. |

---

## 2.3 Excluidos por balance de juego, redundancia o baja prioridad *(evaluables a futuro)*

| Mod | Lado | Dependencias | Por qué NO entra (y cuándo sumarlo) |
| :--- | :--- | :--- | :--- |
| **Apotheosis (módulo Aventura)** (`8.9.1`) y **Apothic Spawners** (`1.4.0`) | `both` | `Placebo`, `Apothic Attributes` | El módulo Aventura (gemas/afijos míticos/invasores) desbalancea fuerte a `Twilight Forest`, `Mowzie's`, `Aquamirae` y `Cataclysm`. `Apothic Spawners` quedó fuera para evitar abuso de granjas rápidas en 4 vCPU (fácil de sumar a futuro). |
| **Explorify** (`1.6.6`) | `server` | — | Evita sobrepoblar el Overworld con estructuras cada ~200 bloques (ya contamos con `Dungeons & Taverns` + `Towns & Towers` + `Tidal Towns` + `Terralith` + 9 `YUNG's` + `Ice & Fire` + `Cataclysm` + `Mowzie's`) y frena la inflación de loot temprano con `Lootr`. |
| **Bosses of Mass Destruction (`BOMD`)** (`1.3.3`) | `both` | `CERBON's API` | Ya sumamos `Mowzie's Mobs` + `L_Ender's Cataclysm` a `Ice & Fire`, `Twilight Forest`, `Aquamirae`, `Deeper & Darker` y `Bumblezone`. Evaluar como expansión futura. |
| **Brutal Bosses** (`8.7`) | `both` | `Cupboard` | Agrega mini-jefes con buffs fuertes que desbalancean el early-game. |
| **It Takes a Pillage** (`1.1.0`) | `both` | — | Innecesario teniendo `Towns and Towers` + `Illager Invasion`. |
| **Immersive Armors** (`1.7.7`) y **Advanced Netherite** (`2.3.1`) | `both` | — | Ya hay mucha progresión de equipo con `Simply Swords`, `Artifacts`, `Cataclysm`, `Mowzie's`, `Aquamirae` e `Ice & Fire`; sumar más tiers rompe el balance. |
| **Iron Chests** (`16.0.7`) | `both` | — | Superado por **`Sophisticated Storage`** (ya incluido en Parte 1, reutilizando `Sophisticated Core`). |
| **OpenBlocks Elevator** (`1.11.4`) | `both` | — | Comodidad menor para bases verticales; ya contamos con `Waystones` y `Warp Plates`. |
| **Lucky's Spelunker's Charm II** (`5.1.0`) | `both` | — | Sus ascensores están bloqueados hasta `1.21.6+` y agrega 3 piedras + 24 menas que ensucian el inventario. Reemplazado por **`Just Hammers` + `Construction Sticks`**. |
| **More Mob Variants** (`1.0.0`) y **More Axolotl Variants** (`2.2.0`) | `both` | `mavapi` | Cosméticos `both` obligatorios en todos los clientes; ya tenemos `FreshAnimations` + `Enderman Overhaul`. |
| **Villager Names** (`9.0`) | `server` | `Collective` | Puramente cosmético y llena el HUD/mapa de etiquetas sobre aldeanos. |
| **Fast IP Ping** (`1.0.13`) | `client` | — | Innecesario porque ShulkerSync ya muestra estado/ping del servidor y gestiona `servers.dat`. |
| **Cave Dust Rethinking**, **Make Bubbles Pop**, **Visuality: Reforged** | `client` | — | Efectos de partículas menores que ya cubre **`Subtle Effects`** (evitamos duplicar partículas y consumo en `Más realismo`). |
