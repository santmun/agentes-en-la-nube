# Llaves

Solo las que va a usar. Cada llave que pongas la pueden usar todos sus agentes del servidor.

**Que la guarde la persona, sin que tú la veas.** Dale este comando para que lo corra en su terminal (el único que le vas a pedir):

```bash
ssh -t nube nube-llave APIFY_TOKEN
```

Le pide el valor y no lo enseña. Queda en un archivo que solo lee el usuario `nube`. Está sin cifrar: quien entre a ese usuario la puede leer.

Después, `t3 service restart` para que los agentes la vean. **Reiniciar corta lo que esté trabajando**: revisa antes con `t3 thread list --project RUTA`.

- Ver cuáles hay, sin valores: `ssh nube nube-llave --lista`
- Quitar una: `ssh nube nube-llave --quitar NOMBRE`

Mejor una llave nueva para el servidor que la misma de su computadora: si algo pasa, cancela solo esa. Si el servicio deja, ponle un tope de gasto y los permisos mínimos.

**Déjalas fuera, salvo que haya una razón clara y su sí:** cobros (Stripe en vivo), bancos, cuentas de anuncios y la llave de administrador de lo que sea.

Si ya usa Doppler, 1Password u otro gestor, conéctalo con un acceso de **solo lectura** a un proyecto aparte, y no copies las llaves al archivo.

## Programas que inician sesión en el navegador

- Si ofrecen un código para otro aparato («device»), úsalo. En Cloudflare: `wrangler login --device --browser=false`. Una llave `CLOUDFLARE_API_TOKEN` guardada le gana a esa sesión; si las dos existen y falta permiso, es por eso.
- Si la página regresa a `localhost:PUERTO`, no va a encontrar el servidor. Abre un puente desde su computadora con `ssh -N -L PUERTO:127.0.0.1:PUERTO nube`, y que abra el enlace **en esa computadora**, no en el celular.
