#!/usr/bin/env bash
# Instala los agentes para el usuario que lo corre. Sin root:
#   ssh nube 'bash -s -- claude codex' < instalar-agentes.sh
# T3 Code y Node van siempre. No inicia sesión en nada.
set -euo pipefail
[ "$(id -u)" != 0 ] || { echo "ERROR: córrelo con el usuario de los agentes, no con root"; exit 1; }
cd "$HOME"; mkdir -p .local/bin proyectos memoria .config/nube .t3 .instalacion
export PATH="$HOME/.local/bin:$HOME/.local/node/bin:$PATH"
paso(){ local n="$1"; shift; if "$@" </dev/null >".instalacion/$n.log" 2>&1; then echo "OK    $n"; else echo "FALLA $n: $(tail -n 2 ".instalacion/$n.log" | tr '\n' ' ')"; FALLAS=1; fi; }
FALLAS=0

node_oficial(){
  command -v node >/dev/null && node -e 'const [a,b]=process.versions.node.split(".").map(Number);process.exit(a>22||(a==22&&b>=13)?0:1)' && return 0
  local a; case "$(uname -m)" in x86_64) a=x64;; aarch64) a=arm64;; *) echo "procesador no soportado"; return 1;; esac
  local t; t="$(mktemp -d)"; local u=https://nodejs.org/dist/latest-v24.x
  curl -fsSL "$u/SHASUMS256.txt" -o "$t/sumas" || return 1
  local f; f="$(awk -v s="linux-$a.tar.xz" 'index($2,s){print $2}' "$t/sumas")"; [ -n "$f" ] || return 1
  curl -fsSL "$u/$f" -o "$t/$f" || return 1
  (cd "$t" && grep " $f\$" sumas | sha256sum -c -) || return 1
  rm -rf .local/node && mkdir -p .local/node && tar -xJf "$t/$f" -C .local/node --strip-components=1 || return 1
  local b; for b in node npm npx; do ln -sf "$HOME/.local/node/bin/$b" ".local/bin/$b"; done
  rm -rf "$t"
}
bajar(){ local t; t="$(mktemp)"; curl -fsSL "$1" -o "$t" || return 1; "$2" "$t"; local r=$?; rm -f "$t"; return $r; }
codex_npm(){ npm install -g --prefix "$HOME/.local" --no-audit --no-fund @openai/codex; }

paso node node_oficial
paso t3 bajar https://t3.codes/install.sh sh
for a in "$@"; do case "$a" in
  claude) paso claude bajar https://claude.ai/install.sh bash;;
  codex) paso codex codex_npm;;
  grok) echo "OK    grok viene dentro de T3 Code";;
  *) echo "AVISO: no conozco «$a»; T3 Code lo puede instalar desde Settings → Providers";;
esac; done

# T3 solo escucha dentro del servidor: se llega a él por T3 Connect, no por un puerto abierto.
grep -q '^T3CODE_HOST=' .t3/service.env 2>/dev/null || echo 'T3CODE_HOST=127.0.0.1' >> .t3/service.env
chmod 600 .t3/service.env

# Llaves: un archivo que solo lee este usuario, cargado en cada terminal.
cat > .config/nube/cargar.sh <<'X'
# Carga ~/.config/nube/llaves.env sin ejecutar su contenido.
if [ -r "$HOME/.config/nube/llaves.env" ]; then
  while IFS= read -r _l || [ -n "$_l" ]; do
    case "$_l" in [A-Z]*=*) export "${_l%%=*}=${_l#*=}";; esac
  done < "$HOME/.config/nube/llaves.env"
  unset _l
fi
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH";; esac
X
cat > .local/bin/nube-llave <<'X'
#!/usr/bin/env bash
# nube-llave NOMBRE   pide el valor sin enseñarlo y lo guarda
# nube-llave --lista  enseña solo los nombres
# nube-llave --quitar NOMBRE
set -euo pipefail; umask 077
f="$HOME/.config/nube/llaves.env"; mkdir -p "${f%/*}"; touch "$f"; chmod 600 "$f"
valida(){ [[ "$1" =~ ^[A-Z][A-Z0-9_]+$ ]] || { echo "El nombre va en mayúsculas, por ejemplo APIFY_TOKEN"; exit 1; }; case "$1" in PATH|HOME|SHELL|USER|LD_*|BASH_*|NODE_OPTIONS) echo "Ese nombre está reservado"; exit 1;; esac; }
quita(){ local t; t="$(mktemp "$f.XXXX")"; grep -v "^$1=" "$f" > "$t" || true; mv "$t" "$f"; }
case "${1:-}" in
  --lista) cut -d= -f1 "$f"; exit;;
  --quitar) valida "${2:-}"; quita "$2"; echo "$2 quitada"; exit;;
esac
valida "${1:-}"
if [ -t 0 ]; then read -rsp "Pega el valor de $1 (no se ve) y presiona Enter: " v; echo; else IFS= read -r v; fi
[ -n "$v" ] || { echo "Vacío: no guardé nada"; exit 1; }
quita "$1"; printf '%s=%s\n' "$1" "$v" >> "$f"; echo "$1 guardada (${#v} caracteres)"
X
chmod 700 .local/bin/nube-llave; touch .config/nube/llaves.env; chmod 600 .config/nube/llaves.env
L='. "$HOME/.config/nube/cargar.sh"'
touch .bashrc .profile
grep -qxF "$L" .profile || printf '\n%s\n' "$L" >> .profile
# Va al principio: .bashrc se detiene pronto cuando nadie está escribiendo.
grep -qxF "$L" .bashrc || { t="$(mktemp)"; { printf '%s\n' "$L"; cat .bashrc; } > "$t"; cat "$t" > .bashrc; rm -f "$t"; }
[ -f memoria/MEMORY.md ] || printf '# Memoria compartida\n\nUna línea por cosa que valga la pena recordar, con la fecha.\n' > memoria/MEMORY.md

[ "$FALLAS" = 0 ] && echo LISTO || { echo "Revisa ~/.instalacion/"; exit 1; }
