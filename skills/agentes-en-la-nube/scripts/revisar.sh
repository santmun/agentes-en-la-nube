#!/usr/bin/env bash
# Revisa que todo esté en orden. Solo lee:  ssh nube 'bash -s' < revisar.sh
export PATH="$HOME/.local/bin:$PATH" XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
MAL=0
ok(){ echo "OK     $*"; }; no(){ echo "FALTA  $*"; MAL=1; }; av(){ echo "AVISO  $*"; }
hay(){ command -v "$1" >/dev/null 2>&1; }
corto(){ timeout 20 "$@" </dev/null 2>/dev/null; }

[ "$(id -u)" != 0 ] && ok "no es el administrador" || no "los agentes no deben correr como root"
corto sudo -n true && av "este usuario tiene permisos de administrador" || ok "sin permisos de administrador"
[ "$(loginctl show-user "$(id -un)" -p Linger --value 2>/dev/null)" = yes ] && ok "sigue corriendo aunque nadie esté conectado" || no "falta: loginctl enable-linger $(id -un) (como root)"
L="$(df -BG --output=avail "$HOME" | tail -1 | tr -dc 0-9)"; [ "$L" -ge 10 ] && ok "$L GB libres" || av "solo $L GB libres"
if hay node && node -e 'const [a,b]=process.versions.node.split(".").map(Number);process.exit(a>22||(a==22&&b>=13)?0:1)'; then ok "node $(node -v)"; else no "Node 22.13 o más nuevo"; fi

if hay t3; then
  ok "T3 Code $(corto t3 --version | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)"
  [ "$(systemctl --user is-active t3code 2>/dev/null)" = active ] && ok "T3 Code está corriendo" || no "T3 Code no está corriendo: t3 up"
  corto t3 mcp url --json | jq -e '.connect==true' >/dev/null 2>&1 && ok "T3 Connect conectado" || no "T3 Connect sin conexión: t3 up"
  P="$(ss -Hltnp 2>/dev/null | grep -E '"(t3|node)"' | awk '{print $4}' | grep -vE '^(127\.|\[::1\])' | xargs)"
  [ -z "$P" ] && ok "T3 Code no abre puertos hacia afuera" || no "hay puertos abiertos hacia afuera: $P (T3CODE_HOST=127.0.0.1 en ~/.t3/service.env)"
else no "T3 Code"; fi

N=0
if hay claude; then corto claude auth status | jq -e '.loggedIn==true' >/dev/null 2>&1 && { ok "Claude con sesión"; N=1; } || av "Claude instalado, sin sesión"; fi
if hay codex; then timeout 20 codex login status </dev/null 2>&1 | grep -qi '^logged in' && { ok "Codex con sesión"; N=1; } || av "Codex instalado, sin sesión"; fi
[ "$N" = 1 ] || av "ningún agente con sesión todavía (Grok Build se ve solo en T3 → Settings → Providers)"
hay gh && corto gh auth status >/dev/null && ok "GitHub con sesión" || av "GitHub sin sesión"
[ -n "$(git config --global user.email)" ] && ok "git sabe quién firma los cambios" || av "falta el nombre y correo de git"

F="$HOME/.config/nube/llaves.env"
if [ -f "$F" ]; then
  [ "$(stat -c %a "$F")" = 600 ] && ok "llaves guardadas: $(cut -d= -f1 "$F" | xargs | sed 's/^$/ninguna/')" || no "chmod 600 $F"
fi
[ -d "$HOME/proyectos" ] && ok "proyectos: $(ls "$HOME/proyectos" | xargs | sed 's/^$/ninguno/')"
[ "$MAL" = 0 ] && echo "TODO LO NECESARIO ESTÁ" || { echo "HAY COSAS POR ARREGLAR"; exit 1; }
