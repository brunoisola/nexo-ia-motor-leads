# Esquema de la base de Airtable

Base: **`Proyecto Coder`** · `appGQx75f5oiCwjkJ`

> **Esta base ya está construida.** Las 4 tablas, los 45 campos, las 3 relaciones, los 7 campos
> calculados y los 17 fragmentos de conocimiento fueron creados vía la API de Airtable.
> Lo que sigue es la documentación del esquema, no una lista de tareas pendientes.

| Tabla | ID | Registros iniciales |
|---|---|---|
| `Empresas` | `tblZpC1n00NCQCF2Y` | 0 |
| `Base_Conocimiento` | `tblWGvFlGdqLifziv` | 17 (16 verificados + 1 borrador sin validar) |
| `Leads` | `tblDEfW4Ac6KcL9fU` | 0 |
| `Log_Ejecuciones` | `tblH0tD3uLogdM48m` | 0 |

Estos cinco identificadores ya están cargados en el nodo `CFG - Parametros del Sistema` del flujo de n8n.

Cuatro tablas vinculadas. Creá las tablas **en este orden**, porque las relaciones dependen de que la tabla destino ya exista.

> Los nombres de campo tienen que coincidir **exactamente** con los de abajo, incluyendo mayúsculas y guiones bajos. El flujo de n8n los referencia por nombre.

---

## Orden de creación

1. `Empresas` (no depende de nadie)
2. `Base_Conocimiento` (no depende de nadie)
3. `Leads` (apunta a las dos anteriores)
4. `Log_Ejecuciones` (apunta a Leads)

---

## Tabla 1 · `Empresas`

| Campo | Tipo de Airtable | Configuración |
|---|---|---|
| `Nombre_Empresa` | Single line text | **Campo primario.** Es la clave de upsert. |
| `Dominio` | Single line text | |
| `Tamano_Declarado` | Number | Precisión: entero |
| `Email_Corporativo` | Checkbox | |
| `Es_Cliente` | Checkbox | Manual |
| `Leads` | *(se crea solo)* | Aparece automáticamente al crear el link desde `Leads` |
| `Cantidad_Leads` | Count | Sobre el campo `Leads` |
| `Score_Promedio` | Rollup | Link: `Leads` · Campo: `Score_IA` · Función: `AVERAGE(values)` |

---

## Tabla 2 · `Base_Conocimiento`

Esta es la biblioteca privada del RAG. Cada fila es un fragmento atómico: un tema, un precio, un caso.

| Campo | Tipo de Airtable | Configuración |
|---|---|---|
| `Titulo` | Single line text | **Campo primario** |
| `Contenido` | Long text | El fragmento. Mantenelo por debajo de 700 caracteres. |
| `Tipo` | Single select | `Servicio`, `Precio`, `Caso_de_Exito`, `Objecion`, `Politica`, `Tono_de_Marca` |
| `Industria_Aplicable` | Multiple select | `Todas`, `Retail`, `Servicios Profesionales`, `Salud`, `Educacion`, `Logistica`, `Inmobiliaria`, `Gastronomia`, `Manufactura`, `Tecnologia`, `Finanzas`, `Agro`, `Otra` |
| `Dolor_Aplicable` | Multiple select | Libre. Se completa a medida que aparecen dolores nuevos. |
| `Verificado` | Checkbox | **Crítico.** Solo lo tildado es visible para la IA. |
| `Ultima_Revision` | Date | |
| `Usado_En` | *(se crea solo)* | Aparece al crear `Fuentes_Citadas` en `Leads` |
| `Veces_Usado` | Count | Sobre `Usado_En` |

### Vista obligatoria: `KB_Verificada`

Creá una vista **Grid** llamada exactamente `KB_Verificada` con este filtro:

```
Where  Verificado  is  checked
```

El nodo `RAG - Recuperar Conocimiento Verificado` apunta a esta vista por nombre. Si la renombrás, tenés que cambiar `vista_kb_verificada` en el nodo CFG.

### Carga inicial

Importá `semilla-base-conocimiento.csv` (17 fragmentos). Después de importar, revisá:

- El CSV trae `Verificado` como texto `true` / `false`. Convertí la columna a **Checkbox** y verificá que quedaron 16 tildados.
- La fila **`Precios: Borrador tarifas 2027 NO VALIDADO`** tiene que quedar **sin tildar**. Está a propósito: es la prueba de que el filtro funciona. En el video, mostrá que la IA nunca la cita.

---

## Tabla 3 · `Leads`

| Campo | Tipo de Airtable | Configuración |
|---|---|---|
| `Nombre` | Single line text | **Campo primario** |
| `Email` | Email | |
| `Telefono` | Phone number | |
| `Cargo` | Single line text | |
| `Mensaje` | Long text | |
| `Presupuesto_Declarado` | Number | Precisión: entero |
| `Origen` | Single select | `Web`, `LinkedIn`, `Referido`, `Evento` |
| `Empresa` | **Link to another record** | Tabla: `Empresas` · un solo registro |
| `Estado` | Single select | `Pendiente`, `Procesado por IA`, `En espera de aprobacion`, `Aprobado por Humano`, `Enviado`, `Rechazado por Humano`, `Vencido sin respuesta`, `En nurture`, `Archivado`, `Error`, `Revision manual` |
| `Segmento` | Single select | `VIP`, `Medio`, `Descarte` |
| `Score_IA` | Number | Precisión: entero |
| `Industria_Detectada` | Single select | Las 12 industrias de la lista de arriba |
| `Dolor_Detectado` | Single line text | |
| `Justificacion_IA` | Long text | |
| `Desglose_Score` | Long text | JSON con los 5 criterios puntuados. Hace auditable el score. |
| `Senal_De_Riesgo` | Single select | `ninguna`, `spam`, `fuera_de_alcance`, `competidor` |
| `Email_Asunto` | Single line text | |
| `Email_Borrador` | Long text | |
| `Confianza_IA` | Number | Precisión: 2 decimales |
| `Modo_RAG` | Single select | `rag_completo`, `degradado` |
| `Datos_Faltantes` | Long text | |
| `Fuentes_Citadas` | **Link to another record** | Tabla: `Base_Conocimiento` · **permitir varios registros** |
| `Gmail_Thread_Aprobacion` | Single line text | |
| `Gmail_Message_Aprobacion` | Single line text | |
| `Gmail_Thread_Lead` | Single line text | |
| `Aprobado_Por` | Single line text | |
| `Fecha_Decision` | Date | Incluir hora |
| `Fecha_Envio` | Date | Incluir hora |
| `Proxima_Accion` | Date | Incluir hora |
| `Hash_Dedup` | Single line text | Filtro anti-bucle |
| `Ejecucion_ID` | Single line text | |
| `Fecha_Ingreso` | **Created time** | |
| `Dias_En_Pipeline` | Formula | ver abajo |
| `Alerta_Confianza` | Formula | ver abajo |

### Fórmulas

`Dias_En_Pipeline`

```
DATETIME_DIFF(IF({Fecha_Envio}, {Fecha_Envio}, NOW()), {Fecha_Ingreso}, 'days')
```

`Alerta_Confianza`

```
IF(AND({Confianza_IA} < 0.6, {Confianza_IA} > 0), "REVISAR", "")
```

---

## Tabla 4 · `Log_Ejecuciones`

| Campo | Tipo de Airtable | Configuración |
|---|---|---|
| `Ejecucion_ID` | Single line text | **Campo primario.** Es el `$execution.id` de n8n. |
| `Lead` | **Link to another record** | Tabla: `Leads` · un solo registro |
| `Etapa` | Single select | `Validacion`, `Clasificacion_IA`, `Retrieval_RAG`, `Redaccion_IA`, `HITL`, `Envio`, `Fallo_No_Controlado` |
| `Resultado` | Single select | `OK`, `Error`, `Degradado`, `Rechazado`, `Timeout` |
| `Modelo_Usado` | Single select | `claude-haiku-4-5`, `claude-sonnet-5`, `n/a` |
| `Tokens_Input` | Number | entero |
| `Tokens_Output` | Number | entero |
| `Costo_USD_Calculado` | Number | Precisión: 6 decimales |
| `Fuentes_Recuperadas` | Number | entero |
| `Nodo_Fallido` | Single line text | |
| `Mensaje_Error` | Long text | |
| `Payload_Recibido` | Long text | |
| `Timestamp` | **Created time** | |
| `Es_Error` | Formula | ver abajo |
| `Es_Degradado` | Formula | ver abajo |

### Fórmulas

`Es_Error`

```
IF(OR({Resultado} = "Error", {Resultado} = "Timeout"), 1, 0)
```

`Es_Degradado`

```
IF({Resultado} = "Degradado", 1, 0)
```

---

## Las cinco vistas del dashboard

Creá estas vistas y compartí cada una con **Share view → Create a shareable grid view link**. Los cinco enlaces van al README.

### PANEL 1 · Embudo Comercial
Tabla `Leads`, tipo **Kanban**.
- Apilar por: `Estado`
- Campos en la tarjeta: `Nombre`, `Empresa`, `Score_IA`, `Segmento`, `Alerta_Confianza`
- Ordenar: `Score_IA` descendente

### PANEL 2 · Salud del Sistema
Tabla `Log_Ejecuciones`, tipo **Grid**.
- Agrupar por: `Etapa`, luego por `Resultado`
- En la barra de resumen de la columna `Es_Error`, elegí **Average**.
- Ese promedio **es** la tasa de error. Sin agrupar da la tasa global; agrupado da la tasa por etapa.
- Poné **Average** también en `Es_Degradado`: esa es la tasa de degradación del RAG.

### PANEL 3 · Costos por Modelo
Tabla `Log_Ejecuciones`, tipo **Grid**.
- Filtro: `Timestamp` is within `the past week`
  (no uses `this month`: la corrida del camino feliz fue el 31 de julio y quedaria afuera)
- Agrupar por: `Modelo_Usado`
- Resumen: **Sum** en `Costo_USD_Calculado`, `Tokens_Input` y `Tokens_Output`

### PANEL 4 · Cola de Aprobación
Tabla `Leads`, tipo **Grid**.

> Este panel solo tiene filas mientras hay un lead esperando decision humana. Capturalo en el momento de la demo del video, cuando el lead VIP quede esperando tu clic.

- Filtro: `Estado` is `En espera de aprobacion`
- Ordenar: `Score_IA` descendente
- Campos visibles: `Nombre`, `Empresa`, `Score_IA`, `Confianza_IA`, `Modo_RAG`, `Alerta_Confianza`, `Fecha_Ingreso`

### PANEL 5 · Calidad del Conocimiento
Tabla `Base_Conocimiento`, tipo **Grid**.
- Ordenar: `Veces_Usado` descendente
- Campos visibles: `Titulo`, `Tipo`, `Verificado`, `Veces_Usado`, `Ultima_Revision`

---

## Nota sobre dos campos

`Fecha_Ingreso` y `Timestamp` son fórmulas `CREATED_TIME()` en lugar de campos de tipo *Created time*.
La API de Airtable no permite crear campos *Created time*, y `CREATED_TIME()` devuelve exactamente el
mismo valor. El filtro anti-bucle (`IS_AFTER({Fecha_Ingreso}, DATEADD(NOW(), -24, 'hours'))`) funciona
igual sobre una fórmula.

---

## Token de acceso

Airtable ya no usa API keys. Necesitás un **Personal Access Token**:

1. https://airtable.com/create/tokens
2. Scopes: `data.records:read`, `data.records:write`, `schema.bases:read`
3. Access: seleccioná la base `Nexo IA - Motor de Leads`
4. Copiá el token (empieza con `pat...`) y pegalo en la credencial **Airtable Personal Access Token** de n8n.
