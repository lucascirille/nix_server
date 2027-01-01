# Derivación pura (no es un módulo NixOS) que compila el mini-mod NeoForge 1.21.1 `neit-sync-check`
# usando solo `jdk21_headless` y stubs de API verificados contra NeoForge 21.1.268 (Mojang mappings).
# Al conectar cada jugador al servidor dedicado:
# - Si difiere `server_version` (o falta el mod): desconecta con aviso obligatorio de abrir ShulkerSync.
# - Si solo difiere `client_version`: deja entrar y envía un aviso opcional en el chat al jugador.
{ pkgs }:

let
  modId = "neit_sync_check";
  modVersion = "1.0.0";

  modsToml = ''
    modLoader="javafml"
    loaderVersion="[4,)"
    license="MIT"

    [[mods]]
    modId="${modId}"
    version="${modVersion}"
    displayName="Neit Sync Check"
    authors="Survival NeoForge"
    displayTest="IGNORE_ALL_VERSION"
    description="Verifica la version sincronizada con ShulkerSync al conectarse al servidor."

    [[dependencies.${modId}]]
      modId="neoforge"
      type="required"
      versionRange="[21.1,)"
      ordering="NONE"
      side="BOTH"

    [[dependencies.${modId}]]
      modId="minecraft"
      type="required"
      versionRange="[1.21.1,1.22)"
      ordering="NONE"
      side="BOTH"
  '';

  syncConfigJava = ''
    package com.neit.synccheck;

    import java.io.IOException;
    import java.nio.charset.StandardCharsets;
    import java.nio.file.Files;
    import java.nio.file.Path;
    import java.util.List;
    import net.neoforged.fml.loading.FMLPaths;

    public final class SyncConfig {
      public static final String FILE_NAME = "neit-sync-check.toml";
      public final String serverVersion;
      public final String clientVersion;

      public SyncConfig(String serverVersion, String clientVersion) {
        this.serverVersion = serverVersion == null ? "" : serverVersion.trim();
        this.clientVersion = clientVersion == null ? "" : clientVersion.trim();
      }

      public static SyncConfig load() {
        Path cfg = FMLPaths.CONFIGDIR.get().resolve(FILE_NAME);
        if (!Files.isRegularFile(cfg)) {
          return new SyncConfig("", "");
        }
        String srv = "";
        String cli = "";
        try {
          List<String> lines = Files.readAllLines(cfg, StandardCharsets.UTF_8);
          for (String raw : lines) {
            String line = raw.trim();
            if (line.isEmpty() || line.startsWith("#") || line.startsWith("[")) {
              continue;
            }
            int eq = line.indexOf('=');
            if (eq <= 0) {
              continue;
            }
            String key = line.substring(0, eq).trim();
            String val = stripQuotes(line.substring(eq + 1).trim());
            if ("server_version".equals(key)) {
              srv = val;
            } else if ("client_version".equals(key)) {
              cli = val;
            }
          }
        } catch (IOException ignored) {
          return new SyncConfig("", "");
        }
        return new SyncConfig(srv, cli);
      }

      private static String stripQuotes(String value) {
        int hash = value.indexOf('#');
        String s = hash >= 0 ? value.substring(0, hash).trim() : value;
        if (s.length() >= 2 && s.startsWith("\"") && s.endsWith("\"")) {
          return s.substring(1, s.length() - 1).trim();
        }
        return s;
      }
    }
  '';

  syncPayloadJava = ''
    package com.neit.synccheck;

    import net.minecraft.network.FriendlyByteBuf;
    import net.minecraft.network.codec.StreamCodec;
    import net.minecraft.network.protocol.common.custom.CustomPacketPayload;
    import net.minecraft.resources.ResourceLocation;

    public record SyncVersionPayload(String serverVersion, String clientVersion) implements CustomPacketPayload {
      public static final CustomPacketPayload.Type<SyncVersionPayload> TYPE =
          new CustomPacketPayload.Type<>(ResourceLocation.fromNamespaceAndPath("neit_sync_check", "version_check"));

      public static final StreamCodec<FriendlyByteBuf, SyncVersionPayload> STREAM_CODEC =
          CustomPacketPayload.codec(SyncVersionPayload::write, SyncVersionPayload::read);

      public void write(FriendlyByteBuf buf) {
        buf.writeUtf(this.serverVersion == null ? "" : this.serverVersion, 64);
        buf.writeUtf(this.clientVersion == null ? "" : this.clientVersion, 64);
      }

      public static SyncVersionPayload read(FriendlyByteBuf buf) {
        String srv = buf.readUtf(64);
        String cli = buf.readUtf(64);
        return new SyncVersionPayload(srv, cli);
      }

      @Override
      public CustomPacketPayload.Type<? extends CustomPacketPayload> type() {
        return TYPE;
      }
    }
  '';

  modJava = ''
    package com.neit.synccheck;

    import net.minecraft.network.chat.Component;
    import net.minecraft.network.protocol.PacketFlow;
    import net.minecraft.server.level.ServerPlayer;
    import net.minecraft.world.entity.player.Player;
    import net.neoforged.bus.api.IEventBus;
    import net.neoforged.fml.common.Mod;
    import net.neoforged.fml.loading.FMLEnvironment;
    import net.neoforged.neoforge.common.NeoForge;
    import net.neoforged.neoforge.common.extensions.ICommonPacketListener;
    import net.neoforged.neoforge.event.entity.player.PlayerEvent;
    import net.neoforged.neoforge.network.PacketDistributor;
    import net.neoforged.neoforge.network.event.RegisterPayloadHandlersEvent;
    import net.neoforged.neoforge.network.handling.IPayloadContext;
    import net.neoforged.neoforge.network.registration.PayloadRegistrar;

    @Mod("neit_sync_check")
    public final class NeitSyncCheckMod {
      public NeitSyncCheckMod(IEventBus modEventBus) {
        modEventBus.addListener(RegisterPayloadHandlersEvent.class, NeitSyncCheckMod::onRegisterPayloads);
        NeoForge.EVENT_BUS.addListener(PlayerEvent.PlayerLoggedInEvent.class, NeitSyncCheckMod::onPlayerLogin);
        if (FMLEnvironment.dist.isClient()) {
          ClientMismatchHook.register();
        }
      }

      private static void onRegisterPayloads(RegisterPayloadHandlersEvent event) {
        PayloadRegistrar registrar = event.registrar("1").optional();
        registrar.playBidirectional(
            SyncVersionPayload.TYPE,
            SyncVersionPayload.STREAM_CODEC,
            NeitSyncCheckMod::handlePayload
        );
      }

      private static void onPlayerLogin(PlayerEvent.PlayerLoggedInEvent event) {
        if (!(event.getEntity() instanceof ServerPlayer player)) {
          return;
        }
        if (player.getServer() != null && !player.getServer().isDedicatedServer()) {
          return;
        }
        SyncConfig expected = SyncConfig.load();
        if (expected.serverVersion.isEmpty()) {
          return;
        }
        if (!((ICommonPacketListener) player.connection).hasChannel(SyncVersionPayload.TYPE)) {
          player.connection.disconnect(Component.literal(
              "\u00a7b\u2726 \u00a76\u00a7lACTUALIZACI\u00d3N OBLIGATORIA \u00a7b\u2726\n\n"
              + "\u00a7fTu cliente est\u00e1 desactualizado (faltan mods nuevos del servidor).\n"
              + "\u00a7eAbr\u00ed \u00a7b\u00a7lShulkerSync\u00a7e, actualiz\u00e1 y volv\u00e9 a entrar.\n\n"
              + "\u00a77Versi\u00f3n requerida del servidor: \u00a7a" + expected.serverVersion
          ));
          return;
        }
        PacketDistributor.sendToPlayer(
            player,
            new SyncVersionPayload(expected.serverVersion, expected.clientVersion)
        );
      }

      private static void handlePayload(SyncVersionPayload payload, IPayloadContext context) {
        if (context.flow() == PacketFlow.CLIENTBOUND) {
          context.enqueueWork(() -> {
            SyncConfig local = SyncConfig.load();
            context.reply(new SyncVersionPayload(local.serverVersion, local.clientVersion));
          });
          return;
        }
        if (context.flow() == PacketFlow.SERVERBOUND) {
          context.enqueueWork(() -> {
            Player rawPlayer = context.player();
            if (!(rawPlayer instanceof ServerPlayer player)) {
              return;
            }
            if (player.getServer() != null && !player.getServer().isDedicatedServer()) {
              return;
            }
            SyncConfig expected = SyncConfig.load();
            if (expected.serverVersion.isEmpty()) {
              return;
            }
            String clientSrv = payload.serverVersion() == null ? "" : payload.serverVersion().trim();
            String clientCli = payload.clientVersion() == null ? "" : payload.clientVersion().trim();
            if (!expected.serverVersion.equals(clientSrv)) {
              String shown = clientSrv.isEmpty() ? "desconocida" : clientSrv;
              player.connection.disconnect(Component.literal(
                  "\u00a7b\u2726 \u00a76\u00a7lACTUALIZACI\u00d3N OBLIGATORIA \u00a7b\u2726\n\n"
                  + "\u00a7fEl servidor actualiz\u00f3 mods requeridos.\n"
                  + "\u00a7eAbr\u00ed \u00a7b\u00a7lShulkerSync\u00a7e, actualiz\u00e1 y volv\u00e9 a entrar.\n\n"
                  + "\u00a77Servidor: \u00a7a" + expected.serverVersion + " \u00a78| \u00a77Tu cliente: \u00a7c" + shown
              ));
            } else if (!expected.clientVersion.isEmpty() && !expected.clientVersion.equals(clientCli)) {
              String shown = clientCli.isEmpty() ? "desconocida" : clientCli;
              player.sendSystemMessage(Component.literal(
                  "\u00a7b\u2726 \u00a7eHay mejoras opcionales de cliente disponibles \u00a77(visuales/configs)\u00a7e.\n"
                  + "\u00a77Cuando quieras, abr\u00ed \u00a7bShulkerSync \u00a77para actualizar \u00a78(tu cliente: \u00a7e"
                  + shown + " \u00a78\u2192 \u00a7a" + expected.clientVersion + "\u00a78)\u00a77."
              ));
            }
          });
        }
      }
    }
  '';

  # Clase solo-cliente (nunca se carga en servidor dedicado): intercepta ModMismatchDisconnectedScreen
  # de NeoForge cuando falta un mod nuevo en el handshake y muestra el aviso en español de ShulkerSync.
  clientMismatchJava = ''
    package com.neit.synccheck;

    import net.minecraft.client.gui.screens.DisconnectedScreen;
    import net.minecraft.client.gui.screens.Screen;
    import net.minecraft.client.gui.screens.TitleScreen;
    import net.minecraft.client.gui.screens.multiplayer.JoinMultiplayerScreen;
    import net.minecraft.network.chat.Component;
    import net.neoforged.neoforge.client.event.ScreenEvent;
    import net.neoforged.neoforge.client.gui.ModMismatchDisconnectedScreen;
    import net.neoforged.neoforge.common.NeoForge;

    public final class ClientMismatchHook {
      public static void register() {
        NeoForge.EVENT_BUS.addListener(ScreenEvent.Opening.class, ClientMismatchHook::onScreenOpening);
      }

      private static void onScreenOpening(ScreenEvent.Opening event) {
        Screen next = event.getNewScreen();
        if (!(next instanceof ModMismatchDisconnectedScreen)) {
          return;
        }
        SyncConfig local = SyncConfig.load();
        String verLine = local.serverVersion.isEmpty()
            ? ""
            : "\n\n\u00a77Tu versi\u00f3n actual: \u00a7c" + local.serverVersion;
        Screen parent = new JoinMultiplayerScreen(new TitleScreen());
        Component title = Component.literal("\u00a7b\u2726 \u00a76\u00a7lACTUALIZACI\u00d3N OBLIGATORIA \u00a7b\u2726");
        Component reason = Component.literal(
            "\u00a7fEl servidor agreg\u00f3 o actualiz\u00f3 mods requeridos.\n"
            + "\u00a7eAbr\u00ed \u00a7b\u00a7lShulkerSync\u00a7e, actualiz\u00e1 y volv\u00e9 a entrar."
            + verLine
        );
        event.setNewScreen(new DisconnectedScreen(parent, title, reason));
      }
    }
  '';

  # Stubs mínimos solo de compilación (NO se incluyen en el .jar final);
  # firmas exactas verificadas contra NeoForge 21.1.268 + Minecraft 1.21.1.
  stubs = {
    "net/neoforged/api/distmarker/Dist.java" = ''
      package net.neoforged.api.distmarker;
      public enum Dist {
        CLIENT, DEDICATED_SERVER;
        public boolean isClient() { return this == CLIENT; }
        public boolean isDedicatedServer() { return this == DEDICATED_SERVER; }
      }
    '';
    "net/neoforged/fml/loading/FMLEnvironment.java" = ''
      package net.neoforged.fml.loading;
      import net.neoforged.api.distmarker.Dist;
      public class FMLEnvironment {
        public static final Dist dist = Dist.CLIENT;
      }
    '';
    "net/minecraft/client/gui/screens/Screen.java" = ''
      package net.minecraft.client.gui.screens;
      public abstract class Screen {}
    '';
    "net/minecraft/client/gui/screens/TitleScreen.java" = ''
      package net.minecraft.client.gui.screens;
      public class TitleScreen extends Screen {
        public TitleScreen() {}
      }
    '';
    "net/minecraft/client/gui/screens/multiplayer/JoinMultiplayerScreen.java" = ''
      package net.minecraft.client.gui.screens.multiplayer;
      import net.minecraft.client.gui.screens.Screen;
      public class JoinMultiplayerScreen extends Screen {
        public JoinMultiplayerScreen(Screen lastScreen) {}
      }
    '';
    "net/minecraft/client/gui/screens/DisconnectedScreen.java" = ''
      package net.minecraft.client.gui.screens;
      import net.minecraft.network.chat.Component;
      public class DisconnectedScreen extends Screen {
        public DisconnectedScreen(Screen parent, Component title, Component reason) {}
      }
    '';
    "net/neoforged/neoforge/client/gui/ModMismatchDisconnectedScreen.java" = ''
      package net.neoforged.neoforge.client.gui;
      import net.minecraft.client.gui.screens.Screen;
      public class ModMismatchDisconnectedScreen extends Screen {}
    '';
    "net/neoforged/neoforge/client/event/ScreenEvent.java" = ''
      package net.neoforged.neoforge.client.event;
      import net.minecraft.client.gui.screens.Screen;
      import net.neoforged.bus.api.Event;
      public abstract class ScreenEvent extends Event {
        public static class Opening extends ScreenEvent {
          public Screen getNewScreen() { return null; }
          public void setNewScreen(Screen newScreen) {}
        }
      }
    '';
    "net/neoforged/fml/common/Mod.java" = ''
      package net.neoforged.fml.common;
      import java.lang.annotation.*;
      @Retention(RetentionPolicy.RUNTIME)
      @Target(ElementType.TYPE)
      public @interface Mod { String value(); }
    '';
    "net/neoforged/fml/loading/FMLPaths.java" = ''
      package net.neoforged.fml.loading;
      import java.nio.file.Path;
      public enum FMLPaths {
        CONFIGDIR;
        public Path get() { return null; }
      }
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
    "net/neoforged/neoforge/common/extensions/ICommonPacketListener.java" = ''
      package net.neoforged.neoforge.common.extensions;
      import net.minecraft.network.protocol.common.custom.CustomPacketPayload;
      public interface ICommonPacketListener {
        boolean hasChannel(CustomPacketPayload.Type<?> type);
      }
    '';
    "net/neoforged/neoforge/event/entity/player/PlayerEvent.java" = ''
      package net.neoforged.neoforge.event.entity.player;
      import net.minecraft.world.entity.player.Player;
      import net.neoforged.bus.api.Event;
      public abstract class PlayerEvent extends Event {
        public Player getEntity() { return null; }
        public static class PlayerLoggedInEvent extends PlayerEvent {}
      }
    '';
    "net/neoforged/neoforge/network/event/RegisterPayloadHandlersEvent.java" = ''
      package net.neoforged.neoforge.network.event;
      import net.neoforged.bus.api.Event;
      import net.neoforged.neoforge.network.registration.PayloadRegistrar;
      public class RegisterPayloadHandlersEvent extends Event {
        public PayloadRegistrar registrar(String version) { return null; }
      }
    '';
    "net/neoforged/neoforge/network/registration/PayloadRegistrar.java" = ''
      package net.neoforged.neoforge.network.registration;
      import net.minecraft.network.FriendlyByteBuf;
      import net.minecraft.network.codec.StreamCodec;
      import net.minecraft.network.protocol.common.custom.CustomPacketPayload;
      import net.neoforged.neoforge.network.handling.IPayloadHandler;
      public class PayloadRegistrar {
        public PayloadRegistrar optional() { return this; }
        public <T extends CustomPacketPayload> PayloadRegistrar playBidirectional(
            CustomPacketPayload.Type<T> type,
            StreamCodec<? super FriendlyByteBuf, T> reader,
            IPayloadHandler<T> handler) { return this; }
      }
    '';
    "net/neoforged/neoforge/network/handling/IPayloadHandler.java" = ''
      package net.neoforged.neoforge.network.handling;
      import net.minecraft.network.protocol.common.custom.CustomPacketPayload;
      @FunctionalInterface
      public interface IPayloadHandler<T extends CustomPacketPayload> {
        void handle(T payload, IPayloadContext context);
      }
    '';
    "net/neoforged/neoforge/network/handling/IPayloadContext.java" = ''
      package net.neoforged.neoforge.network.handling;
      import java.util.concurrent.CompletableFuture;
      import net.minecraft.network.chat.Component;
      import net.minecraft.network.protocol.PacketFlow;
      import net.minecraft.network.protocol.common.custom.CustomPacketPayload;
      import net.minecraft.world.entity.player.Player;
      public interface IPayloadContext {
        CompletableFuture<Void> enqueueWork(Runnable task);
        void reply(CustomPacketPayload payload);
        void disconnect(Component reason);
        Player player();
        PacketFlow flow();
      }
    '';
    "net/neoforged/neoforge/network/PacketDistributor.java" = ''
      package net.neoforged.neoforge.network;
      import net.minecraft.network.protocol.common.custom.CustomPacketPayload;
      import net.minecraft.server.level.ServerPlayer;
      public final class PacketDistributor {
        public static void sendToPlayer(ServerPlayer player, CustomPacketPayload payload, CustomPacketPayload... payloads) {}
      }
    '';
    "net/minecraft/resources/ResourceLocation.java" = ''
      package net.minecraft.resources;
      public final class ResourceLocation {
        public static ResourceLocation fromNamespaceAndPath(String ns, String path) { return null; }
      }
    '';
    "net/minecraft/network/FriendlyByteBuf.java" = ''
      package net.minecraft.network;
      public class FriendlyByteBuf {
        public String readUtf(int maxLength) { return ""; }
        public FriendlyByteBuf writeUtf(String value, int maxLength) { return this; }
      }
    '';
    "net/minecraft/network/codec/StreamMemberEncoder.java" = ''
      package net.minecraft.network.codec;
      @FunctionalInterface
      public interface StreamMemberEncoder<O, T> {
        void encode(T value, O buf);
      }
    '';
    "net/minecraft/network/codec/StreamDecoder.java" = ''
      package net.minecraft.network.codec;
      @FunctionalInterface
      public interface StreamDecoder<I, T> {
        T decode(I buf);
      }
    '';
    "net/minecraft/network/codec/StreamCodec.java" = ''
      package net.minecraft.network.codec;
      public interface StreamCodec<B, V> {}
    '';
    "net/minecraft/network/protocol/PacketFlow.java" = ''
      package net.minecraft.network.protocol;
      public enum PacketFlow { SERVERBOUND, CLIENTBOUND }
    '';
    "net/minecraft/network/protocol/common/custom/CustomPacketPayload.java" = ''
      package net.minecraft.network.protocol.common.custom;
      import net.minecraft.network.FriendlyByteBuf;
      import net.minecraft.network.codec.StreamCodec;
      import net.minecraft.network.codec.StreamDecoder;
      import net.minecraft.network.codec.StreamMemberEncoder;
      import net.minecraft.resources.ResourceLocation;
      public interface CustomPacketPayload {
        Type<? extends CustomPacketPayload> type();
        record Type<T extends CustomPacketPayload>(ResourceLocation id) {}
        static <B extends FriendlyByteBuf, T extends CustomPacketPayload> StreamCodec<B, T> codec(
            StreamMemberEncoder<B, T> encoder, StreamDecoder<B, T> decoder) { return null; }
      }
    '';
    "net/minecraft/network/chat/Component.java" = ''
      package net.minecraft.network.chat;
      public interface Component {
        static MutableComponent literal(String text) { return null; }
      }
    '';
    "net/minecraft/network/chat/MutableComponent.java" = ''
      package net.minecraft.network.chat;
      public class MutableComponent implements Component {}
    '';
    "net/minecraft/server/MinecraftServer.java" = ''
      package net.minecraft.server;
      public abstract class MinecraftServer {
        public abstract boolean isDedicatedServer();
      }
    '';
    "net/minecraft/world/entity/Entity.java" = ''
      package net.minecraft.world.entity;
      import net.minecraft.server.MinecraftServer;
      public abstract class Entity {
        public MinecraftServer getServer() { return null; }
      }
    '';
    "net/minecraft/world/entity/player/Player.java" = ''
      package net.minecraft.world.entity.player;
      import net.minecraft.world.entity.Entity;
      public abstract class Player extends Entity {}
    '';
    "net/minecraft/server/network/ServerCommonPacketListenerImpl.java" = ''
      package net.minecraft.server.network;
      import net.minecraft.network.chat.Component;
      import net.neoforged.neoforge.common.extensions.ICommonPacketListener;
      public abstract class ServerCommonPacketListenerImpl implements ICommonPacketListener {
        public void disconnect(Component reason) {}
      }
    '';
    "net/minecraft/server/network/ServerGamePacketListenerImpl.java" = ''
      package net.minecraft.server.network;
      public class ServerGamePacketListenerImpl extends ServerCommonPacketListenerImpl {
        public boolean hasChannel(net.minecraft.network.protocol.common.custom.CustomPacketPayload.Type<?> type) { return false; }
      }
    '';
    "net/minecraft/server/level/ServerPlayer.java" = ''
      package net.minecraft.server.level;
      import net.minecraft.network.chat.Component;
      import net.minecraft.server.network.ServerGamePacketListenerImpl;
      import net.minecraft.world.entity.player.Player;
      public class ServerPlayer extends Player {
        public ServerGamePacketListenerImpl connection;
        public void sendSystemMessage(Component message) {}
      }
    '';
  };

  writeStubs = builtins.concatStringsSep "\n" (
    pkgs.lib.mapAttrsToList (
      path: content: ''
        mkdir -p "stubs/$(dirname '${path}')"
        cat > "stubs/${path}" <<'STUB_EOF'
        ${content}
        STUB_EOF
      ''
    ) stubs
  );
in
pkgs.runCommand "neit-sync-check-${modVersion}.jar"
  {
    nativeBuildInputs = [ pkgs.jdk21_headless ];
  }
  ''
    mkdir -p stubs src/com/neit/synccheck stub-classes mod-classes/META-INF

    ${writeStubs}

    cat > src/com/neit/synccheck/SyncConfig.java <<'JAVA_EOF'
    ${syncConfigJava}
    JAVA_EOF

    cat > src/com/neit/synccheck/SyncVersionPayload.java <<'JAVA_EOF'
    ${syncPayloadJava}
    JAVA_EOF

    cat > src/com/neit/synccheck/NeitSyncCheckMod.java <<'JAVA_EOF'
    ${modJava}
    JAVA_EOF

    cat > src/com/neit/synccheck/ClientMismatchHook.java <<'JAVA_EOF'
    ${clientMismatchJava}
    JAVA_EOF

    cat > mod-classes/META-INF/neoforge.mods.toml <<'TOML_EOF'
    ${modsToml}
    TOML_EOF

    find stubs -name '*.java' > stub-sources.txt
    javac --release 21 -d stub-classes @stub-sources.txt

    find src -name '*.java' > mod-sources.txt
    javac --release 21 -cp stub-classes -d mod-classes @mod-sources.txt

    jar --create --file "$out" -C mod-classes .
  ''
