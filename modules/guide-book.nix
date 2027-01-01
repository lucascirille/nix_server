# Derivación pura (no es un módulo NixOS) que empaqueta el libro guía Patchouli y registra
# los comandos `/guide` y `/guia` (abren la guía directo en pantalla sin ocupar slot).
# Compila con `jdk21_headless` + stubs verificados contra NeoForge 21.1.268 y Patchouli 1.21.1-93.
# Consumida por minecraft.nix y enlazada por shulkersync.nix.
{ pkgs, serverName ? "Survival NeoForge" }:

let
  bookId = "guia_servidor";
  ns = "neit_guide";

  bccLangJson = builtins.toJSON {
    "bcc.gui.tooltip.compatible_server" = "§a¡Tu modpack está al día!\n§3Servidor: %s\n§2Tu cliente: %s";
    "bcc.gui.tooltip.incompatible_server" = "§6¡Hay una actualización disponible!\n§eAbrí ShulkerSync para actualizar\n \n§4Servidor: %s\n§4Tu cliente: %s";
  };

  # Contenido completo del libro Patchouli (en_us actúa como fallback universal para todos los idiomas)
  files = {
    "pack.mcmeta" = builtins.toJSON {
      pack = {
        pack_format = 34; # Formato de datapack/resourcepack para Minecraft 1.21.1
        description = "Guia ${serverName}";
      };
    };

    "data/${ns}/patchouli_books/${bookId}/book.json" = builtins.toJSON {
      name = "Guía ${serverName}";
      landing_text = "¡Bienvenido a $(#FFAA00)$(l)${serverName}$()!$(br2)Esta guía opcional resume $(3)comandos, teclas y los mods principales$() para que explores a tu ritmo sin perderte.$(br2)$(7)Tip rápido: abrí esta guía cuando quieras con $(l)/guide$() (o $(l)/guia$()) sin ocupar espacio, y apretá $(l)R$() / $(l)U$() en tu inventario para ver recetas y usos.";
      version = 1;
      book_texture = "patchouli:textures/gui/book_cyan.png";
      model = "patchouli:book_cyan";
      creative_tab = "minecraft:tools_and_utilities";
      show_progress = false;
      use_resource_pack = true;
      i18n = false;
    };

    # Receta sin forma (libro + palo) para que cualquier jugador pueda obtener la guía en survival
    "data/${ns}/recipe/guia_servidor.json" = builtins.toJSON {
      type = "minecraft:crafting_shapeless";
      ingredients = [
        { item = "minecraft:book"; }
        { item = "minecraft:stick"; }
      ];
      result = {
        id = "patchouli:guide_book";
        count = 1;
        components = {
          "patchouli:book" = "${ns}:${bookId}";
        };
      };
    };

    # --- CATEGORÍA 1: Primeros Pasos ---
    "assets/${ns}/patchouli_books/${bookId}/en_us/categories/primeros_pasos.json" = builtins.toJSON {
      name = "1. Primeros Pasos";
      description = "Comandos esenciales, teclas limpias, protección de casas, tumbas y chat de voz.";
      icon = "minecraft:compass";
      sortnum = 1;
    };

    "assets/${ns}/patchouli_books/${bookId}/en_us/entries/primeros_pasos/comandos_teclas.json" = builtins.toJSON {
      name = "Comandos y Teclas";
      icon = "minecraft:writable_book";
      category = "${ns}:primeros_pasos";
      sortnum = 1;
      pages = [
        {
          type = "patchouli:text";
          title = "Comandos del Servidor";
          text = "$(l)Cuenta (DirectAuth):$()$(br)• /register <clave> <clave>$(br)• /login <clave>$(br2)$(l)Viaje y Social:$()$(br)• /guide o /guia (abrir esta guía)$(br)• /sethome, /home, /spawn, /warps$(br)• /tpa <jugador> y /tpaaccept$(br)• /ec (ender chest) y /craft$(br)• /trigger hat (ítem en la cabeza)$(br)• /trigger sit (sentarse donde estés)";
        }
        {
          type = "patchouli:text";
          title = "Teclas Clave";
          text = "$(l)Mochila, Artefactos y Mapas:$()$(br)• $(3)B$() — Mochila · $(3)K$() — Artefactos$(br)• $(3)M$() — Mapa · $(3)Z$() — Agrandar minimapa$(br)• $(3)I$() — Crear marca · $(3)U$() — Lista de marcas$(br2)$(l)Voz, Shaders y Utilidades:$()$(br)• $(3)V$() — Voz · $(3)N$() — Mutear · $(3)O$() — Grupos$(br)• $(3)F10$() — Shaders · $(3)X$() — Zoom$(br)• $(3)-$() — Historial de muertes$(br)• $(3)R / U$() — Recetas y usos (JEI)";
        }
      ];
    };

    "assets/${ns}/patchouli_books/${bookId}/en_us/entries/primeros_pasos/mejoras_supervivencia.json" = builtins.toJSON {
      name = "Cocina, Granja y Viaje";
      icon = "minecraft:campfire";
      category = "${ns}:primeros_pasos";
      sortnum = 3;
      pages = [
        {
          type = "patchouli:text";
          title = "Granja, Tala y Campamento";
          text = "• $(6)Farmer's Delight:$() buscá $(l)@farmersdelight$() en JEI para cocinar comidas con buffs en olla y tabla de cortar.$(br)• $(3)RightClickHarvest:$() cosechá y replantá cultivos con clic derecho.$(br)• $(3)FallingTree:$() al talar la base, el árbol baja bloque por bloque.$(br)• $(a)Healing Campfire:$() descansar cerca de una fogata te cura.";
        }
        {
          type = "patchouli:text";
          title = "Waystones, Lootr y Extras";
          text = "• $(5)Waystones:$() obeliscos para viajar entre bases usando XP (se marcan solos en el mapa y llevan mascotas).$(br)• $(6)Lootr:$() los cofres de dungeons dan botín individual a cada jugador.$(br)• $(3)Comforts:$() sacos de dormir (sin mover spawn) y hamacas.$(br)• $(5)Apothic Enchanting:$() estanterías progresivas y Biblioteca de Encantamientos.$(br)• $(3)Easy Anvils / Shulkers:$() yunques sin límite y shulkers desde el inventario.";
        }
        {
          type = "patchouli:text";
          title = "Construcción y Decoración";
          text = "• $(6)Handcrafted:$() buscá $(l)@handcrafted$() en JEI para sillones, sillas, mesas, alacenas, vajilla y trofeos personalizables.$(br)• $(3)FramedBlocks:$() buscá $(l)@framedblocks$() para techos, pendientes y puertas a los que les aplicás cualquier textura con clic derecho.$(br)• $(6)Display Delight:$() Shift + clic derecho para apoyar comidas y bebidas de Farmer's Delight en 3D sobre mesas.$(br)• $(3)Supplementaries & Amendments:$() decoración e interacciones Vanilla+.";
        }
      ];
    };

    "assets/${ns}/patchouli_books/${bookId}/en_us/entries/primeros_pasos/companeros_mascotas.json" = builtins.toJSON {
      name = "Compañeros y Mascotas";
      icon = "minecraft:bone";
      category = "${ns}:primeros_pasos";
      sortnum = 4;
      pages = [
        {
          type = "patchouli:text";
          title = "Doggy Talents Next";
          text = "Convertí cualquier lobo domesticado dándole un $(6)Training Treat$() (buscá $(l)@doggytalents$() en JEI):$(br2)• $(a)Inmortales:$() si caen contra jefes o lava, quedan incapacitados hasta curarlos o vuelven a su cama.$(br)• $(3)Talentos:$() inmunidad al fuego (Hell Hound), mochila (Pack Puppy), curación (Rescue Dog), antorchas y combate.";
        }
        {
          type = "patchouli:text";
          title = "Villager Recruits";
          text = "Reclutá guerreros, arqueros, escuderos o jinetes (buscá $(l)@recruits$() en JEI):$(br2)• Poné una $(6)mesa de reclutamiento$() cerca de un aldeano sin oficio y contratalo con esmeraldas.$(br)• Equipalos con tu mejor armadura, armas y comida.$(br)• Usá la tecla $(3)J$() para abrir el menú de órdenes (seguir, atacar, defender).";
        }
      ];
    };

    "assets/${ns}/patchouli_books/${bookId}/en_us/entries/primeros_pasos/proteccion_muerte.json" = builtins.toJSON {
      name = "Proteger Base y Tumbas";
      icon = "minecraft:golden_hoe";
      category = "${ns}:primeros_pasos";
      sortnum = 2;
      pages = [
        {
          type = "patchouli:text";
          title = "Proteger tu Casa (Flan)";
          text = "Para evitar robos o explosiones en tu base:$(br2)1. Crafteá una $(6)Azada de Oro$().$(br)2. Clic derecho en dos esquinas opuestas de tu terreno.$(br)3. Parado adentro, usá $(l)/flan menu$() para invitar amigos o ajustar permisos.$(br2)$(7)Con un Palo (clic derecho) ves si una zona está reclamada.";
        }
        {
          type = "patchouli:text";
          title = "Al Morir (Corpse)";
          text = "Tus ítems $(l)no desaparecen$() a los 5 minutos:$(br2)• Queda un cuerpo en el lugar con todo tu inventario intacto.$(br)• Hacé clic derecho sobre el cuerpo para recuperar todo.$(br)• Con la tecla $(3)-$() ves el historial de tus muertes y sus coordenadas.";
        }
      ];
    };

    # --- CATEGORÍA 2: Caballos SWEM ---
    "assets/${ns}/patchouli_books/${bookId}/en_us/categories/caballos_swem.json" = builtins.toJSON {
      name = "2. Caballos (SWEM)";
      description = "Todos los caballos salvajes son de SWEM: más rápidos, con equipo propio y cuidados.";
      icon = "minecraft:saddle";
      sortnum = 2;
    };

    "assets/${ns}/patchouli_books/${bookId}/en_us/entries/caballos_swem/guia_swem.json" = builtins.toJSON {
      name = "Domar y Montar";
      icon = "minecraft:golden_carrot";
      category = "${ns}:caballos_swem";
      sortnum = 1;
      pages = [
        {
          type = "patchouli:text";
          title = "Primeros Pasos con SWEM";
          text = "Los caballos SWEM aparecen en manadas en llanuras, sabanas y desiertos.$(br2)1. Acercate y montalo (o dale manzanas/zanahorias) hasta que aparezcan corazones.$(br)2. Equipalo con $(6)Montura, Cincha (Girth Strap) y Brida$() de SWEM (buscá $(l)@swem$() en JEI).$(br2)$(7)Sin cincha te podés caer y sin brida no podés doblar.";
        }
        {
          type = "patchouli:text";
          title = "Velocidad y Mejoras";
          text = "$(l)Controles al montar:$()$(br)• $(3)H$() — Acelerar paso (caminar → trote → galope)$(br)• $(3)G$() — Frenar paso$(br)• $(3)Espacio$() — Saltar$(br2)$(l)Tip de progresión:$()$(br)En cuevas vas a encontrar $(5)Shining Amethyst$(), necesaria para la armadura de amatista y mejoras avanzadas de caballo.";
        }
      ];
    };

    # --- CATEGORÍA 3: Barcos y Piratas ---
    "assets/${ns}/patchouli_books/${bookId}/en_us/categories/barcos_piratas.json" = builtins.toJSON {
      name = "3. Barcos y Piratas";
      description = "Construí barcos con cañones, saqueá galeones enemigos y enfrentá a la Capitana Cornelia.";
      icon = "minecraft:oak_boat";
      sortnum = 3;
    };

    "assets/${ns}/patchouli_books/${bookId}/en_us/entries/barcos_piratas/barcos_aventura.json" = builtins.toJSON {
      name = "Navegación y Combate Naval";
      icon = "minecraft:spyglass";
      category = "${ns}:barcos_piratas";
      sortnum = 1;
      pages = [
        {
          type = "patchouli:text";
          title = "Barcos (Small Ships)";
          text = "Buscá $(l)@smallships$() en JEI para craftear:$(br)• $(6)Cog$() — Gran bodega/cofres$(br)• $(6)Brigg$() — Rápido y maniobrable$(br)• $(6)Galley / Drakkar$() — A remos y guerra$(br2)• Tecla $(3)R$() sube/baja velas.$(br)• Podés instalar $(l)cañones$() y cargar varios jugadores o caballos.";
        }
        {
          type = "patchouli:text";
          title = "Aventuras en Altamar";
          text = "Explorando los océanos vas a encontrar:$(br)• $(3)Tidal Towns:$() pueblos flotantes para comerciar y descansar.$(br)• $(c)Seven Seas:$() galeones piratas hostiles llenos de botín.$(br)• $(3)Ocean Monuments:$() monumentos rediseñados.$(br)• $(5)Aquamirae:$() en océanos helados hay cementerios de barcos y el jefe $(l)Capitana Cornelia$() (equipo pirata end-game).";
        }
      ];
    };

    # --- CATEGORÍA 4: Dragones y Bestias ---
    "assets/${ns}/patchouli_books/${bookId}/en_us/categories/dragones_bestias.json" = builtins.toJSON {
      name = "4. Dragones (Ice & Fire)";
      description = "Dragones de fuego, hielo y rayo, serpientes marinas, criaturas míticas y Dragonsteel.";
      icon = "minecraft:dragon_head";
      sortnum = 4;
    };

    "assets/${ns}/patchouli_books/${bookId}/en_us/entries/dragones_bestias/guia_dragones.json" = builtins.toJSON {
      name = "Sobrevivir y Forjar";
      icon = "minecraft:blaze_powder";
      category = "${ns}:dragones_bestias";
      sortnum = 1;
      pages = [
        {
          type = "patchouli:text";
          title = "El Bestiario es Clave";
          text = "Ice and Fire incluye su propio libro enciclopedia: el $(6)Bestiario$().$(br2)1. Crafteá el $(l)Bestiary$() y un $(l)Lectern$() de Ice and Fire (buscá $(l)@iceandfire$() en JEI).$(br)2. Usá $(l)Manuscripts$() en el atril para desbloquear páginas de cada criatura, domar dragones y armar la forja.";
        }
        {
          type = "patchouli:text";
          title = "Progresión de Dragones";
          text = "• $(a)Zona segura:$() cerca del lobby no se generan nidos.$(br)• $(6)Tier 1–3:$() en superficie; ideales para conseguir escamas y huesos de dragón.$(br)• $(c)Tier 4–5:$() en cuevas subterráneas enormes; sueltan huevos para criar tu propio dragón.$(br)• $(5)Dragonsteel:$() el metal más fuerte del servidor, forjado con aliento de un dragón domesticado.";
        }
      ];
    };

    # --- CATEGORÍA 5: Armas, Mochilas y Reliquias ---
    "assets/${ns}/patchouli_books/${bookId}/en_us/categories/armas_equipo.json" = builtins.toJSON {
      name = "5. Armas, Mochilas y Loot";
      description = "Mochilas en la espalda, reliquias en cofres y armas especiales con habilidades.";
      icon = "minecraft:diamond_sword";
      sortnum = 5;
    };

    "assets/${ns}/patchouli_books/${bookId}/en_us/entries/armas_equipo/equipo_reliquias.json" = builtins.toJSON {
      name = "Equipo y Reliquias";
      icon = "minecraft:chest";
      category = "${ns}:armas_equipo";
      sortnum = 1;
      pages = [
        {
          type = "patchouli:text";
          title = "Mochilas, Cofres y Curios";
          text = "• $(6)Sophisticated Backpacks & Storage:$() mochilas, cofres y barriles mejorables (cobre→netherite) con módulos de stack, imán, filtro y $(l)Storage Controller$().$(br)• $(3)Curios (tecla K):$() equipá $(l)Mochila, Elytra (sin sacar pechera), Tótem$() y $(5)Artifacts$() en sus slots dedicados.$(br)• Abrí tu mochila siempre con $(3)B$().";
        }
        {
          type = "patchouli:text";
          title = "Simply Swords, Better Combat y Herramientas";
          text = "• $(6)Simply Swords + Better Combat:$() buscá $(l)@simplyswords$() en JEI para armas con combos y alcance real.$(br)• $(6)Construction Sticks & Just Hammers:$() varitas para construir/demoler rápido (sacan bloques de mochilas y shulkers) y martillos 3×3 para picar y aplanar.$(br)• $(b)Soul Fire'd:$() fuego azul con doble daño + encantamientos $(l)Soul Fire Aspect$() y $(l)Soul Flame$().";
        }
      ];
    };

    # --- CATEGORÍA 6: Dimensiones y Eventos ---
    "assets/${ns}/patchouli_books/${bookId}/en_us/categories/camino_al_end.json" = builtins.toJSON {
      name = "6. Dimensiones y Eventos";
      description = "End Remastered, The Otherside, Twilight Forest, The Bumblezone y eventos lunares.";
      icon = "minecraft:ender_eye";
      sortnum = 6;
    };

    "assets/${ns}/patchouli_books/${bookId}/en_us/entries/camino_al_end/end_y_otherside.json" = builtins.toJSON {
      name = "End, Nether y Otherside";
      icon = "minecraft:echo_shard";
      category = "${ns}:camino_al_end";
      sortnum = 1;
      pages = [
        {
          type = "patchouli:text";
          title = "End Remastered y Nether";
          text = "El portal del End $(l)no se abre$() con ojos de Ender normales:$(br2)• Recolectá $(6)12 Ojos únicos$() distintos (buscá $(l)@endrem$() en JEI).$(br)• $(5)Nullscape:$() el End tiene islas verticales gigantes.$(br)• $(c)Incendium:$() Nether de 192 bloques con 8 biomas nuevos, castillos y mobs tácticos más difíciles.$(br)• $(5)Enderman Overhaul:$() nuevos endermen por bioma con perlas especiales.";
        }
        {
          type = "patchouli:text";
          title = "Deeper and Darker";
          text = "Desafío post-Warden / end-game:$(br2)1. Encontrá una Ancient City y derrotá al $(c)Warden$() para conseguir el $(5)Heart of the Deep$().$(br)2. Limpiá las venas de Sculk del marco gigante central y usá el corazón para abrir el portal a $(l)The Otherside$().$(br)3. Ahí podrás conseguir armadura y herramientas de Warden.";
        }
      ];
    };

    "assets/${ns}/patchouli_books/${bookId}/en_us/entries/camino_al_end/nuevas_dimensiones.json" = builtins.toJSON {
      name = "Twilight, Bumblezone y Lunas";
      icon = "minecraft:honeycomb";
      category = "${ns}:camino_al_end";
      sortnum = 2;
      pages = [
        {
          type = "patchouli:text";
          title = "Twilight Forest y Bumblezone";
          text = "• $(a)The Twilight Forest:$() hacé un pozo 2×2 de agua rodeado de flores y tirá un $(b)Diamante$() para abrir el portal. Progresión individual de jefes (Naga, Lich, Hydra, Reina de las Nieves).$(br2)• $(6)The Bumblezone:$() tirá una $(5)Ender Pearl$() adentro de una colmena de abejas para entrar a la dimensión gigante de la Reina Abeja.";
        }
        {
          type = "patchouli:text";
          title = "Eventos Lunares";
          text = "$(l)Enhanced Celestials:$() algunas noches son especiales:$(br2)• $(c)Blood Moon:$() no se puede dormir y salen más mobs (ideal para defender la base en grupo).$(br)• $(6)Harvest Moon:$() las cosechas rinden el doble.$(br)• $(b)Blue Moon:$() suerte aumentada para todos.";
        }
      ];
    };

    "assets/${ns}/patchouli_books/${bookId}/en_us/entries/camino_al_end/jefes_y_progresion.json" = builtins.toJSON {
      name = "Jefes y Progresión";
      icon = "minecraft:netherite_sword";
      category = "${ns}:camino_al_end";
      sortnum = 3;
      pages = [
        {
          type = "patchouli:text";
          title = "Mowzie's Mobs y Cataclysm";
          text = "• $(6)Mowzie's Mobs (Mid-Game):$() jefes mecánicos únicos en cuevas (Ferrous Wroughtnaut), sabanas (Umvuthi), nieve (Frostmaw) y montañas (Sculptor).$(br2)• $(c)L_Ender's Cataclysm (Endgame):$() dungeons gigantes y jefes cinematográficos (Ignis, Leviathan, Harbinger, Maledictus). Usá ojos buscadores de $(l)@cataclysm$() en JEI para encontrarlos.";
        }
        {
          type = "patchouli:text";
          title = "Ruta Sugerida";
          text = "$(a)Early:$() Towns & Towers, YUNG's, Dungeons & Taverns, Farmer's Delight y Simply Swords.$(br2)$(6)Mid:$() Twilight Forest, Bumblezone, Mowzie's Mobs, Mutant Monsters, Illager Invasion (raids), Aquamirae, Nether (Incendium) y los 12 ojos de End Remastered.$(br2)$(c)Late / Endgame:$() End (Nullscape), Deeper & Darker, Dragones T4/T5 (Dragonsteel) y jefes de Cataclysm.";
        }
      ];
    };

    # Traducción en español del tooltip de Better Compatibility Checker (BCC) en la lista de servidores
    "assets/bcc/lang/es_ar.json" = bccLangJson;
    "assets/bcc/lang/es_es.json" = bccLangJson;
    "assets/bcc/lang/es_mx.json" = bccLangJson;
    "assets/bcc/lang/es_uy.json" = bccLangJson;
    "assets/bcc/lang/en_us.json" = bccLangJson;
  };

  modJava = ''
    package com.neit.guide;

    import com.mojang.brigadier.CommandDispatcher;
    import com.mojang.brigadier.context.CommandContext;
    import com.mojang.brigadier.exceptions.CommandSyntaxException;
    import net.minecraft.commands.CommandSourceStack;
    import net.minecraft.commands.Commands;
    import net.minecraft.resources.ResourceLocation;
    import net.minecraft.server.level.ServerPlayer;
    import net.neoforged.bus.api.IEventBus;
    import net.neoforged.fml.common.Mod;
    import net.neoforged.neoforge.common.NeoForge;
    import net.neoforged.neoforge.event.RegisterCommandsEvent;
    import vazkii.patchouli.api.PatchouliAPI;

    @Mod("${ns}")
    public final class NeitGuideMod {
      private static final ResourceLocation GUIDE_BOOK_ID =
          ResourceLocation.fromNamespaceAndPath("${ns}", "${bookId}");

      public NeitGuideMod(IEventBus modEventBus) {
        NeoForge.EVENT_BUS.addListener(RegisterCommandsEvent.class, NeitGuideMod::onRegisterCommands);
      }

      private static void onRegisterCommands(RegisterCommandsEvent event) {
        CommandDispatcher<CommandSourceStack> dispatcher = event.getDispatcher();
        dispatcher.register(Commands.literal("guide").executes(NeitGuideMod::openGuide));
        dispatcher.register(Commands.literal("guia").executes(NeitGuideMod::openGuide));
      }

      private static int openGuide(CommandContext<CommandSourceStack> context) throws CommandSyntaxException {
        ServerPlayer player = context.getSource().getPlayerOrException();
        PatchouliAPI.get().openBookGUI(player, GUIDE_BOOK_ID);
        return 1;
      }
    }
  '';

  # Stubs mínimos solo de compilación (NO se incluyen en el .jar final);
  # firmas exactas verificadas contra NeoForge 21.1.268, Minecraft 1.21.1, Brigadier 1.3.10 y Patchouli 1.21.1-93.
  stubs = {
    "net/neoforged/fml/common/Mod.java" = ''
      package net.neoforged.fml.common;
      import java.lang.annotation.*;
      @Retention(RetentionPolicy.RUNTIME)
      @Target(ElementType.TYPE)
      public @interface Mod { String value(); }
    '';
    "net/neoforged/bus/api/Event.java" = ''
      package net.neoforged.bus.api;
      public abstract class Event {}
    '';
    "net/neoforged/bus/api/IEventBus.java" = ''
      package net.neoforged.bus.api;
      import java.util.function.Consumer;
      public interface IEventBus {
        <T extends Event> void addListener(Class<T> eventType, Consumer<T> consumer);
      }
    '';
    "net/neoforged/neoforge/common/NeoForge.java" = ''
      package net.neoforged.neoforge.common;
      import net.neoforged.bus.api.IEventBus;
      public final class NeoForge {
        public static final IEventBus EVENT_BUS = null;
      }
    '';
    "net/neoforged/neoforge/event/RegisterCommandsEvent.java" = ''
      package net.neoforged.neoforge.event;
      import com.mojang.brigadier.CommandDispatcher;
      import net.minecraft.commands.CommandSourceStack;
      import net.neoforged.bus.api.Event;
      public class RegisterCommandsEvent extends Event {
        public CommandDispatcher<CommandSourceStack> getDispatcher() { return null; }
      }
    '';
    "net/minecraft/resources/ResourceLocation.java" = ''
      package net.minecraft.resources;
      public final class ResourceLocation {
        public static ResourceLocation fromNamespaceAndPath(String ns, String path) { return null; }
      }
    '';
    "net/minecraft/server/level/ServerPlayer.java" = ''
      package net.minecraft.server.level;
      public class ServerPlayer {}
    '';
    "net/minecraft/commands/CommandSourceStack.java" = ''
      package net.minecraft.commands;
      import com.mojang.brigadier.exceptions.CommandSyntaxException;
      import net.minecraft.server.level.ServerPlayer;
      public class CommandSourceStack {
        public ServerPlayer getPlayerOrException() throws CommandSyntaxException { return null; }
      }
    '';
    "net/minecraft/commands/Commands.java" = ''
      package net.minecraft.commands;
      import com.mojang.brigadier.builder.LiteralArgumentBuilder;
      public class Commands {
        public static LiteralArgumentBuilder<CommandSourceStack> literal(String name) { return null; }
      }
    '';
    "com/mojang/brigadier/exceptions/CommandSyntaxException.java" = ''
      package com.mojang.brigadier.exceptions;
      public class CommandSyntaxException extends Exception {}
    '';
    "com/mojang/brigadier/context/CommandContext.java" = ''
      package com.mojang.brigadier.context;
      public class CommandContext<S> {
        public S getSource() { return null; }
      }
    '';
    "com/mojang/brigadier/Command.java" = ''
      package com.mojang.brigadier;
      import com.mojang.brigadier.context.CommandContext;
      import com.mojang.brigadier.exceptions.CommandSyntaxException;
      @FunctionalInterface
      public interface Command<S> {
        int run(CommandContext<S> context) throws CommandSyntaxException;
      }
    '';
    "com/mojang/brigadier/tree/CommandNode.java" = ''
      package com.mojang.brigadier.tree;
      public abstract class CommandNode<S> {}
    '';
    "com/mojang/brigadier/tree/LiteralCommandNode.java" = ''
      package com.mojang.brigadier.tree;
      public class LiteralCommandNode<S> extends CommandNode<S> {}
    '';
    "com/mojang/brigadier/builder/ArgumentBuilder.java" = ''
      package com.mojang.brigadier.builder;
      import com.mojang.brigadier.Command;
      public abstract class ArgumentBuilder<S, T extends ArgumentBuilder<S, T>> {
        public T executes(Command<S> command) { return null; }
      }
    '';
    "com/mojang/brigadier/builder/LiteralArgumentBuilder.java" = ''
      package com.mojang.brigadier.builder;
      public class LiteralArgumentBuilder<S> extends ArgumentBuilder<S, LiteralArgumentBuilder<S>> {}
    '';
    "com/mojang/brigadier/CommandDispatcher.java" = ''
      package com.mojang.brigadier;
      import com.mojang.brigadier.builder.LiteralArgumentBuilder;
      import com.mojang.brigadier.tree.LiteralCommandNode;
      public class CommandDispatcher<S> {
        public LiteralCommandNode<S> register(LiteralArgumentBuilder<S> command) { return null; }
      }
    '';
    "vazkii/patchouli/api/PatchouliAPI.java" = ''
      package vazkii.patchouli.api;
      import net.minecraft.resources.ResourceLocation;
      import net.minecraft.server.level.ServerPlayer;
      public class PatchouliAPI {
        public static IPatchouliAPI get() { return null; }
        public interface IPatchouliAPI {
          void openBookGUI(ServerPlayer player, ResourceLocation book);
        }
      }
    '';
  };

  # `javafml` registra `/guide` y `/guia` además de empaquetar recursos/datos; `IGNORE_ALL_VERSION` evita rechazar clientes antes de `neit-sync-check`
  neoforgeModsToml = ''
    modLoader="javafml"
    loaderVersion="[4,)"
    license="MIT"

    [[mods]]
    modId="${ns}"
    version="1.0.0"
    displayName="Guía ${serverName}"
    description="Guía ilustrada en español para el servidor ${serverName}."
    displayTest="IGNORE_ALL_VERSION"

    [[dependencies.${ns}]]
      modId="neoforge"
      type="required"
      versionRange="[21.1,)"
      ordering="NONE"
      side="BOTH"

    [[dependencies.${ns}]]
      modId="minecraft"
      type="required"
      versionRange="[1.21.1,1.22)"
      ordering="NONE"
      side="BOTH"

    [[dependencies.${ns}]]
      modId="patchouli"
      type="required"
      versionRange="[1.21,)"
      ordering="NONE"
      side="BOTH"
  '';

  writeFilesCmd = builtins.concatStringsSep "\n" (
    pkgs.lib.mapAttrsToList (relPath: content: ''
      mkdir -p "$(dirname "$out_dir/${relPath}")"
      cat > "$out_dir/${relPath}" <<'__EOF__'
      ${content}
      __EOF__
    '') files
  );

  writeStubsCmd = builtins.concatStringsSep "\n" (
    pkgs.lib.mapAttrsToList (relPath: content: ''
      mkdir -p "stubs/$(dirname '${relPath}')"
      cat > "stubs/${relPath}" <<'STUB_EOF'
      ${content}
      STUB_EOF
    '') stubs
  );
in
pkgs.runCommand "neit-guide-1.0.0.jar" {
  nativeBuildInputs = [ pkgs.jdk21_headless ];
} ''
  out_dir="$(mktemp -d)"
  mkdir -p stubs src/com/neit/guide stub-classes "$out_dir/META-INF"

  ${writeStubsCmd}

  cat > src/com/neit/guide/NeitGuideMod.java <<'JAVA_EOF'
  ${modJava}
  JAVA_EOF

  cat > "$out_dir/META-INF/neoforge.mods.toml" <<'__EOF__'
  ${neoforgeModsToml}
  __EOF__

  ${writeFilesCmd}

  find stubs -name '*.java' > stub-sources.txt
  javac --release 21 -d stub-classes @stub-sources.txt

  find src -name '*.java' > mod-sources.txt
  javac --release 21 -cp stub-classes -d "$out_dir" @mod-sources.txt

  jar --create --file "$out" -C "$out_dir" .
''
