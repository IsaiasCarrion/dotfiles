# OpenCode V2 en este repositorio

OpenCode V2 separa la configuración del **servidor/agente** de la configuración
de la **terminal**. El repositorio versiona solo la primera; los datos locales,
secretos y preferencias de terminal permanecen fuera de Git y fuera de Stow.

En este equipo la versión verificada es `opencode v2.6.7`.

## Ubicación canónica y despliegue

La fuente de verdad es:

```text
~/dotfiles/.config/opencode/
├── AGENTS.md
├── opencode.jsonc
├── dcp.jsonc
└── examples/
    └── opencode.omniroute.jsonc
```

Se despliega como parte del paquete Stow `.config` con target `~/.config`,
usando `--no-folding` y enlaces simbólicos individuales:

```text
~/.config/opencode/AGENTS.md                         -> ../../dotfiles/.config/opencode/AGENTS.md
~/.config/opencode/opencode.jsonc                    -> ../../dotfiles/.config/opencode/opencode.jsonc
~/.config/opencode/dcp.jsonc                         -> ../../dotfiles/.config/opencode/dcp.jsonc
~/.config/opencode/examples/opencode.omniroute.jsonc -> ../../../dotfiles/.config/opencode/examples/opencode.omniroute.jsonc
```

El directorio real `~/.config/opencode/` también contiene `service.json`, un
archivo local ajeno al repositorio y a Stow que no se versiona, no se enlaza y
no debe leerse, copiarse ni modificarse. El procedimiento de Stow no debe
tocar archivos locales ni usar `stow --adopt`; ver [stow.md](stow.md).

## Archivos versionados

| Archivo en `.config/opencode/` | Función |
|---|---|
| `opencode.jsonc` | Configuración global V2: límites de salida de herramientas, compactación, exclusiones del watcher y permisos sensibles. No fija modelo ni declara plugins. |
| `AGENTS.md` | Instrucciones globales breves equivalentes a Ponytail Lite: concisión, disciplina de tokens, inspección previa, planificación, verificación y seguridad. |
| `dcp.jsonc` | Propuesta inactiva de Dynamic Context Pruning (DCP). OpenCode no la carga mientras el plugin no esté declarado en `opencode.jsonc`. |
| `examples/opencode.omniroute.jsonc` | Ejemplo no activo de proveedor OmniRoute. Usa `{env:OMNIROUTE_API_KEY}` y no contiene credenciales reales. |

No hay `.opencode/` ni configuración personal de agentes dentro del repositorio.

## Modelo

`opencode.jsonc` no contiene la clave `model`: no hay ningún modelo global
fijado. La elección de modelo queda en la preferencia local o en una decisión
explícita del usuario.

Para usar OmniRoute no alcanza con el ejemplo: hay que activar el gateway,
fusionar el bloque `providers` en la configuración y elegir el modelo en la
configuración local o en `opencode.jsonc` según corresponda. El ejemplo actual
no se carga automáticamente.

## Plugins y DCP

- No hay plugins externos declarados en `opencode.jsonc`.
- No se instala Ponytail como plugin: sus reglas equivalentes al ruleset Lite
  viven en `AGENTS.md`.
- DCP (`@tarquinen/opencode-dcp`) **no está activo**. `dcp.jsonc` se conserva
  únicamente como propuesta documentada e inactiva; su encabezado lo aclara.
  Mientras `opencode.jsonc` no declare el plugin, OpenCode no descarga ni carga
  esa configuración.
- Si en el futuro se decide activar DCP, primero deben revisarse compatibilidad
  y beneficio en la versión de OpenCode en uso, fijar una versión exacta en
  `opencode.jsonc` y validar el cambio. No debe presentarse como mejora
  demostrada sin mediciones.

## Control de consumo de contexto

La configuración actual aplica límites explícitos, sin afirmar un ahorro de
tokens medido:

- `tool_output.max_lines: 1200` y `tool_output.max_bytes: 32768` acotan la
  salida de las herramientas.
- `compaction.auto: true`, `compaction.keep.tokens: 12000` y
  `compaction.buffer: "15%"` habilitan la compactación automática nativa de
  OpenCode con esos límites.
- `watcher.ignore` excluye `.git/**`, `node_modules/**`, `dist/**`, `build/**`,
  `target/**`, `.cache/**`, `.venv/**`, `venv/**`, `__pycache__/**` y `*.log`.
- `AGENTS.md` promueve inspección dirigida, evitar lecturas redundantes, usar
  subagentes solo cuando aportan valor y reportar únicamente cambios,
  verificación y trabajo pendiente.

No existen todavía mediciones comparables de consumo de tokens; la presencia de
estos límites no demuestra por sí sola una reducción cuantificada.

## Permisos

`opencode.jsonc` pide confirmación (`effect: "ask"`) para:

- `git push *`
- `sudo *`
- `rm -rf *`
- acceso a directorios externos (`external_directory`)

Agregá reglas en el mismo array ordenado (`permissions`) si necesitás
excepciones. En V2 la última regla que coincide gana.

## Configuración local y runtime fuera de Git

No se versionan ni se enlazan con Stow:

- `~/.config/opencode/service.json` (secreto local del servicio).
- `auth.json`, sesiones, logs, bases de datos y cualquier otro estado local.
- `~/.cache/opencode/`, `~/.local/share/opencode/` y
  `~/.local/state/opencode/`.
- `~/.config/opencode/cli.json`, temas y preferencias de terminal si existen.
- `~/.config/opencode/skills/`, `references/` y manifiestos creados por
  scripts opcionales.

En el estado verificado, el directorio activo solo contiene los cuatro enlaces
gestionados por Stow y `service.json`; no contiene `opencode.json`, `cli.json`
ni plugins descargados en el repositorio.

## Relación con AI-RAG

AI-RAG es un repositorio Git independiente en `~/Documents/AI-RAG/`. No forma
parte de la configuración global de OpenCode y no se carga automáticamente en
el contexto de todos los proyectos. Una integración futura, si aporta valor,
debe hacerse bajo demanda mediante skills concretas; no se incorporan sus
reglas a `AGENTS.md` global ni se copia su documentación al repositorio de
dotfiles.

## OmniRoute (ejemplo no activo)

OmniRoute es un gateway local compatible con OpenAI. El ejemplo está en
`examples/opencode.omniroute.jsonc` y no está activo.

Para activarlo en el futuro:

1. Levantá el gateway en `http://127.0.0.1:20128/v1`.
2. Fusioná el bloque `providers.omniroute` del ejemplo en `opencode.jsonc` o en
   la configuración local que corresponda.
3. Exportá la clave **solo** en el entorno:

   ```bash
   export OMNIROUTE_API_KEY='...'
   ```

   o guardala en un archivo fuera del repo y usá `{file:~/.secrets/omniroute}`.
4. Elegí un modelo de OmniRoute de forma explícita.
5. Verificá el proveedor cuando el gateway esté disponible.

Nunca escribas la clave en `opencode.jsonc` ni en el ejemplo.

## Addy skills (opcional)

`scripts/install-addy-skills.sh` instala skills de
<https://github.com/addyosmani/agent-skills> en `~/.config/opencode/skills/`.
No se ejecutó en esta fase y su salida es local, no versionada.

- Commit fijado: `301b02b12bff98e4688e6984af6556802322bbde`.
- Por defecto instala un subconjunto curado (spec, planificación,
  implementación incremental, TDD, debugging, code review, simplificación,
  frontend, Git, seguridad).
- `--all` instala las 25 skills.
- `--skill <id>` agrega una puntual.
- `--list` lista las disponibles en el commit fijado.
- Las skills referencian `../../references`, por eso el script copia
  `references/` a `~/.config/opencode/references/`.
- Mantiene un manifiesto (`~/.config/opencode/skills/.addy-skills`) y solo
  reemplaza lo que él mismo instaló.
- **No** copia el `AGENTS.md` del repo de Addy: ese archivo configura el
  desarrollo de ese repo, no tu entorno.

Las skills se anuncian por ID y descripción y se cargan bajo demanda, así que no
inflan el contexto hasta que se usan. No deben confundirse con configuración
versionada de este repositorio.

## Graphify (opcional)

`scripts/install-graphify.sh` instala `graphifyy==0.9.103` con `uv` (o `pipx`).

```bash
./scripts/install-graphify.sh --dry-run
./scripts/install-graphify.sh
./scripts/install-graphify.sh --configure ~/proyecto
```

`--configure` ejecuta `graphify install --platform opencode` **solo** en el
directorio indicado. Graphify escribe instrucciones en el proyecto; el script no
toca el `AGENTS.md` global ni lo activa en todos los proyectos.

## Paquete legado

`~/dotfiles/opencode/.config/opencode/` es la configuración histórica anterior,
conservada como legado **no activo**. No se despliega, no se copian archivos
desde allí y no debe modificarse ni eliminarse sin una tarea posterior
autorizada. La ubicación vigente es `~/dotfiles/.config/opencode/`.

## Verificación

```bash
cd ~/dotfiles
opencode --version
find .config/opencode -type f -printf '%p\n' | sort
find "$HOME/.config/opencode" -maxdepth 2 -type l -printf '%p -> %l\n' | sort
opencode plugin list
```

Para inspeccionar la configuración resuelta sin iniciar una sesión de modelo
pueden usarse `opencode debug config` y `opencode debug agents`. Para pruebas
aisladas, usá un `HOME` y directorios XDG temporales para no tocar el estado
local ni el `service.json` real. `scripts/verify.sh` y `scripts/test.sh` usan
las rutas centralizadas (`home/` y `.config/`) y prueban el despliegue en un
`HOME` temporal sin tocar el estado real.

## Problemas frecuentes

| Síntoma | Solución |
|---|---|
| `opencode: command not found` | Revisá que `~/.opencode/bin` esté en `PATH` o que el paquete esté instalado según el entorno. Abrí una shell nueva. |
| No aparece ningún plugin | Es el estado esperado: no hay plugins externos declarados y DCP está inactivo. |
| DCP no poda nada | Es el estado esperado mientras `dcp.jsonc` sea solo una propuesta inactiva. No lo actives sin decisión y mediciones. |
| Error de JSONC | Revisá comas, comentarios y comillas; las pruebas aisladas de configuración pueden hacerse con OpenCode en un entorno XDG temporal. |
| Cambié `opencode.jsonc` y no pasa nada | OpenCode recarga la configuración; si no, usá `/reload` o reiniciá el servicio según tu instalación. |
| OmniRoute no aparece | El ejemplo no está activo; requiere gateway local, bloque `providers`, clave exportada y modelo elegido explícitamente. |
| Se filtró una clave | Rotala, sacala del archivo y recordá que borrarla del commit no la borra del historial. |

Inventario de estado local y versionado: [inventory.md](inventory.md).
Despliegue y protección de archivos locales: [stow.md](stow.md).
