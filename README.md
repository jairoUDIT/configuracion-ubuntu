# Administración de Sistemas Linux — Menú interactivo en Bash

Conjunto de scripts en Bash que ofrecen un **menú interactivo por terminal** para realizar las tareas más habituales de administración de un sistema Linux (Debian/Ubuntu): red, firewall, contraseñas, usuarios y grupos, permisos, propietarios y un servidor DNS local con `dnsmasq` para el dominio `nexora.local`.

El script principal (`admin.sh`) funciona como menú raíz y lanza cada módulo; al salir de un módulo (opción `0`) se vuelve al menú principal.

---

## Índice

- [Estructura del proyecto](#estructura-del-proyecto)
- [Requisitos](#requisitos)
- [Instalación y ejecución](#instalación-y-ejecución)
- [Menú principal](#menú-principal-adminsh)
- [Módulos](#módulos)
  - [1. Administración de red](#1-administración-de-red-adm_networksh)
  - [2. Administración de firewall](#2-administración-de-firewall-adm_firewallsh)
  - [3. Gestor de contraseñas](#3-gestor-de-contraseñas-adm_passwdsh)
  - [4. Usuarios y grupos](#4-usuarios-y-grupos-adm_users_groupsh)
  - [5. Permisos](#5-permisos-adm_permisossh)
  - [6. Propietarios](#6-propietarios-adm_propietariossh)
  - [7. DNS local (dnsmasq)](#7-dns-local-dnsmasq-adm_dnsmasqsh)
- [Limitaciones conocidas](#limitaciones-conocidas)

---

## Estructura del proyecto

```
.
├── admin.sh               # Menú principal (requiere root)
├── adm_network.sh         # Administración de red (ip, nmcli, /etc/hosts)
├── adm_firewall.sh        # Administración del firewall (ufw)
├── adm_passwd.sh          # Generación y políticas de contraseñas (openssl, passwd, chage)
├── adm_users_group.sh     # Usuarios y grupos (adduser, deluser, groupadd, usermod, gpasswd)
├── adm_permisos.sh        # Permisos de archivos y directorios (chmod)
├── adm_propietarios.sh    # Propietario y grupo de archivos (chown, chgrp)
└── adm_dnsmasq.sh         # DNS local para nexora.local (dnsmasq)
```

## Requisitos

- Distribución basada en **Debian/Ubuntu** (se usan `apt`, `adduser` y `deluser`).
- Ejecutar como **root** (o con `sudo`).
- Herramientas utilizadas:

| Módulo | Paquetes / comandos |
|---|---|
| Red | `iproute2` (`ip`), `NetworkManager` (`nmcli`), `iputils-ping`, `dnsutils` (`nslookup`) |
| Firewall | `ufw` |
| Contraseñas | `openssl`, `passwd`, `chage`, `usermod` |
| Usuarios y grupos | `adduser`, `deluser`, `groupadd`, `usermod`, `gpasswd` |
| Permisos / Propietarios | `coreutils` (`chmod`, `chown`, `chgrp`, `stat`, `ls`) |
| DNS local | `dnsmasq` (se instala desde el propio menú), `dnsutils`, `iproute2` (`ss`), `systemd` |

## Instalación y ejecución

```bash
# 1. Dar permisos de ejecución a todos los scripts
chmod +x *.sh

# 2. Ejecutar el menú principal DESDE el directorio de los scripts
sudo ./admin.sh
```

> ⚠️ `admin.sh` lanza los módulos con rutas relativas (`./adm_network.sh`, etc.), por lo que **debe ejecutarse desde la carpeta donde están los scripts**.

Cada módulo también puede ejecutarse por separado, por ejemplo `sudo ./adm_firewall.sh`.

---

## Menú principal (`admin.sh`)

Comprueba que se ejecuta como root (`$EUID -ne 0` → sale con error) y muestra:

| Opción | Acción |
|---|---|
| 1 | Administración de red |
| 2 | Administración de firewall |
| 3 | Administración de contraseñas |
| 4 | Administración de usuarios y grupos |
| 5 | Administración de permisos |
| 6 | Administración de propietarios |
| 7 | Administración de DNS local (dnsmasq) |
| 8 | Salir |

---

## Módulos

### 1. Administración de red (`adm_network.sh`)

| Opción | Acción | Comandos |
|---|---|---|
| 1 | Consultar interfaces, IPv4, máscara y puerta de enlace | `ip addr show`, `ip route show` |
| 2 | Añadir o eliminar una IPv4 secundaria en una interfaz | `ip addr add` / `ip addr del` |
| 3 | Ping a localhost, a la puerta de enlace y a `google.com` | `ping -c 4` |
| 4 | Asociar una IP al nombre `servidor-empresa` y comprobar la resolución | añade línea a `/etc/hosts` + `ping` |
| 5 | Mostrar los servidores DNS y comprobar la resolución | `cat /etc/resolv.conf`, `nslookup google.com` |
| 6 | Configurar IP estática, máscara, puerta de enlace y DNS | `nmcli con mod ... ipv4.method manual`, `nmcli con up` |
| 7 | Restaurar la configuración a DHCP y verificarla | `nmcli con mod ... ipv4.method auto`, `ip addr show` |
| 0 | Volver al menú principal | |

> En las opciones 6 y 7 se pide "interfaz", pero `nmcli con mod` espera el **nombre de la conexión** de NetworkManager (consultable con `nmcli con show`), que no siempre coincide con el nombre de la interfaz.

### 2. Administración de firewall (`adm_firewall.sh`)

Basado en **UFW**.

| Opción | Acción | Comando |
|---|---|---|
| 1 | Consultar estado | `ufw status verbose` |
| 2 | Activar firewall | `ufw enable` |
| 3 | Desactivar firewall | `ufw disable` |
| 4 | Políticas predeterminadas (permitir/denegar entrante o saliente) | `ufw default allow|deny incoming|outgoing` |
| 5 | Permitir un puerto TCP/UDP | `ufw allow <puerto>/<protocolo>` |
| 6 | Bloquear un puerto TCP/UDP | `ufw deny <puerto>/<protocolo>` |
| 0 | Volver al menú principal | |

> Si se administra la máquina por SSH, permitir el puerto 22 (`22/tcp`) **antes** de activar el firewall o de denegar el tráfico entrante.

### 3. Gestor de contraseñas (`adm_passwd.sh`)

| Opción | Acción | Comando |
|---|---|---|
| 1 | Generar una contraseña segura (base64 o hexadecimal) | `openssl rand -base64|-hex <n>` |
| 2 | Generar varias contraseñas seguras | `openssl rand` en bucle |
| 3 | Cambiar la contraseña de un usuario | `passwd <usuario>` |
| 4 | Consultar el estado de la contraseña | `chage -l <usuario>` |
| 5 | Bloquear (`b`) o desbloquear (`d`) un usuario | `usermod -L` / `usermod -U` |
| 6 | Consultar la política de caducidad | `chage -l <usuario>` |
| 7 | Configurar días máximos de validez | `chage -M <días> <usuario>` |
| 8 | Obligar a cambiar la contraseña en el próximo inicio de sesión | `chage -d 0 <usuario>` |
| 0 | Volver al menú principal | |

> La "longitud" indicada en las opciones 1 y 2 es el **número de bytes aleatorios**, no de caracteres: en hexadecimal la contraseña tendrá el doble de caracteres y en base64 aproximadamente 4/3.

### 4. Usuarios y grupos (`adm_users_group.sh`)

| Opción | Acción | Comando |
|---|---|---|
| 1 | Crear un usuario (interactivo) | `adduser <usuario>` |
| 2 | Eliminar un usuario, opcionalmente con su carpeta personal | `deluser [--remove-home] <usuario>` |
| 3 | Crear un grupo | `groupadd <grupo>` |
| 4 | Añadir un usuario a un grupo | `usermod -aG <grupo> <usuario>` |
| 5 | Quitar un usuario de un grupo | `gpasswd -d <usuario> <grupo>` |
| 6 | Consultar un usuario (UID, GID, grupos) | `id <usuario>` |
| 7 | Listar todos los usuarios y grupos | `cat /etc/passwd`, `cat /etc/group` |
| 8 | Crear varios usuarios seguidos | `adduser` en bucle |
| 0 | Volver al menú principal | |

### 5. Permisos (`adm_permisos.sh`)

| Opción | Acción |
|---|---|
| 1 | Ver permisos de un archivo/directorio en formato simbólico (`ls -ld`) y numérico (`stat -c %a`) |
| 2 | Ver permisos de varios archivos/directorios |
| 3 | Cambiar permisos en formato numérico (validado: 3 cifras de 0 a 7, ej. `755`) |
| 4 | Cambiar permisos en formato simbólico (quién `u/g/o/a`, operación `+/-/=`, permisos `rwx`) |
| 5 | Aplicar permisos de ejemplo predefinidos (ver tabla) |
| 0 | Volver al menú principal |

Permisos de ejemplo de la opción 5:

| Tipo | Uso | Octal |
|---|---|---|
| Archivo público | Todos leen, solo el propietario escribe | `644` |
| Archivo privado | Solo el propietario lee y escribe | `600` |
| Archivo de grupo | Propietario y grupo leen y escriben | `660` |
| Programa | Propietario `rwx`, grupo `r-x` | `750` |
| Directorio público | Todos acceden, solo el propietario modifica | `755` |
| Directorio privado | Solo el propietario | `700` |
| Directorio compartido | Propietario y grupo todo, otros nada | `770` |

Todas las opciones comprueban antes que la ruta exista.

### 6. Propietarios (`adm_propietarios.sh`)

| Opción | Acción | Comando |
|---|---|---|
| 1 | Consultar propietario y grupo | `ls -ld`, `stat -c "%U %G"` |
| 2 | Cambiar el usuario propietario | `chown <usuario>` |
| 3 | Cambiar el grupo propietario | `chgrp <grupo>` |
| 4 | Cambiar usuario y grupo a la vez | `chown <usuario>:<grupo>` |
| 5 | Cambiar usuario y grupo de varios archivos | `chown` en bucle |
| 0 | Volver al menú principal | |

Valida que la ruta, el usuario (`id`) y el grupo (`getent group`) existan, y pide confirmación (`s/n`) antes de aplicar cualquier cambio.

### 7. DNS local (dnsmasq) (`adm_dnsmasq.sh`)

Gestiona un servidor DNS local para el dominio **`nexora.local`**. Toda la configuración se guarda en:

```
/etc/dnsmasq.d/nexora.conf
```

| Opción | Acción |
|---|---|
| 1 | Instalar `dnsmasq` y crear la configuración base (**sobrescribe** el archivo, pide confirmación) |
| 2 | Comprobar la sintaxis (`dnsmasq --test`) y el estado del servicio |
| 3 | Añadir uno o varios nombres locales (`nombre -> IPv4`) |
| 4 | Listar los nombres locales definidos |
| 5 | Eliminar un nombre local (pide confirmación) |
| 6 | Reiniciar `dnsmasq` y mostrar su estado |
| 7 | Probar la resolución de un nombre contra `127.0.0.1` (`nslookup`) |
| 8 | Comprobar que `dnsmasq` escucha en el puerto 53/UDP (`ss -ulnp`) |
| 0 | Volver al menú principal |

Configuración base que genera la opción 1:

```ini
listen-address=127.0.0.1   # Solo escucha en localhost
bind-interfaces
domain-needed              # No reenvía nombres sin dominio
bogus-priv                 # No reenvía consultas inversas de IPs privadas
server=8.8.8.8             # DNS de reenvío (Google)
server=1.1.1.1             # DNS de reenvío (Cloudflare)
local=/nexora.local/       # nexora.local se resuelve solo localmente
domain=nexora.local
```

Cada nombre añadido se guarda como una línea `address=/<nombre>/<ip>`. El script valida:

- Nombre: solo letras, números, puntos y guiones.
- IP: formato IPv4 con cada octeto entre 0 y 255.
- Que el nombre no esté ya definido (no se permiten duplicados).

Ejemplo de uso:

```text
Opción 1 → instalar y configurar
Opción 3 → web.nexora.local -> 192.168.1.10
Opción 7 → web.nexora.local   (debe devolver 192.168.1.10)
```

> En Ubuntu, `systemd-resolved` ocupa el puerto 53 en `127.0.0.53`. Gracias a `listen-address=127.0.0.1` + `bind-interfaces` normalmente pueden convivir; si `dnsmasq` no arranca, revisa la opción 8 y `journalctl -u dnsmasq`.

---

## Limitaciones conocidas

- **Validación de entradas**: `admin.sh`, `adm_network.sh` y `adm_firewall.sh` comparan la opción con `-eq`; si se introduce texto o se pulsa Intro sin escribir nada, Bash muestra un error del tipo `integer expression expected` (el menú sigue funcionando). Los módulos de red, firewall y contraseñas tampoco validan IPs, puertos, usuarios ni longitudes.
- **Variables sin comillas**: en `adm_network.sh`, `adm_firewall.sh` y `adm_passwd.sh` las variables se pasan sin comillas a los comandos (`$interfaz`, `$usuario`, ...), por lo que una entrada con espacios puede producir resultados inesperados.
- **`/etc/hosts`**: la opción 4 de red añade siempre una línea nueva, aunque `servidor-empresa` ya exista; si se repite, quedan entradas duplicadas.
- **Cambios de IP temporales**: las IPs añadidas con la opción 2 de red (`ip addr add`) se pierden al reiniciar; las de la opción 6 (`nmcli`) sí son persistentes.
- **Contraseñas**: las opciones 4 y 6 de `adm_passwd.sh` ejecutan el mismo comando (`chage -l`). Existe además una opción oculta `9` que cierra el módulo con `exit 0`.
- **Rutas relativas**: `admin.sh` debe ejecutarse desde el directorio de los scripts (ver [Instalación y ejecución](#instalación-y-ejecución)).
