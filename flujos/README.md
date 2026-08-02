# Flujos de n8n

Dos workflows. El orden de importación importa.

| # | Archivo | Nodos | Qué es |
|---|---|---|---|
| 1 | `nexo-manejador-errores-global.json` | 5 | Captura los fallos no previstos del flujo principal, los registra en Airtable y alerta por Gmail |
| 2 | `nexo-motor-leads-principal.json` | 49 | El motor completo: ingesta, validación, clasificación IA, RAG, HITL y salida |

## Cómo importar

1. **Primero el manejador de errores.** Import from File → Save.
2. **Después el flujo principal.** Import from File → Save.
3. En el flujo principal: **Settings → Error Workflow** → elegí `Nexo IA - Manejador de Errores Global`.

El paso 3 solo funciona si el manejador ya está guardado, por eso va primero.

El manejador **tiene que estar publicado** para poder seleccionarlo en el paso 3: n8n no lista workflows sin publicar en el desplegable de *Error Workflow*. No necesita recibir tráfico propio, solo estar publicado.

## Por qué están separados

Un manejador de errores que vive dentro del workflow que está fallando se cae junto con él. Separarlos garantiza que el registro del error se escriba aunque el motor muera entero. Es también lo que permite que un mismo manejador sirva a varios flujos a futuro.

## Ya vienen configurados

Los dos archivos traen cargados los identificadores reales de la base de Airtable:

| Variable del nodo `CFG` | Valor |
|---|---|
| `airtable_base_id` | `appGQx75f5oiCwjkJ` |
| `tbl_leads` | `tblDEfW4Ac6KcL9fU` |
| `tbl_empresas` | `tblZpC1n00NCQCF2Y` |
| `tbl_conocimiento` | `tblWGvFlGdqLifziv` |
| `tbl_logs` | `tblH0tD3uLogdM48m` |
| `email_operaciones` | `brunoisola12@gmail.com` |

Lo único que hay que asignar a mano después de importar son las **tres credenciales**: Airtable, Anthropic y Gmail.

Los identificadores de credencial vienen como marcadores `REEMPLAZAR_ID_CRED_*` a propósito: es lo que hace que este repositorio no exponga ninguna clave.
