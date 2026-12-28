# Que otro asistente les encargue trabajo

Sirve para decirle a Grok Bot, ChatGPT o Claude «pídele a mis agentes que revisen esto» y que él arme el encargo, lo mande y traiga la respuesta. Se conecta por MCP, que es la forma en que un asistente usa otra herramienta. Tiene que aceptar conectores MCP propios con inicio de sesión (OAuth).

1. Saca la dirección. Tiene que empezar con `https://` y decir `"connect": true`. Si acabas de reiniciar, espera unos segundos.

   ```bash
   ssh nube 't3 mcp url --json'
   ```

2. La persona agrega un conector nuevo en su asistente y pega esa dirección.
3. Se abre una página de T3 para dar permiso. Explícale los niveles antes de que escoja:
   - **Read only:** solo mira proyectos y conversaciones. Buena para empezar.
   - **Supervised y Auto:** también manda trabajos, con los permisos que explica [conectar](conectar.md#permisos).
   - **Full access:** manda trabajos que corren sin preguntar. Quien controle ese asistente controla sus agentes, sus proyectos y sus llaves.

   Recomienda **Auto**. En una prueba real, los seis encargos que un asistente mandó en modos que piden permiso se quedaron a medias, y los cuatro que mandó en Auto terminaron: no había nadie para aprobar. El permiso dura 30 días y se quita en **Settings → Sharing & access**.
4. Prueba con algo de solo lectura: «Pídele a Claude en T3 que me diga de qué trata el proyecto X. Que no cambie nada». Comprueba en T3 que la conversación aparece.

Dale a la persona esta instrucción para su asistente:

> Cuando te pida algo de mis proyectos, mándalo a T3 en el proyecto que toca, en una rama aparte. Escribe el encargo completo, porque el agente no ve esta plática: qué quiero, qué no debe tocar y cómo quiero la respuesta. Si solo es investigar, dile que es de solo lectura. Usa el modo Auto; si el agente se queda esperando un permiso, avísame en vez de mandarlo otra vez. No apruebes gastos, publicaciones ni merges por mí: pregúntame. Mándalo una sola vez y espera; antes de repetirlo, revisa si ya está corriendo.

Lo último importa: si el asistente cree que falló y lo manda otra vez, se gastan los límites dos veces.
