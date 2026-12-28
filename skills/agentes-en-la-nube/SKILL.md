---
name: agentes-en-la-nube
description: Monta en un servidor propio (VPS) un lugar donde Claude Code, Codex y Grok Build trabajan aunque la computadora esté apagada, y se manejan desde el celular con T3 Code. Primero ayuda a decidir si conviene, luego hace las preguntas, instala todo y lo comprueba. Úsalo cuando la persona diga «quiero mis agentes en la nube», «Claude Code en un VPS», «usar Claude Code desde el celular», «instala T3 Code», «que trabaje con mi compu apagada», «conecta mi bot a mis agentes», o cuando ya lo tenga y algo falle, quiera agregar un proyecto o una llave, actualizar o desinstalar.
---

# Agentes en la nube

Tú haces la instalación. La persona solo decide, paga su servidor e inicia sesión en sus cuentas. Probablemente nunca ha abierto una terminal: háblale con palabras de todos los días, una cosa a la vez.

**Qué va a tener:** un servidor siempre prendido con sus proyectos y sus agentes. T3 Code es la app con la que les escribe desde el celular, la web o la computadora. Si quiere, otro asistente (Grok Bot, ChatGPT, Claude) también les puede encargar trabajo.

## Reglas

1. **Las llaves y contraseñas nunca pasan por el chat.** Ni los códigos que da una página al iniciar sesión: esos se escriben en la página o en T3. Si te pega uno, no lo uses ni lo repitas; dile dónde va y que lo cambie si era una llave.
2. **Pide un sí antes de** comprar, borrar, abrir un puerto, conectar un asistente externo o tocar un servidor donde ya corre algo. Comprar, aceptar términos y dar permisos lo hace la persona.
3. **No toques lo que ya estaba.** En un servidor con algo corriendo, los agentes viven en su propio usuario y con sus propios programas. No actualices, reinicies ni cierres nada ajeno.
4. **Los agentes no son administradores.** El usuario `nube` nunca recibe `sudo`.
5. **Comprueba antes de decir «listo».** `revisar.sh` y un trabajo real de prueba, no tu impresión.
6. **Lo que cambia se busca hoy.** Precios, planes y pasos de una página: ábrela. Si la documentación de [T3 Code](https://t3.codes/docs) contradice este skill, manda la documentación, y avísale.
7. **No le pidas correr comandos** que puedas correr tú. La excepción es guardar una llave, para que tú no la veas.
8. **T3 empieza en acceso completo.** Los agentes no preguntan antes de actuar hasta que la persona lo cambie. Explícaselo antes del primer encargo ([permisos](references/conectar.md#permisos)). Pedirles por escrito que pregunten ayuda, pero no los detiene.

## Cómo correr los programas

`scripts/` está en la carpeta de este skill, no donde estás trabajando: usa la ruta completa, entre comillas; aquí se escribe `$SKILL`. En Windows corre todo desde **Git Bash**, no PowerShell (viene con Git; si falta, que lo instale). Se mandan así. Los que instalan dicen `LISTO` al final; si no lo dicen, no terminaron:

```bash
tr -d '\r' < "$SKILL/scripts/PROGRAMA.sh" | ssh nube 'bash -s -- OPCIONES'
```

## Cómo va

Lleva el avance en `nube-agentes.md`, en la carpeta donde estén: qué decidió, la IP, el usuario, qué pasos quedaron. Sin llaves ni códigos. Si ya existe, léelo y sigue desde ahí.

### 1. ¿Le conviene?

Lee [decidir](references/decidir.md). Pregunta, de una en una y con opciones:

1. ¿Qué te gustaría encargarles cuando no estás en tu computadora? (Si no se le ocurre nada, probablemente no lo necesita todavía. Díselo.)
2. ¿Qué agentes ya pagas: Claude, ChatGPT, Grok Build?
3. ¿Ya tienes un servidor? ¿Corre algo ahí?
4. ¿Tus proyectos están en GitHub, solo en tu computadora, o todavía no tienes?
5. ¿Quieres que otro asistente también les pueda mandar trabajo? (Se puede dejar para después.)

Contesta con una recomendación clara: sí, todavía no, o una opción más simple. Di cuánto costaría al mes con el precio de hoy. **Sigue solo con su sí.**

### 2. El servidor

Lee [servidor](references/servidor.md): la llave SSH, la compra y la preparación. Primero siempre `--revisar`; enséñale en una frase qué encontraste. Luego `--nuevo` o `--compartido`.

### 3. Los agentes

```bash
tr -d '\r' < "$SKILL/scripts/instalar-agentes.sh" | ssh nube 'bash -s -- claude codex'
```

Solo los que ya paga. Después, [conectar](references/conectar.md): T3 Code, el celular, cada agente y GitHub.

### 4. Sus proyectos y sus llaves

Clona los proyectos en `~/proyectos/`, instala lo que piden y corre sus pruebas **en el servidor**. Lo que solo vive en su computadora no existe allá: ofrécele subirlo a un repositorio privado, y antes busca llaves en los archivos y en la historia. Si no tiene GitHub, que cree la cuenta. Si no quiere, copia la carpeta con `scp -r`, sin `.env*` ni `node_modules`, y avísale que ahí no hay respaldo. Para las llaves, [llaves](references/llaves.md).

Escribe `~/.claude/CLAUDE.md` y `~/.codex/AGENTS.md` en el servidor con [esta plantilla](references/instrucciones.md), con lo que te contó. Si ya hay uno, agrega; no lo reemplaces.

### 5. Que se vea trabajar

```bash
tr -d '\r' < "$SKILL/scripts/revisar.sh" | ssh nube 'bash -s'
```

Con todo en orden, pídele a uno de sus agentes un cambio chico y real en uno de sus proyectos, en una rama aparte y sin publicar. **Revisa tú el resultado**: el cambio, no lo que dice el agente. Si todavía no tiene proyectos, que haga una página sencilla en una carpeta nueva.

Luego que lo intente la persona desde su celular, con la computadora cerrada. Ese es el momento en que de verdad quedó.

### 6. Otro asistente (opcional)

Solo si lo pidió y lo anterior ya funciona: [bot](references/bot.md).

### 7. Entrega

Corto: qué quedó, qué no comprobaste, cuánto paga al mes y a quién, tres cosas que ya puede pedir según lo que te contó en la primera pregunta, y qué hacer si algo falla ([mantenimiento](references/mantenimiento.md)).

## Si ya lo tiene y algo falla

Empieza por `revisar.sh`: dice qué falta. Luego [mantenimiento](references/mantenimiento.md).
