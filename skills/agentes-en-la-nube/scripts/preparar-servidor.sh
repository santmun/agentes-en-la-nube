#!/usr/bin/env bash
# Prepara un Ubuntu para los agentes. Se corre como root, desde la computadora de la persona:
#   ssh root@IP 'bash -s -- --revisar'    < preparar-servidor.sh   (solo mira)
#   ssh root@IP 'bash -s -- --nuevo'      < preparar-servidor.sh   (servidor recién comprado)
#   ssh root@IP 'bash -s -- --compartido' < preparar-servidor.sh   (ya hay algo corriendo ahí)
# Se puede repetir: lo que ya está, se queda.
set -euo pipefail
MODO="${1:---revisar}"; USUARIO="${2:-nube}"
di(){ printf '%s\n' "$*"; }
[ "$(id -u)" = 0 ] || { di "ERROR: esto se corre como root"; exit 1; }
[[ "$USUARIO" =~ ^[a-z][a-z0-9_-]{0,30}$ ]] || { di "ERROR: nombre de usuario no válido"; exit 1; }
. /etc/os-release
PUERTO="$( { sshd -T 2>/dev/null || true; } | awk '$1=="port"{print $2; exit}')"; PUERTO="${PUERTO:-22}"
RAM="$(awk '/MemTotal/{printf "%.0f",$2/1048576}' /proc/meminfo)"
LIBRE="$(df -BG --output=avail / | tail -1 | tr -dc 0-9)"

di "Sistema: $PRETTY_NAME · $(uname -m) · $(nproc) núcleos · ${RAM} GB de memoria · ${LIBRE} GB libres"
di "Personas con carpeta: $(awk -F: '$3>=1000&&$3<60000{print $1}' /etc/passwd | xargs)"
di "Puertos que contestan hacia afuera: $(ss -Hltn 2>/dev/null | awk '{print $4}' | grep -vE '^(127\.|\[::1\])' | sed 's/.*://' | sort -un | xargs)"
di "Servicios que no son del sistema: $(find /etc/systemd/system -maxdepth 1 -type f -name '*.service' -printf '%f ' 2>/dev/null)"
id "$USUARIO" >/dev/null 2>&1 && di "El usuario $USUARIO ya existe" || di "El usuario $USUARIO no existe todavía"
[ "$ID" = ubuntu ] || di "AVISO: probado solo en Ubuntu 24.04"
[ "$RAM" -ge 4 ] || di "AVISO: con menos de 4 GB los agentes se quedan sin memoria"
[ "$LIBRE" -ge 15 ] || di "AVISO: quedan menos de 15 GB libres"
case "$MODO" in --revisar) exit 0;; --nuevo|--compartido);; *) di "ERROR: modo desconocido $MODO"; exit 1;; esac

LLAVES=/root/.ssh/authorized_keys
[ -s "$LLAVES" ] || { di "ERROR: root no tiene una llave SSH. Sin ella no se cierra la contraseña ni se crea el usuario"; exit 1; }

export DEBIAN_FRONTEND=noninteractive NEEDRESTART_SUSPEND=1   # sin reiniciar servicios de nadie
BASICO="git gh jq ripgrep curl ca-certificates xz-utils unzip build-essential python3"
di "Instalando herramientas básicas..."
apt-get update -qq </dev/null
if [ "$MODO" = --compartido ]; then
  # Uno por uno: el que obligue a actualizar o quitar algo que ya está, no se instala.
  SIRVEN=""; SALTADOS=""
  for p in $BASICO; do
    if apt-get install -s --no-upgrade "$p" </dev/null 2>/dev/null | grep -qE '^(Inst [^ ]+ \[|Remv )'; then SALTADOS="$SALTADOS $p"; else SIRVEN="$SIRVEN $p"; fi
  done
  BASICO="$SIRVEN"
  [ -z "$SALTADOS" ] || di "AVISO: no instalé$SALTADOS, porque cambiaría programas que ya usa este servidor"
fi
[ -z "$BASICO" ] || apt-get install -y -qq --no-upgrade $BASICO </dev/null >/dev/null

if ! id "$USUARIO" >/dev/null 2>&1; then
  adduser --disabled-password --gecos "" "$USUARIO" </dev/null >/dev/null
  di "Usuario $USUARIO creado, sin contraseña y sin permisos de administrador"
fi
CASA="$(getent passwd "$USUARIO" | cut -d: -f6)"
install -d -m 700 -o "$USUARIO" -g "$USUARIO" "$CASA/.ssh"
touch "$CASA/.ssh/authorized_keys"
# Las mismas llaves con las que hoy se entra como root.
while IFS= read -r l; do
  [ -z "$l" ] && continue
  case "$l" in \#*|*command=*) continue;; esac   # las restringidas no sirven para entrar
  grep -qxF -- "$l" "$CASA/.ssh/authorized_keys" || printf '%s\n' "$l" >> "$CASA/.ssh/authorized_keys"
done < "$LLAVES"
[ -s "$CASA/.ssh/authorized_keys" ] || { di "ERROR: ninguna llave de root sirve para el usuario $USUARIO"; exit 1; }
chown "$USUARIO:$USUARIO" "$CASA/.ssh/authorized_keys"; chmod 600 "$CASA/.ssh/authorized_keys"
chmod 750 "$CASA"
loginctl enable-linger "$USUARIO"   # sus programas siguen vivos sin nadie conectado

if [ "$MODO" = --nuevo ]; then
  apt-get install -y -qq --no-upgrade ufw unattended-upgrades </dev/null >/dev/null
  ufw allow "$PUERTO/tcp" >/dev/null; ufw --force enable >/dev/null
  printf 'APT::Periodic::Update-Package-Lists "1";\nAPT::Periodic::Unattended-Upgrade "1";\n' > /etc/apt/apt.conf.d/20auto-upgrades
  printf 'PasswordAuthentication no\nKbdInteractiveAuthentication no\n' > /etc/ssh/sshd_config.d/00-solo-llave.conf
  mkdir -p /run/sshd
  if sshd -t; then systemctl reload ssh 2>/dev/null || true; di "Entrada solo con llave SSH; firewall abierto nada más en el puerto $PUERTO"
  else rm -f /etc/ssh/sshd_config.d/00-solo-llave.conf; di "AVISO: no se cerró la entrada con contraseña; la configuración daba error"; fi
  if [ "$RAM" -le 8 ] && [ -z "$(swapon --show --noheadings)" ]; then
    if fallocate -l 4G /swapfile && chmod 600 /swapfile && mkswap /swapfile >/dev/null && swapon /swapfile; then
      grep -q '^/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' >> /etc/fstab
      di "4 GB de memoria de respaldo en disco"
    else rm -f /swapfile; di "AVISO: no se pudo crear la memoria de respaldo"; fi
  fi
else
  di "Servidor compartido: no toqué el firewall, el SSH ni lo que ya corría"
fi
di "LISTO"
