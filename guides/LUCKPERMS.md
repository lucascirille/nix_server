# Guía de LuckPerms — `neit-fabric`

Referencia práctica para gestionar rangos, prefijos y permisos con **LuckPerms** en este servidor NeoForge `1.21.1` (integrado con **TAB** y **LuckPerms Chat**).

> **Dónde ejecutar los comandos:**
> - **Desde el VPS (RCON):** `sudo podman exec -it mc-neoforge rcon-cli` → comandos **sin** `/` (ej: `lp editor`).
> - **In-game (siendo OP o con permiso `luckperms.*`):** mismos comandos **con** `/` (ej: `/lp editor`).

---

## 1. Caso de uso: configuración inicial de rangos y prefijos del servidor

Este bloque configura el estilo **minimalista** en **TAB**, nametags y **Chat** (`•` celeste para jugadores normales, `✦` dorado para admins) y asigna a `iNeit` al grupo `admin`. Es seguro volver a ejecutarlo si algún grupo ya existe:

```text
lp group default meta setprefix 1 "&b• &f"
lp creategroup admin
lp group admin setweight 100
lp group admin meta setprefix 100 "&6✦ &e"
lp user iNeit parent add admin
tab reload
```

### Cómo se ve el resultado
- **Jugador normal (`default`):** `• Nombre` en TAB/cabeza y `• Nombre › mensaje` en chat.
- **Admin (`admin`):** `✦ iNeit` arriba de todo en TAB/cabeza y `✦ iNeit › mensaje` en chat.

### Ejemplo extra: crear un rango intermedio `mod`
```text
lp creategroup mod
lp group mod setweight 50
lp group mod parent add default
lp group mod meta setprefix 50 "&b✦ &f"
lp group mod permission set rift_essentials.command.tphere true
lp group mod permission set rift_essentials.command.back true
lp group mod permission set minecraft.command.kick true
lp user <jugador> parent add mod
tab reload
```

---

## 2. Conceptos clave de LuckPerms

- **Grupos y herencia (`parent`):** un jugador puede pertenecer a varios grupos (todos están en `default` por defecto). Si `mod` hereda de `default`, obtiene automáticamente todos sus permisos.
- **Peso (`weight`):** número que define la jerarquía del grupo (mayor = más importante). Determina el **grupo primario** y el orden en **TAB** (`admin` = `100`, `mod` = `50`, `default` = `0`).
- **Prioridad del prefijo (`setprefix <prioridad> "<texto>"`):** si un usuario pertenece a `default` (prioridad `1`) y a `admin` (prioridad `100`), siempre gana el número más alto (`100`).
- **Permiso explícito `true` vs `false`:**
  - `true` otorga el permiso.
  - `false` lo **niega explícitamente** (útil para quitar un comando específico a un usuario aunque su grupo lo tenga).
  - `unset` borra la regla para volver al valor por defecto o heredado.
- **Editor web visual (`/lp editor`):** es la forma más cómoda de editar muchos permisos o grupos a la vez. Genera un enlace web; al guardar cambios en la web te devuelve un comando `/lp applyedits <código>` para pegar en el servidor.

---

## 3. Comandos esenciales del día a día

### Usuarios
```text
lp user <jugador> info                               # Ver grupos, prefijos y permisos del jugador
lp user <jugador> parent add <grupo>                 # Agregar a un grupo
lp user <jugador> parent remove <grupo>              # Sacar de un grupo
lp user <jugador> parent set <grupo>                 # Reemplazar todos sus grupos por uno solo
lp user <jugador> parent addtemp <grupo> 7d          # Dar un rango temporal (ej: 7d, 12h, 30m)
lp user <jugador> permission set <nodo> true         # Dar un permiso puntual a un jugador
lp user <jugador> permission check <nodo>            # Comprobar si tiene un permiso y por qué
```

### Grupos
```text
lp listgroups                                        # Listar todos los grupos
lp creategroup <grupo>                               # Crear grupo
lp deletegroup <grupo>                               # Borrar grupo
lp group <grupo> info                                # Ver peso, prefijo y padres del grupo
lp group <grupo> listmembers                         # Ver qué jugadores están en ese grupo
lp group <grupo> permission set <nodo> true          # Otorgar permiso al grupo
lp group <grupo> permission unset <nodo>             # Quitar permiso definido en el grupo
lp group <grupo> meta setprefix <prioridad> "<txt>"  # Cambiar prefijo
lp group <grupo> meta setsuffix <prioridad> "<txt>"  # Agregar sufijo después del nombre
```

### Diagnóstico (encontrar qué permiso pide un comando)
Si no sabés qué nodo de permiso pide un mod o comando:
```text
lp verbose on <jugador>
```
Ejecutá el comando en el juego y LuckPerms te va a mostrar en consola/chat el **nodo exacto** que se consultó. Después apagalo con:
```text
lp verbose off
```

---

## 4. Nodos de permisos útiles en este servidor

| Mod | Nodo de permiso | Qué habilita |
|---|---|---|
| **Essential Commands** | `rift_essentials.command.home` / `.home.set` / `.home.delete` | `/home`, `/sethome`, `/delhome` |
| **Essential Commands** | `rift_essentials.command.tpa` / `.tpa.respond` | `/tpa`, `/tpaaccept`, `/tpadeny` |
| **Essential Commands** | `rift_essentials.command.back` | `/back` (volver al punto de muerte o TP previo) |
| **Essential Commands** | `rift_essentials.command.warp` / `.warp.manage` | Usar warps / crear y borrar warps |
| **Essential Commands** | `rift_essentials.command.tphere` / `.tppos` | Traer jugador / teletransporte a coordenadas |
| **Essential Commands** | `rift_essentials.command.fly` / `.heal` / `.feed` / `.god` | Utilidades de moderación/admin |
| **Essential Commands** | `rift_essentials.command.workbench` / `.enderchest` | `/craft` y `/ec` portátiles |
| **Essential Commands** | `rift_essentials.command.nick` / `.broadcast` | Cambiar apodo / enviar anuncios |
| **Simple Voice Chat** | `voicechat.listen` / `voicechat.speak` / `voicechat.groups` | Escuchar, hablar y crear grupos de voz |
| **Simple Voice Chat** | `voicechat.admin` | Administrar chat de voz |
| **Flan** | `flan.claim.admin` | Crear/editar Admin Claims (ej. proteger el Lobby) |
| **WorldEdit** | `worldedit.*` | Todos los comandos de WorldEdit (solo admins/builders) |
| **TAB** | `tab.reload` | Recargar configuración de TAB (`/tab reload`) |
| **LuckPerms** | `luckperms.*` | Administración total de LuckPerms |

---

## 5. Integración con TAB, Chat y colores

- **Orden en TAB:** definido en `modules/minecraft.nix` como `GROUPS:admin,mod,default` (y alfabético dentro de cada grupo). Si creás un grupo nuevo (ej. `vip`), agregalo a esa lista en `modules/minecraft.nix` si querés darle un orden específico.
- **Recargar cambios visuales:** LuckPerms aplica cambios de chat al instante; para refrescar el TAB inmediatamente usá `tab reload`.
- **Códigos de color rápidos para prefijos (`&`):**
  - `&b` cian · `&6` dorado · `&e` amarillo · `&a` verde · `&c` rojo · `&f` blanco · `&7` gris claro · `&8` gris oscuro
  - `&l` **negrita** · `&o` *cursiva* · `&r` reset

---

## 6. Respaldo y migración de permisos

La base de datos de LuckPerms vive en `/srv/minecraft-neoforge/config/luckperms/` (por lo que **no se borra** cuando borrás `/srv/minecraft-neoforge/world`, y **sí se incluye** en el backup diario `minecraft-backup`).

También podés exportar/importar un snapshot legible en cualquier momento desde `rcon-cli`:
```text
lp export permisos-backup        # Guarda en config/luckperms/permisos-backup.json.gz
lp import permisos-backup        # Restaura desde ese archivo
```
