# Capturas de evidencia · 37 imágenes

Todas corresponden al sistema corriendo de verdad. Ninguna está montada ni recortada para ocultar nada.

Las ejecuciones documentadas son **5**, de las cuales **3 son del camino infeliz**.

---

## Bloque 1 · El flujo, sin ejecutar (01 a 06)

| Archivo | Qué muestra | Qué evidencia |
|---|---|---|
| `01a-flujo-izquierda.png` | Mitad izquierda del lienzo: ingesta, validación, anti bucle, alta en Airtable, clasificador | Criterio 1 · arquitectura |
| `01b-flujo-derecha.png` | Mitad derecha: router, RAG, redacción, verificación de citas, HITL y envío | Criterio 1 · arquitectura |
| `02-nodo-cfg.png` | El nodo `CFG - Parametros del Sistema` con las 31 variables | Sin valores hardcodeados |
| `03-router-condiciones.png` | `RTR - Router por Segmento` con las 4 salidas y el umbral como expresión al CFG | Check de seguridad 2 · tipos correctos |
| `04a-prompt-expresiones.png` | El prompt del clasificador con las expresiones `{{ }}` sin resolver | Check de seguridad 3 · prompt dinámico |
| `04b-prompt-resuelto.png` | El mismo prompt ya resuelto en ejecución | Check de seguridad 3 |
| `05-manejador-errores.png` | El workflow `Nexo IA - Manejador de Errores Global`, 5 nodos | Criterio 4 · resiliencia |
| `06-error-workflow-enlazado.png` | Settings del flujo principal con el Error Workflow enlazado | Criterio 4 |

## Bloque 2 · La ejecución del camino feliz (07 a 13)

Lead VIP, score 78. Costó 0,029 USD.

| Archivo | Qué muestra | Qué evidencia |
|---|---|---|
| `07a-executions-lista.png` | El historial de ejecuciones de n8n | Trazabilidad |
| `07b-ejecucion-rama-vip.png` | El lienzo con toda la rama VIP en verde | Criterio 1 |
| `08-output-clasificador.png` | Output de `IA - Clasificar Lead (Haiku)` con `score`, `desglose` y el objeto `usage` | Criterio 3 · los tokens medidos |
| `09-rag-recuperado.png` | Los fragmentos recuperados de la base de conocimiento | RAG funcionando |
| `10-contexto-citable.png` | El contexto armado con etiquetas `[KB-n]` y sus `record_id` | Trazabilidad del RAG |
| `11-verificacion-citas.png` | `fuentes_verificadas`, `fuentes_inventadas` y `confianza` | Control anti alucinación |
| `12-email-aprobacion.png` | El mail `[APROBAR] Lead VIP 78/100` con borrador, fuentes y los dos botones | Criterio 4 · human-in-the-loop |
| `13-email-al-lead.png` | El mail que efectivamente recibió el lead | Canal de salida |

## Bloque 3 · Los 4 caminos infelices (14 a 24)

### Test 04 · Email inválido

| Archivo | Qué muestra |
|---|---|
| `14-email-invalido-formulario.png` | El formulario con `esto-no-es-un-email` |
| `15-email-invalido-respuesta-400.png` | HTTP 400 con motivo `datos_incompletos` |
| `16-email-invalido-lienzo.png` | Salida por la rama false de `VAL - Datos Minimos Completos?` |

### Test 07 · Duplicado

| Archivo | Qué muestra |
|---|---|
| `17-antibucle-formulario.png` | El reenvío de un lead ya ingresado |
| `18-antibucle-respuesta.png` | HTTP 200 con motivo `duplicado_ignorado` |
| `19-antibucle-lienzo.png` | Corte en `VAL - Es Reingreso Duplicado?`, con Airtable y los nodos de IA en gris |

> **Responde el check de seguridad 1 de la consigna.** El filtro corta antes de escribir en la base y antes de llamar a la IA. Costo de un duplicado: cero.

### Test 06 · Tipos sucios

| Archivo | Qué muestra |
|---|---|
| `20-tipos-sucios-formulario.png` | `USD 8.500,00` y `sesenta` cargados a propósito como texto |
| `21-tipos-sucios-salida-prep.png` | `presupuesto_usd: 8500` y `empleados: 0` |
| `22-tipos-sucios-lienzo-nurture.png` | Score 72, salida por la rama Medio hacia `DB - Encolar en Nurture` |

> **Responde el check de seguridad 2.** El clasificador puntuó presupuesto 23 sobre 30, que es la banda de 2000 a 9999 USD. Si el casteo hubiera devuelto `8.5` habría caído en la banda de 1 a 1999. Ese número prueba que el valor casteado llegó intacto hasta la decisión de negocio.

### Test 03 · Descarte

| Archivo | Qué muestra |
|---|---|
| `23-descarte-formulario.png` | Lead sin empresa, sin cargo y sin presupuesto |
| `24-descarte-lienzo.png` | Score 0, salida por `DB - Archivar Descarte`, con RAG y Sonnet en gris |

> **Criterio 3, la prueba visual del ahorro.** Esta ejecución costó 0,002045 USD. Sin router, mandando todo al modelo caro, habría costado unos 0,033. Dieciséis veces más.

## Bloque 4 · Las tablas de Airtable (25 a 29)

| Archivo | Qué muestra | Qué evidencia |
|---|---|---|
| `25-airtable-leads.png` | 5 leads cubriendo los 5 estados del sistema | Criterio 2 |
| `26-airtable-relaciones.png` | Un lead expandido con `Empresa`, `Fuentes_Citadas` y `Log_Ejecuciones` como relaciones | Criterio 2 · tablas vinculadas |
| `27-kb-verificada.png` | `Base_Conocimiento` completa, con el fragmento `Precios: Borrador tarifas 2027 NO VALIDADO` sin tildar | RAG con curaduría humana |
| `28-kb-vista-filtrada.png` | La vista `KB_Verificada`, donde ese fragmento no aparece | La IA no puede leer información sin validar |
| `29-log-ejecuciones.png` | El registro de auditoría con etapa, modelo, tokens y costo por fila | Criterios 3 y 5 |

> En `25` hay dos leads con el mismo nombre y el mismo score 78: uno terminó en `Enviado` y el otro en `Rechazado por Humano`. La diferencia fue qué botón se apretó. Es la prueba de que el human-in-the-loop es una puerta real.

## Bloque 5 · El dashboard (30 a 34)

| Archivo | Qué muestra | Qué evidencia |
|---|---|---|
| `30-panel-embudo.png` | PANEL 1, Kanban de leads por estado | Criterio 5 |
| `31-panel-salud.png` | PANEL 2, agrupado por etapa, con `Prom. 0,17` de `Es_Error` | Criterio 5 · tasa de error |
| `32-panel-costos.png` | PANEL 3, agrupado por modelo, con la suma de costos y tokens | Criterio 3 |
| `33-panel-aprobacion.png` | PANEL 4 con un lead esperando decisión humana en ese momento | Criterio 4 |
| `34-panel-conocimiento.png` | PANEL 5 ordenado por `Veces_Usado` | Qué fragmentos usa realmente la IA |

Los 5 paneles están publicados. Los enlaces están en el README principal.

---

## Nota sobre privacidad

Ninguna captura muestra claves de API, tokens ni la pestaña de credenciales de n8n. Los dominios y datos de los leads son ficticios, salvo la casilla de correo, que es una dirección propia con alias.
