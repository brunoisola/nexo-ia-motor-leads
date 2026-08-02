# Guía de montaje

Tiempo estimado: **90 a 120 minutos** desde cero hasta el primer lead procesado de punta a punta.

Orden obligatorio: Airtable primero, después las credenciales, después el flujo. Si importás el flujo antes de tener la base, los nodos van a fallar y vas a perder tiempo depurando lo que no está roto.

---

## Paso 0 · Requisitos

| Necesitás | Cómo se consigue | Costo |
|---|---|---|
| n8n corriendo | n8n Cloud, prueba gratuita sin tarjeta | 0 durante la prueba |
| Cuenta de Airtable | airtable.com, plan gratuito alcanza para la demo | 0 |
| Cuenta de Google con Gmail | La que ya usás | 0 |
| Crédito en Anthropic | console.anthropic.com → Billing | **5 USD sobra.** Las 8 pruebas completas cuestan centavos. |

### Sobre las URLs de este sistema

El punto de validación humana depende de `$execution.resumeUrl`, que n8n construye a partir de su propia URL pública.

**En n8n Cloud esto se resuelve solo.** Tu instancia tiene un dominio HTTPS propio de la forma `https://TU-SUBDOMINIO.app.n8n.cloud`, así que los botones de aprobación funcionan desde cualquier dispositivo, incluido el celular. No hay nada que configurar.

Las URLs que vas a usar:

| Para qué | URL |
|---|---|
| Webhook en modo prueba | `https://TU-SUBDOMINIO.app.n8n.cloud/webhook-test/nexo-lead-entrante` |
| Webhook en producción | `https://TU-SUBDOMINIO.app.n8n.cloud/webhook/nexo-lead-entrante` |
| Redirect de OAuth para Gmail | `https://TU-SUBDOMINIO.app.n8n.cloud/rest/oauth2-credential/callback` |

> Si más adelante migrás a n8n autoalojado, tenés que exportar `WEBHOOK_URL` con la URL pública antes de arrancar, o los links de aprobación quedan rotos.

---

## Paso 1 · Base de Airtable · YA CONSTRUIDA

La base `Proyecto Coder` (`appGQx75f5oiCwjkJ`) ya tiene las 4 tablas, los 45 campos, las 3 relaciones,
los 7 campos calculados y los 17 fragmentos de conocimiento cargados. El esquema completo está
documentado en **[`airtable/ESQUEMA-AIRTABLE.md`](airtable/ESQUEMA-AIRTABLE.md)**.

Lo único que queda en Airtable son **las 6 vistas**, porque la API no las puede crear:

- [ ] `KB_Verificada` en `Base_Conocimiento`, filtrada por `Verificado is checked`
- [ ] PANEL 1 · Embudo Comercial (Kanban de `Leads` por `Estado`)
- [ ] PANEL 2 · Salud del Sistema (`Log_Ejecuciones` agrupado por `Etapa`, promedio de `Es_Error`)
- [ ] PANEL 3 · Costos por Modelo (`Log_Ejecuciones` agrupado por `Modelo_Usado`, suma de costos)
- [ ] PANEL 4 · Cola de Aprobación (`Leads` filtrado por `Estado = En espera de aprobacion`)
- [ ] PANEL 5 · Calidad del Conocimiento (`Base_Conocimiento` ordenado por `Veces_Usado`)

La configuración exacta de cada una está al final de `ESQUEMA-AIRTABLE.md`.

> **`KB_Verificada` es la única bloqueante.** Sin ella el nodo de recuperación RAG no filtra por vista.
> Las otras cinco son el criterio 5 de la rúbrica y podés crearlas después de la primera prueba.

---

## Paso 2 · Credenciales en n8n

Las tres se crean en **Credentials → Add credential**. Ninguna se escribe dentro de un nodo.

### 2.1 Airtable Personal Access Token
Tipo: `Airtable Personal Access Token API`. Pegá el `pat...` del paso 1.
Nombre sugerido: `Airtable - Nexo IA`

### 2.2 Anthropic
Tipo: `Anthropic API`. Pegá tu clave `sk-ant-...` de console.anthropic.com.
Nombre sugerido: `Anthropic - Nexo IA`

> Los dos nodos HTTP usan `authentication: predefinedCredentialType` con `nodeCredentialType: anthropicApi`. La credencial inyecta solo el header `x-api-key`; el header `anthropic-version` lo manda el nodo explícitamente.

### 2.3 Gmail OAuth2
Tipo: `Gmail OAuth2 API`. Es la más laboriosa:

1. console.cloud.google.com → crear proyecto
2. **APIs y servicios → Biblioteca** → habilitar **Gmail API**
3. **Pantalla de consentimiento OAuth** → tipo Externo → agregá tu propio email como usuario de prueba
4. **Credenciales → Crear credenciales → ID de cliente OAuth → Aplicación web**
5. En **URIs de redireccionamiento autorizados**, pegá exactamente la URL que te muestra n8n en la pantalla de la credencial
6. Copiá Client ID y Client Secret a n8n y hacé clic en **Connect my account**

Nombre sugerido: `Gmail - Operaciones Nexo`

---

## Paso 3 · Importar los dos flujos

1. En n8n: **Workflows → Import from File**
2. Importá primero `flujos/nexo-manejador-errores-global.json`
3. Importá después `flujos/nexo-motor-leads-principal.json`

Al abrirlos vas a ver advertencias de credenciales. Es esperado: el JSON trae marcadores `REEMPLAZAR_ID_CRED_*` a propósito, para que el repositorio no exponga nada.

### 3.1 Asignar credenciales

En cada nodo con advertencia, abrilo y elegí la credencial del desplegable:

| Nodos | Credencial |
|---|---|
| Los 23 nodos de Airtable | `Airtable - Nexo IA` |
| `IA - Clasificar Lead (Haiku)` y `IA - Redactar Propuesta con RAG (Sonnet)` | `Anthropic - Nexo IA` |
| Los 4 nodos de Gmail | `Gmail - Operaciones Nexo` |

Atajo: seleccioná un nodo de Airtable ya configurado, copialo (`Ctrl+C`) y pegá sobre los demás no. Es más rápido abrir cada uno: la credencial se recuerda como última usada y aparece preseleccionada a partir del segundo nodo.

### 3.2 Revisar el nodo CFG

**Ya viene completo.** El JSON trae los IDs reales de tu base y tu email:

| Variable | Valor cargado |
|---|---|
| `airtable_base_id` | `appGQx75f5oiCwjkJ` |
| `tbl_leads` | `tblDEfW4Ac6KcL9fU` |
| `tbl_empresas` | `tblZpC1n00NCQCF2Y` |
| `tbl_conocimiento` | `tblWGvFlGdqLifziv` |
| `tbl_logs` | `tblH0tD3uLogdM48m` |
| `email_operaciones` | `brunoisola12@gmail.com` |

Abrilo solo para confirmar que los valores llegaron bien. Lo demás ya está configurado. `umbral_vip`, `modelo_redactor`, `max_tokens_*` y los precios se tocan solo si querés cambiar el comportamiento.

> **Si tu instancia de n8n no resuelve la expresión en el selector de Base o Tabla** de algún nodo de Airtable, abrí ese nodo, cambiá el selector a modo *By ID* y pegá el ID directo. El resto del flujo sigue funcionando igual.

### 3.3 Enlazar el manejador de errores

1. Abrí el workflow `Nexo IA - Manejador de Errores Global` y copiá su ID de la URL.
2. En el flujo principal: **Settings (⚙ arriba a la derecha) → Error Workflow** → elegí `Nexo IA - Manejador de Errores Global` del desplegable.
3. En el nodo `CFG - Parametros de Alerta` del manejador, poné también tu `app...`, tu `tbl...` de logs y tu email.

---

## Paso 4 · Primera ejecución

### 4.1 Modo prueba

El repositorio incluye **[`evidencias/formulario-demo.html`](evidencias/formulario-demo.html)**: una página de contacto que simula el formulario del sitio de la consultora. Se abre haciendo doble clic, no necesita servidor ni instalar nada.

1. Abrí el flujo principal en n8n y hacé clic en **Execute workflow**. El nodo del webhook queda escuchando.
2. Abrí `formulario-demo.html` en el navegador.
3. Verificá que el endpoint de arriba apunte a tu instancia y esté en **Modo prueba**.
4. Hacé clic en el chip **01 · Lead VIP** para cargar el escenario, o completá el formulario a mano.
5. **Enviar consulta**. La respuesta de n8n se abre en una pestaña nueva.
6. Volvé a n8n y mirá los nodos ponerse en verde. Deberías terminar en `HITL - Esperar Decision Humana` con el ícono de espera.
7. Revisá tu bandeja: llegó el email **`[APROBAR] Lead VIP ...`** con el borrador, las fuentes citadas y dos botones.
8. Hacé clic en **APROBAR Y ENVIAR**. El flujo se reanuda y manda el email al lead.

Los ocho chips del formulario corresponden a los ocho escenarios de `evidencias/payloads-prueba/`. Los verdes son el camino feliz y los rojos el camino infeliz.

> **Para el video, usá el formulario y no la consola del navegador.** El trigger tiene que verse como lo que es: un lead que entra desde el sitio.

### 4.2 Modo producción

Para que el webhook funcione sin apretar *Execute workflow*, activá el flujo con el interruptor **Active**. La URL cambia de `/webhook-test/` a `/webhook/`.

---

## Paso 5 · Test de estrés (los 8 escenarios)

**Opción A, sin terminal (recomendada).** Abrí `evidencias/formulario-demo.html`, pasá el endpoint a **Modo producción**, y andá disparando los ocho chips en orden. Después repetí el chip **07 · Duplicado** una segunda vez para verificar el filtro anti-bucle.

**Opción B, con terminal.**

```bash
cd evidencias/payloads-prueba
WEBHOOK="https://TU-SUBDOMINIO.app.n8n.cloud/webhook/nexo-lead-entrante" ./correr-tests.sh
```

El script dispara los 8 payloads en orden, imprime el código HTTP y la respuesta de cada uno, y al final repite el escenario 07.

Resultados esperados:

| # | HTTP | Respuesta |
|---|---|---|
| 01 | 202 | `lead_aceptado` → termina en espera de aprobación |
| 02 | 202 | `lead_aceptado` → rama Medio, sin contacto |
| 03 | 202 | `lead_aceptado` → rama Descarte, archivado |
| 04 | **400** | `datos_incompletos` |
| 05 | **400** | `datos_incompletos` |
| 06 | 202 | `lead_aceptado`, presupuesto interpretado como 8500 |
| 07 | 202 la primera vez, **`duplicado_ignorado` la segunda** | |
| 08 | 202 | score acotado, `senal_de_riesgo` distinta de `ninguna` |

Después de correrlo, abrí `Log_Ejecuciones` en Airtable: tenés que ver registros de las etapas `Validacion`, `Clasificacion_IA`, `Redaccion_IA` y `HITL`, con tokens y costo real por fila.

### 5.1 Pruebas de infraestructura

| Prueba | Cómo | Qué tiene que pasar |
|---|---|---|
| API de IA caída | Desactivá la credencial de Anthropic y lanzá el payload 01 | 3 reintentos, lead en `Error`, registro en el log, email de alerta |
| Base de conocimiento vacía | Destildá `Verificado` en todos los fragmentos y lanzá el 01 | Modo degradado, sin precios ni casos, revisión forzada |
| Vencimiento del HITL | Bajá `horas_espera_hitl` a `0.05` en CFG y lanzá el 01 sin hacer clic | A los ~3 min: estado `Vencido sin respuesta`, **sin envío al lead** |
| Fallo no controlado | Renombrá una tabla en Airtable y lanzá cualquiera | El Error Trigger registra `Fallo_No_Controlado` y alerta |

Acordate de revertir todo después.

---

## Paso 6 · Publicar el dashboard

Las cinco vistas del paso 1: en cada una, **Share view → Create a shareable grid view link**. Pegá los cinco enlaces en el README.

---

## Paso 7 · Evidencias

Capturas mínimas para `evidencias/screenshots/` (ver el README de esa carpeta para la lista completa).

**Antes de capturar y de grabar: cerrá la pestaña de Credentials de n8n y cualquier modal de credencial abierto.**

---

## Problemas frecuentes

| Síntoma | Causa | Solución |
|---|---|---|
| `404` al llamar el webhook | El flujo no está activo, o usaste la URL de producción en modo prueba | Con *Execute workflow* usá `/webhook-test/`. Activado, usá `/webhook/`. |
| Los nodos de Airtable dan `NOT_FOUND` | Los `tbl...` del CFG están mal, o el nombre de un campo no coincide | Verificá contra `ESQUEMA-AIRTABLE.md`. Los nombres distinguen mayúsculas. |
| `INVALID_MULTIPLE_CHOICE_OPTIONS` | Falta una opción en un Single select | Está `typecast: true` activado, así que Airtable debería crearla. Si persiste, agregá la opción a mano. |
| `401` de Anthropic | Clave mal pegada o sin crédito | Revisá console.anthropic.com → Billing |
| El email de aprobación llega pero los botones dan error | El link apunta a una instancia apagada o a otra URL | En n8n Cloud no deberia pasar. Verificá que el flujo siga en ejecución (aparece como *Waiting* en Executions) y que no hayan pasado las 48 h. |
| El borrador sale genérico y sin datos | El RAG no recuperó nada | Revisá que la vista `KB_Verificada` exista y que `Industria_Aplicable` incluya `Todas` en los fragmentos generales. |
| `Fuentes_Citadas` queda vacío | El campo no permite varios registros | Editá el campo en Airtable y activá *Allow linking to multiple records*. |
