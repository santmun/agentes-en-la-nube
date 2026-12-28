# Agentes en la nube

Un skill para que Claude Code, Codex y Grok Build trabajen en tu propio servidor aunque cierres la computadora, y les escribas desde el celular con [T3 Code](https://t3.codes).

Claude te hace unas preguntas, te dice si te conviene y, si sí, lo instala contigo. No necesitas saber de servidores.

## Cómo se instala

Abre Claude Code y pega esto:

> Instala el skill «agentes-en-la-nube» de https://github.com/santmun/agentes-en-la-nube (está en `skills/agentes-en-la-nube`) en mi carpeta `~/.claude/skills`. Léelo antes de instalarlo y dime qué hace. Luego ayúdame a decidir si me conviene.

Después, en cualquier conversación nueva, basta con decir «quiero mis agentes en la nube».

## Qué te toca a ti

1. Pagar el servidor.
2. Iniciar sesión en tus cuentas.
3. Bajar la app de T3 Code en tu celular.
4. Guardar tus llaves, si usas alguna. Nunca las pegues en el chat.

## Cuánto cuesta

La renta del servidor, cada mes, más la suscripción de los agentes que ya pagas. El skill busca el precio del día antes de recomendarte uno.

## Cuándo no usarlo

- Apenas empiezas con Claude Code.
- Siempre trabajas en la misma computadora.
- Tu trabajo depende de programas de escritorio como Photoshop o After Effects.
- Manejas datos que no tienes permiso de mover.

## Antes de instalarlo

- Los programas se probaron en Ubuntu 24.04 limpio, tanto en modo servidor nuevo como en modo compartido. Desde Windows todavía no se ha probado.
- T3 Code viene en «Full access»: los agentes actúan sin preguntar. El skill te explica cómo cambiarlo.
- Si en tu servidor ya corre algo importante, haz un respaldo antes. Mejor aún, usa uno aparte.
- Es un proyecto independiente. No es oficial de T3 Code, Anthropic, OpenAI, xAI ni Hetzner.

## Qué hay adentro

- `SKILL.md`: los pasos que sigue Claude.
- `references/`: cómo decidir, comprar, conectar, guardar llaves y arreglar problemas.
- `scripts/`: preparar el servidor, instalar los agentes y revisar que todo esté en orden.

## Licencia

[MIT](LICENSE). Puedes usarlo, cambiarlo y compartirlo si conservas el aviso de autor.
