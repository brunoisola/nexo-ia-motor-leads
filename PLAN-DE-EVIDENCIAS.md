# Plan de evidencias · orden de captura

Seguilo de arriba hacia abajo. El orden está pensado para que no tengas que volver atrás ni repetir ejecuciones.

**Antes de empezar, dos cosas:**

- Cerrá la pestaña **Credentials** de n8n y cualquier modal de credencial abierto
- Cerrá las pestañas de `console.anthropic.com` y `airtable.com/create/tokens`

Guardá todo en `evidencias/screenshots/` con el nombre exacto que figura en cada punto.

**Cómo capturar en Windows:** `Win + Shift + S` abre el recorte, elegís el área y se copia. Después `Win + V` o pegás en Paint y guardás. Para pantalla completa, la tecla `Impr Pant`.

---

## BLOQUE 1 · Capturas estáticas del flujo

No se ejecuta nada. Son 10 minutos.

- [ ] **`01-flujo-completo.png`**
  Abrí el flujo principal en n8n. Apretá la tecla `1` para encuadrar todo. Poné el navegador en pantalla completa con `F11`. Capturá.
  *Si queda ilegible, hacé dos: `01a-flujo-izquierda.png` y `01b-flujo-derecha.png`.*
  → Criterio 1, mapa de arquitectura

- [ ] **`02-nodo-cfg.png`**
  Doble clic en `CFG - Parametros del Sistema`. Se tienen que ver las variables: umbrales, modelos, precios, IDs.
  → Sin datos hardcodeados

- [ ] **`03-router-condiciones.png`**
  Doble clic en `RTR - Router por Segmento`. Se tienen que ver las 4 salidas nombradas y que el umbral es una expresión al nodo CFG, no un número escrito.
  → Check de seguridad 2, tipos de datos correctos

- [ ] **`04-prompt-dinamico.png`**
  Doble clic en `PREP - Armar Prompt Clasificador`. Mostrá el prompt con las variables `{{ }}` visibles.
  → Check de seguridad 3, prompt dinámico

- [ ] **`05-manejador-errores.png`**
  Abrí el workflow `Nexo IA - Manejador de Errores Global`. Capturá los 5 nodos.
  → Criterio 4, resiliencia

- [ ] **`06-error-workflow-enlazado.png`**
  En el flujo principal: **Settings** → mostrá el campo **Error Workflow** apuntando al manejador.
  → Criterio 4

---

## BLOQUE 2 · La ejecución exitosa que ya tenés

**No hace falta volver a correr.** Andá al menú **Executions** en el panel izquierdo de n8n y abrí la ejecución que salió bien (la que terminó en `Enviado`). Desde ahí se ve el input y el output de cada nodo.

- [ ] **`07-ejecucion-exitosa.png`**
  El lienzo completo de esa ejecución, con todos los nodos de la rama VIP en verde.
  → Criterio 1

- [ ] **`08-output-clasificador.png`**
  Nodo `IA - Clasificar Lead (Haiku)`, pestaña **Output**. Buscá el objeto `usage` con `input_tokens` y `output_tokens`.
  → Criterio 3, la evidencia de la matriz de costos

- [ ] **`09-rag-recuperado.png`**
  Nodo `RAG - Recuperar Conocimiento Verificado`, Output. Se tienen que ver los fragmentos recuperados.
  → RAG funcionando

- [ ] **`10-contexto-citable.png`**
  Nodo `RAG - Construir Contexto Citable`, Output. Mostrá el campo `contexto` con las etiquetas `[KB-1]`, `[KB-2]` y sus `record_id`.
  → Trazabilidad del RAG

- [ ] **`11-verificacion-citas.png`**
  Nodo `PREP - Verificar Citas y Costear`, Output. Mostrá `fuentes_verificadas`, `fuentes_inventadas` y `confianza`.
  → **La joya de tu entrega.** Control anti-alucinación

- [ ] **`12-email-aprobacion.png`**
  En Gmail, el mail `[APROBAR] Lead VIP 78/100`. Que se vean el borrador, las fuentes citadas, la confianza y los dos botones.
  → Criterio 4, Human-in-the-loop

- [ ] **`13-email-al-lead.png`**
  El mail que llegó a `+lead`, con el asunto *"Distribuidora Sur: primer paso para la temporada alta"*.
  → Canal de salida

---

## BLOQUE 3 · Los 5 tests ✅ COMPLETO

La consigna pide **mínimo 5 corridas** con al menos una del camino infeliz. Están las 5, y **3 son camino infeliz**.

| # | Escenario | Resultado | Costo USD |
|---|---|---|---|
| 01 | Lead VIP | score 78, RAG, redacción, HITL, envío | 0,029 |
| 04 | Email inválido | HTTP 400, fila de error en el log | 0 |
| 07 | Duplicado | HTTP 200 `duplicado_ignorado`, corte antes de gastar | 0 |
| 06 | Tipos sucios | casteo correcto, score 72, rama Medio | 0,0024 |
| 03 | Descarte | score 0, archivado, modelo caro sin tocar | 0,0020 |

### Test 04 · Email inválido

- [x] **`14-email-invalido-formulario.png`** — el formulario con `esto-no-es-un-email`
- [x] **`15-email-invalido-respuesta-400.png`** — la pestaña con `400` y `datos_incompletos`
- [x] **`16-email-invalido-lienzo.png`** — el lienzo saliendo por la rama false de `VAL - Datos Minimos Completos?`

### Test 07 · Duplicado

El lead del camino feliz ya estaba en `Leads`, así que el reenvío se cortó en el primer intento. Mejor evidencia: prueba la ventana de 24 h contra un ingreso real.

- [x] **`17-antibucle-formulario.png`**
- [x] **`18-antibucle-respuesta.png`** — `duplicado_ignorado`
- [x] **`19-antibucle-lienzo.png`** — corte en `VAL - Es Reingreso Duplicado?`, Airtable e IA en gris
  → **Check de seguridad 1** · nota en Drive: *NOTA - 16-17 antibucle (duplicado)*

### Test 06 · Tipos sucios

`USD 8.500,00` → `8500` y `sesenta` → `0`. El clasificador puntuó presupuesto 23/30, la banda de 2000-9999 USD: prueba de que el valor casteado llegó intacto hasta la decisión. Score 72, rama Medio.

- [x] **`20-tipos-sucios-formulario.png`**
- [x] **`21-tipos-sucios-salida-prep.png`** — Output de `PREP - Normalizar y Minimizar Datos`
- [x] **`22-tipos-sucios-lienzo-nurture.png`** — salida por `DB - Encolar en Nurture`, RAG y redacción en gris
  → **Check de seguridad 2** · nota en Drive: *NOTA - 18-19 tipos sucios (casteo)*

### Test 03 · Descarte

Score 0, desglose todo en cero, `senal_de_riesgo = fuera_de_alcance`. Costó 0,002045 USD contra los ~0,033 que habría costado sin router: 16 veces más barato.

- [x] **`23-descarte-formulario.png`**
- [x] **`24-descarte-lienzo.png`** — salida por `DB - Archivar Descarte` → `FIN - Cierre de Rama`, RAG y Sonnet en gris
  → Criterio 3 · nota en Drive: *NOTA - 20 descarte (el router como decision economica)*

### Descartados a propósito

Los escenarios 08 (inyección de prompt) y el simulacro de caída de la API **no se ejecutan**. El control anti inyección está documentado en el capítulo 4 del PDF y declarado en los dos prompts de sistema; la ruta de fallo de API está cableada y visible en el lienzo (`ERR - Log Fallo API Clasificador` → `DB - Marcar Lead En Error` → `ALERT - Avisar a Operaciones`). Con 5 corridas y 3 caminos infelices la consigna ya está cubierta.

---

## BLOQUE 4 · Airtable ✅ COMPLETO

- [x] **`25-airtable-leads.png`**
  Tabla `Leads` con los registros en distintos estados: `Enviado`, `En nurture`, `Archivado`.
  → Criterio 2

- [x] **`26-airtable-relaciones.png`**
  Expandí el lead que quedó en `Enviado` (clic en la flecha de la fila). Mostrá `Empresa` y `Fuentes_Citadas` como enlaces a otras tablas.
  → Criterio 2, tablas vinculadas

- [x] **`27-kb-verificada.png`**
  Tabla `Base_Conocimiento`, vista **`Grid view`**. Que se vea el fragmento `Precios: Borrador tarifas 2027 NO VALIDADO` **sin tildar**.
  → RAG con curaduría humana

- [x] **`28-kb-vista-filtrada.png`**
  La misma tabla en la vista **`KB_Verificada`**, donde ese fragmento **no aparece**.
  → La prueba de que la IA no puede ver información sin validar

- [x] **`29-log-ejecuciones.png`**
  Tabla `Log_Ejecuciones` con filas de varias etapas, mostrando modelo, tokens y costo por fila.
  → Criterio 3 y criterio 5

---

## BLOQUE 5 · Dashboard

Primero hay que crear las 5 vistas. La configuración exacta está en `airtable/ESQUEMA-AIRTABLE.md`, sección *Las cinco vistas del dashboard*.

- [x] Crear PANEL 1 · Embudo Comercial (Kanban de `Leads` por `Estado`)
- [x] Crear PANEL 2 · Salud del Sistema (`Log_Ejecuciones` agrupado por `Etapa`, **Average** en `Es_Error`)
- [x] Crear PANEL 3 · Costos por Modelo (`Log_Ejecuciones` agrupado por `Modelo_Usado`, **Sum** en costos y tokens). Filtro `Timestamp` **is within the past week**, no `this month`: la corrida del camino feliz fue el 31 de julio
- [x] Crear PANEL 4 · Cola de Aprobación (`Leads` filtrado por `Estado = En espera de aprobacion`)
- [x] Crear PANEL 5 · Calidad del Conocimiento (`Base_Conocimiento` ordenado por `Veces_Usado`)

Después, en **cada una**: menú de la vista → **Share view** → **Create a shareable grid view link**.

- [ ] **`30-panel-embudo.png`**
- [ ] **`31-panel-salud.png`** — que se vea el promedio de `Es_Error` en la barra de resumen. **Ese número es la tasa de error.**
- [ ] **`32-panel-costos.png`** — que se vea la suma de `Costo_USD_Calculado` por modelo
- [ ] **`33-panel-aprobacion.png`** — **sacala durante la demo del video**, cuando el lead VIP quede esperando tu clic. Fuera de ese momento el panel esta vacio
- [ ] **`34-panel-conocimiento.png`** — que se vea `Veces_Usado` con valores mayores a cero

- [x] **Los 5 enlaces ya estan pegados en el README**
- [ ] **Probá los 5 enlaces en una ventana de incógnito.** Si te piden iniciar sesión, no los compartiste bien y perdés el 20% completo

---

## BLOQUE 6 · Video de 3 minutos

Recién ahora, con todo funcionando y capturado.

**Con qué grabar en Windows, sin instalar nada:** `Win + G` abre la barra de juego de Xbox, que graba la pantalla. Alternativa más cómoda para compartir: **Loom**, gratis hasta 5 minutos.

### Preparación

- [ ] **Avisame antes de grabar** y limpio la tabla `Leads` desde acá, para que el filtro anti-bucle no te bloquee el lead de la demo
- [ ] Cerrá la pestaña de Credentials de n8n
- [ ] Borrá o archivá los mails de aprobación viejos. Dejá la bandeja limpia
- [ ] Tené abiertas y listas 4 pestañas: n8n con el lienzo, el formulario, Gmail, Airtable
- [ ] Cargá el chip **01 · Lead VIP** en el formulario y dejalo sin enviar

### Guion

El detalle bloque por bloque está en **`GUION-VIDEO.md`**, con los tiempos y qué decir en cada momento. El resumen:

| Tiempo | Qué mostrar |
|---|---|
| 0:00 a 0:25 | El problema y el formulario. Enviás la consulta |
| 0:25 a 1:35 | El lienzo pintándose. Abrís el clasificador y mostrás el `usage`. Abrís el router y mostrás que el umbral viene del CFG |
| 1:35 a 2:30 | El fragmento sin verificar en Airtable. La verificación de citas. El mail de aprobación y tu clic |
| 2:30 a 3:00 | El mail que le llegó al lead. El registro en Airtable con las citas. Los paneles de salud y costos |

**Lo que no podés recortar aunque te pases de tiempo:** el fragmento sin verificar, la verificación de citas y el clic de aprobación. Esos tres sostienen los criterios 2, 4 y 5.

- [ ] Grabado
- [ ] Subido como no listado o público
- [ ] Enlace pegado en el README

---

## BLOQUE 7 · GitHub

- [ ] Repositorio creado y **público**
- [ ] Todos los archivos subidos, incluida la carpeta `evidencias/screenshots/` con las capturas
- [ ] El `.gitignore` commiteado
- [ ] Verificación final: `grep -rn "sk-ant-\|patAAA\|AIza" .` no devuelve nada
- [ ] El README se ve bien renderizado en GitHub
- [ ] El PDF se abre desde el enlace del README
- [ ] Repasar `ANTES-DE-ENTREGAR.md` de punta a punta

---

## Resumen de tiempos

| Bloque | Qué | Tiempo |
|---|---|---|
| 1 | Capturas estáticas del flujo | 10 min |
| 2 | Capturas de la ejecución que ya tenés | 15 min |
| 3 | Los 4 tests restantes | 20 min |
| 4 | Airtable | 10 min |
| 5 | Crear y publicar los 5 paneles | 25 min |
| 6 | Video | 30 min con los ensayos |
| 7 | GitHub | 20 min |
| | **Total** | **unas 2 horas** |
