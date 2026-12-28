# Conectar

## T3 Code

En el servidor, en segundo plano, y luego lee el enlace:

```bash
ssh nube 'export PATH="$HOME/.local/bin:$PATH" XDG_RUNTIME_DIR=/run/user/$(id -u); cd ~; nohup setsid t3 up --connect --yes > ~/.instalacion/t3-up.log 2>&1 < /dev/null & sleep 20; cat ~/.instalacion/t3-up.log'
```

Dale el enlace y el código que salen ahí. Ahí mismo dice cuándo vence (10 minutos cuando se probó). Lo abre en cualquier aparato y entra con su cuenta; si no tiene, la crea. Que recuerde cuál usó: es la misma para todos sus aparatos.

Al aprobar, el mismo comando instala el servicio, que vuelve solo si el servidor se reinicia. No hace falta abrir puertos: la conexión sale del servidor.

## El celular

App **T3 Code** en [iPhone](https://apps.apple.com/us/app/t3-code-remote-claude-more/id6787819824) o [Android](https://play.google.com/store/apps/details?id=com.t3tools.t3code), o https://app.t3.codes en el navegador. Con la misma cuenta, el servidor aparece solo.

## Los agentes

En T3: **Settings → Providers**. Arriba se escoge la máquina: **tiene que decir el nombre del servidor**. Si también tiene T3 en su computadora, es muy fácil iniciar sesión ahí por error y creer que ya quedó.

- **Claude:** entra con su suscripción. Claude le da un código; lo pega **en T3**, nunca en el chat.
- **Codex:** T3 enseña un código que se escribe en la página de OpenAI. La primera vez hay que activar «device code» en la seguridad de su cuenta de ChatGPT.
- **Grok Build:** inicia sesión desde ahí mismo; ya viene dentro de T3 y necesita un plan de pago.

Al terminar corre `revisar.sh`. Prueba con un saludo:

```bash
ssh nube 'cd ~ && mkdir -p proyectos/prueba && cd proyectos/prueba && (git rev-parse -q --git-dir || git init -q) && t3 project add . ; t3 thread start . "Di hola y qué modelo eres" --title Prueba --wait'
```

Usa el agente que T3 tenga de fábrica. Para probar otro agrega `--provider` y `--model`, los dos juntos. Los nombres son `claudeAgent`, `codex` y `cursor` (Grok Build); el modelo lo ve la persona en T3, pregúntaselo. Si `--wait` termina con código 2, el agente está esperando una respuesta.

## Permisos

En T3, **Settings → Threads → New threads → Permissions**. Viene en **Full access**: el agente corre comandos, sube cambios y usa las llaves sin preguntar. Dile eso con estas palabras y que escoja:

- **Auto:** aprueba solo lo de rutina y pregunta por lo arriesgado. Recomiéndalo: es el que sirve para dejarlos trabajando.
- **Supervised:** pregunta antes de cada comando y cada cambio. Bueno para aprender viendo. Si nadie contesta, el trabajo se queda parado.
- **Full access:** para quien ya confía en cómo encarga, con llaves que tengan tope.

Que mire que el cambio quedó en el servidor, no en su computadora. En GitHub, proteger la rama principal es lo que de verdad impide que un agente la cambie; en repositorios privados puede pedir un plan de pago.

**Los conectores de su cuenta de Claude** (Gmail, Drive, Notion…) suelen aparecer solos en el Claude del servidor. Codex y Grok Build no los tienen; los suyos se agregan aparte.

## GitHub

```bash
ssh nube 'nohup setsid gh auth login --hostname github.com --git-protocol https --web > ~/.instalacion/gh.log 2>&1 < /dev/null & sleep 6; cat ~/.instalacion/gh.log'
```

Le das el código y la página: github.com/login/device. Después, `gh auth setup-git` y su nombre y correo de git, los mismos que usa en su computadora.

Avísale: con esto los agentes ven los mismos repositorios que esa cuenta. Si quiere limitarlo a unos cuantos, que cree un token «fine-grained» solo para esos y se guarde como llave `GH_TOKEN`.
