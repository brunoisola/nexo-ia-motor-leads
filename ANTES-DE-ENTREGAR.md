# Checklist antes de entregar

Marcá cada uno. Los que están en **negrita** son los que, si faltan, te cuestan puntos directos de la rúbrica.

## 1. El sistema funciona

- [ ] Los dos flujos importados en n8n, con las 3 credenciales asignadas
- [ ] El nodo `CFG` con tu `app...`, los cuatro `tbl...` y tu email
- [ ] El flujo principal tiene enlazado el `Error Workflow` en Settings
- [ ] El flujo principal está **Active**
- [ ] Corriste `correr-tests.sh` y los 8 escenarios dieron el código HTTP esperado
- [ ] Hiciste al menos una aprobación completa: clic en APROBAR y el email llegó al lead
- [ ] `Log_Ejecuciones` tiene filas de al menos 4 etapas distintas, con tokens y costo

## 2. Reemplazos pendientes en el repositorio

Buscá estas cadenas y reemplazalas. Ninguna debe quedar en la entrega final:

| Cadena | Dónde | Con qué |
|---|---|---|
| `PEGAR_ENLACE_AIRTABLE` | `README.md` | Link de solo lectura a la base |
| `PEGAR_ENLACE` (×5) | `README.md` | Los 5 links de las vistas compartidas |
| `PEGAR_ENLACE_YOUTUBE_O_LOOM` | `README.md` | Link al video |

> Los marcadores `REEMPLAZAR_ID_CRED_*` y `appPEGARIDBASEAQUI` **sí se quedan** en los JSON de `flujos/`. Están a propósito: son lo que hace que el repositorio no exponga credenciales. No los toques.

## 3. Los 5 criterios de la rúbrica

- [ ] **Criterio 1 · Arquitectura.** El PDF está en `documentacion/` y el diagrama se ve completo en la página 3
- [ ] **Criterio 2 · Estructuras de datos.** El PDF tiene el diagrama de las 4 tablas y los 12 contratos JSON
- [ ] **Criterio 3 · Costos.** El PDF tiene la matriz de decisión por tarea y la comparativa de 5 escenarios
- [ ] **Criterio 4 · Seguridad.** El PDF tiene minimización de datos, las 9 rutas de error y los 4 puntos de HITL
- [ ] **Criterio 5 · Dashboard.** Las 5 vistas están **publicadas** y los links funcionan **en ventana de incógnito**

> Probá los links del dashboard en una ventana de incógnito. Si te pide iniciar sesión, no los compartiste bien y el corrector no va a poder verlos. Ese es el error más común y cuesta el 20 % completo.

## 4. Evidencias

- [ ] Al menos 15 screenshots en `evidencias/screenshots/` (lista en el README de esa carpeta)
- [ ] **Al menos 4 del camino infeliz.** Son las que más diferencian una entrega
- [ ] Ninguna captura muestra una API key, un token, ni la pestaña de Credentials abierta

## 5. Video

- [ ] Dura 3 minutos o menos
- [ ] Se ve el trigger disparándose
- [ ] Se ve el procesamiento dentro de n8n con los nodos en verde
- [ ] Se ve el resultado final: el email de aprobación, el clic, y el email que llega al lead
- [ ] **No aparece ninguna API key en ningún momento**
- [ ] Está subido como no listado o público, y el link está en el README

## 6. GitHub

- [ ] Repositorio **público** (si es privado, el corrector no lo puede abrir)
- [ ] El `.gitignore` está commiteado
- [ ] `git log` no tiene ningún commit con un `.env` o una credencial
- [ ] El README se ve bien renderizado en GitHub, con las tablas y el diagrama de flujo ASCII
- [ ] El PDF se abre correctamente desde el link del README

```bash
# verificación final rápida antes de pushear
grep -rn "sk-ant-\|patAAA\|AIza" . --exclude-dir=.git --exclude=*.pdf
# no debe devolver nada
```

## 7. Formato de entrega

- [ ] Lo que entregás es **el link al repositorio de GitHub**, no un archivo
- [ ] Desde ese README se llega a: el PDF, los dos JSON, la base en modo lectura, las 5 vistas del dashboard, el video y las evidencias
