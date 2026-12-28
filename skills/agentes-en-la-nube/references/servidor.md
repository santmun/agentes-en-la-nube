# El servidor

Lo probado es Ubuntu 24.04. Los pasos de compra son de Hetzner; con otro proveedor cambia la página y lo demás es igual.

## 1. La llave SSH

Es lo que deja entrar sin contraseña. Revisa si ya tiene una para esto y, si no, créala en su computadora:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/nube -N "" -C nube
```

En Windows, desde Git Bash. Nunca reemplaces una llave que ya existe. La parte pública (`nube.pub`) sí se puede enseñar; la otra no sale de su computadora. Al no tener contraseña, quien use su computadora puede entrar al servidor: que la bloquee.

## 2. La compra (la hace la persona)

Abre los precios de hoy y dile cuál escoger y cuánto cuesta. En Hetzner:

1. Crea su cuenta en hetzner.com/cloud. Pueden pedirle identificación; eso lo hace sin ti.
2. **New project** y luego **Add Server**.
3. Ubicación: la que tenga disponible el plan. Para esto importa poco que esté lejos.
4. Imagen: **Ubuntu 24.04**.
5. Tipo: el del tamaño que acordaron. Mira primero los de costo optimizado; si aparecen sin disponibilidad, prueba otra ubicación.
6. **SSH Keys → Add**, y pega el contenido de `nube.pub`. Pégaselo tú en el chat para que lo copie. Sin esto le mandan una contraseña por correo y el resto no funciona.
7. **Create & Buy now**. Te pasa la IP.

## Si el servidor ya existe

Agregar la llave en el panel no la pone en un servidor que ya está creado. Entra con la que ya usa y, con su sí, agrega `nube.pub` al final de `/root/.ssh/authorized_keys`, sin borrar las demás.

**Si es de un cliente o corre algo de producción, recomienda uno aparte.** Aunque los agentes tengan su propio usuario, comparten memoria, disco y procesador, y alcanzan los archivos que cualquiera puede leer y los puertos internos. Compartirlo necesita el sí del dueño del servidor.

## 3. Entrar

Agrega a `~/.ssh/config`, sin borrar lo que haya:

```
Host nube
  HostName LA_IP
  User nube            # o el nombre que hayas usado con --compartido
  IdentityFile ~/.ssh/nube
  IdentitiesOnly yes
```

La primera conexión pregunta si confías en el servidor, y tú no puedes contestarle. Saca antes la huella:

```bash
ssh-keyscan -t ed25519 LA_IP > nube.hostkey && ssh-keygen -lf nube.hostkey
```

Compárala con la que se ve al entrar por la consola del panel (`ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`). Si coincide, agrega `nube.hostkey` al final de `~/.ssh/known_hosts`. Si la persona prefiere no compararla, dile que está confiando en la primera conexión y usa una sola vez `-o StrictHostKeyChecking=accept-new`. Nunca apagues la comprobación.

## 4. Preparar

Siempre primero, solo mira:

```bash
tr -d '\r' < "$SKILL/scripts/preparar-servidor.sh" | ssh -i ~/.ssh/nube root@LA_IP 'bash -s -- --revisar'
```

- **Recién comprado y vacío** → `--nuevo`. Crea el usuario `nube` sin permisos de administrador, deja entrar solo con llave, cierra el firewall menos SSH, activa actualizaciones de seguridad y agrega memoria de respaldo si tiene 8 GB o menos.
- **Ya corre algo ahí** → `--compartido`. Solo instala herramientas que falten y crea el usuario. No toca firewall, SSH ni servicios, y se salta cualquier herramienta que obligue a actualizar algo que ya está. Te dice cuáles: si un proyecto necesita una, quien cuida el servidor decide si se actualiza. Enséñale antes qué encontraste y pide su sí. Si ya existe un usuario `nube` que no es de esto, usa otro nombre: `--compartido agentes`.

Antes de cerrar la conexión de root, comprueba que `ssh nube true` funciona.

Si el usuario entra pero root no tiene llave (algunos proveedores dan un usuario con `sudo`), corre el programa con `sudo bash -s` y copia antes la llave a `/root/.ssh/authorized_keys`, con su permiso.
