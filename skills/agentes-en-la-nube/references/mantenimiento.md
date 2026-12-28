# Mantenimiento

## Una vez al mes

1. `revisar.sh`.
2. `ssh nube 't3 update --yes'`, sin nada trabajando: reinicia el servicio.
3. ¿Sigue usándolo? Si no lo abrió en el mes, propón cancelarlo.

Las actualizaciones de seguridad de Ubuntu se instalan solas en un servidor `--nuevo`; algunas piden reiniciar. Hazlo con su sí y vuelve a correr `revisar.sh`.

**Respaldo:** el código está a salvo si está en GitHub. Las conversaciones, la memoria y las llaves solo viven en el servidor. Si le importan, que active los respaldos del proveedor, con su costo.

## Si algo falla

| Qué pasa | Qué revisar |
|---|---|
| El servidor no aparece en el celular | ¿Misma cuenta de T3? Luego `t3 status`, y `t3 up` si no hay sesión |
| «Connect» sin conexión | `t3 connect status`. La conexión sale por el puerto 7844; algunas redes lo bloquean |
| Un agente dice que no hay sesión | Quizá se inició en la otra máquina. En Settings → Providers, escoge el servidor |
| El agente no ve una llave nueva | Falta `t3 service restart` |
| Funciona a mano pero no en T3 | La llave o el programa no se carga en terminales no interactivas: la línea de `cargar.sh` va al principio de `~/.bashrc` |
| Todo va lento o se corta | Memoria (`free -h`) y disco (`df -h`). Menos agentes a la vez, o un plan más grande |
| Un encargo se queda parado o se corta | ¿Está en Supervised, esperando un permiso que nadie vio? Pásalo a Auto |
| Se acabó el límite | Es el de su suscripción, no del servidor |
| Grok Build falla en modo restringido | Ubuntu bloquea su aislamiento; la documentación de T3 trae el perfil de AppArmor. Pide un cambio de administrador |
| `Permission denied (publickey)` | La IP, el usuario y la llave en `~/.ssh/config`. Si se perdió la llave, se entra por la consola del proveedor |

No arregles algo reiniciando el servidor entero sin ver antes qué más corre ahí.

## Si pierde el celular o la computadora

En T3, **Settings → Sharing & access**, cierra las sesiones de ese aparato. Si era la computadora, quita también su llave de `~/.ssh/authorized_keys` en el servidor, de root y de `nube`, después de comprobar que otra llave entra.

## Desinstalar

1. Sube a GitHub lo que falte. Enséñale qué se va a perder.
2. En cada servicio, cancela las llaves y las sesiones del servidor (GitHub, Claude, OpenAI, los demás).
3. Servidor solo para esto: que lo borre desde el panel. **Apagarlo no detiene el cobro; hay que borrarlo.**
4. Servidor compartido: `t3 uninstall` y, con su sí después de enseñarle qué contiene, borrar el usuario.
