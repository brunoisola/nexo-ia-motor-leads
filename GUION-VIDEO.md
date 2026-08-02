# Guion del video demo · 3 minutos

Todos los números de este guion están **medidos en ejecuciones reales**. No hay ninguno estimado.

---

## Antes de apretar grabar

**Higiene, para no filtrar claves:**

- [ ] Cerrá la pestaña **Credentials** de n8n y cualquier modal de credencial abierto
- [ ] Cerrá `console.anthropic.com` y `airtable.com/create/tokens`
- [ ] Mirá la barra de marcadores: si tiene algo con un token, ocultala con `Ctrl + Shift + B`
- [ ] Abrí el nodo CFG y confirmá que no quedó ninguna clave pegada ahí

**Preparación de la demo:**

- [ ] En el formulario, cargá el chip **01 · Lead VIP** y **cambiá el email a `brunoisola12+demo@gmail.com`**
  Sin ese cambio el filtro anti bucle lo rechaza, porque el lead original ya está en la tabla
- [ ] Dejá el formulario cargado y **sin enviar**
- [ ] n8n en **modo prueba**, sin publicar. Es lo que hace que el lienzo se pinte en vivo, que es el mejor plano del video
- [ ] Archivá los mails de aprobación viejos. Que la bandeja quede limpia
- [ ] **Hacé una corrida de ensayo completa antes de grabar.** Sirve para dos cosas: que Gmail no pida reautorizar en vivo, y para confirmar que el nodo Wait resume bien en modo prueba. Si el resume falla, publicá el flujo y grabá en modo producción, que te gasta 1 de las 50 ejecuciones

**Las 5 pestañas abiertas y en orden:**

1. n8n, lienzo del flujo principal
2. El formulario, con el chip 01 cargado
3. Gmail
4. Airtable, tabla `Base_Conocimiento` en `Grid view`
5. Airtable, `PANEL 4` y `PANEL 3`

---

## Estructura: 25 s + 65 s + 60 s + 30 s

### Bloque 1 · El problema y el trigger (0:00 a 0:25)

> **Pantalla:** el lienzo completo de n8n, alejado. Apretá `1` para encuadrar.

**Decís:**

"Una consultora recibe leads por el formulario del sitio. El problema no es recibirlos: es que alguien los lea, decida cuáles valen la pena y escriba un primer contacto que no suene a plantilla. Esto lo resuelve entero, salvo un punto donde se detiene a propósito.

Cuatro tecnologías: n8n orquesta, Airtable es la memoria y la biblioteca, Claude procesa, Gmail es la salida."

> **Acción:** `Execute workflow`. Pasá al formulario, `Enviar consulta`. Volvé al lienzo.

---

### Bloque 2 · El procesamiento (0:25 a 1:30)

> **Pantalla:** el lienzo, siguiendo los nodos que se pintan de verde.

**Decís, mientras avanza:**

"Entra por webhook. Primero normaliza: el presupuesto puede llegar como texto y sale como número, porque más adelante lo comparo contra un umbral y no quiero comparar texto contra número.

Acá hay un filtro anti bucle: un hash de email más mensaje con ventana de 24 horas. Si el mismo lead entra dos veces, corta antes de escribir nada y antes de llamar a la IA.

Se crea el registro en Airtable y **acá responde 202**, antes de la IA. El formulario del sitio no espera ocho segundos.

Recién ahora llama al modelo. Uso Haiku, el barato, porque clasificar contra criterios explícitos no requiere razonamiento abierto."

> **Acción:** abrí `IA - Clasificar Lead (Haiku)`, pestaña Output. Señalá `score`, `desglose` y `usage`.

"Devuelve JSON estructurado y, clave para el panel de costos, devuelve los tokens consumidos. Mil cuarenta y ocho de entrada, doscientos setenta y cinco de salida. Por eso uso HTTP Request y no el nodo nativo: el nativo no expone el objeto `usage`, y sin eso no hay matriz de costos real.

Score 78, así que el router lo manda por la rama VIP."

> **Acción:** abrí `RTR - Router por Segmento`. Mostrá las 4 salidas nombradas y que el umbral es una expresión al nodo CFG.

"El umbral no está escrito acá: viene del nodo de configuración. Cambio el 75 por 85 en un solo lugar y cambian el router, el texto del prompt y el mail de aprobación. Los tres."

---

### Bloque 3 · El RAG auditable y la validación humana (1:30 a 2:30)

> **Pantalla:** output de `RAG - Construir Contexto Citable`.

**Decís:**

"Antes de escribir, el sistema va a buscar a su propia base de conocimiento. Y recupera solo de una vista filtrada por un check manual."

> **Acción:** pasá a Airtable, `Base_Conocimiento`, `Grid view`. Señalá la fila **`Precios: Borrador tarifas 2027 NO VALIDADO`** sin tildar.

"Este fragmento tiene precios de borrador sin aprobar. No está verificado, así que la IA no lo ve. Nunca lo va a citar. La curaduría es humana y es un check.

Cada fragmento recuperado entra al prompt con una etiqueta y su record_id, y la instrucción es explícita: tu única fuente de verdad es este contexto, si un dato no está, no lo inventes."

> **Acción:** volvé a n8n, abrí el output de `PREP - Verificar Citas y Costear`. Señalá `fuentes_verificadas`, `fuentes_inventadas` y `confianza`.

"Y acá está lo que me parece más interesante. El modelo devuelve qué fragmentos dice haber usado, y un nodo posterior los cruza contra los que realmente se recuperaron. Si inventa un identificador se descarta, baja la confianza y se fuerza revisión humana. La trazabilidad no es declarativa, se verifica.

En la corrida anterior esto se vio funcionando: el borrador citó el precio de 450 dólares del diagnóstico, que sale de la base, y para el precio del proyecto completo escribió que lo confirma un especialista, porque ese dato no estaba en el contexto."

> **Acción:** pasá a Gmail. Abrí el mail `[APROBAR] Lead VIP 78/100`.

"El flujo se detiene. Me llega el borrador, el score con su justificación, las fuentes que usó, la confianza y dos botones. **Sin este clic no sale nada.** Y si no respondo en 48 horas el lead se marca vencido y tampoco sale nada. La omisión nunca dispara la acción."

> **Acción:** ANTES de aprobar, pasá al `PANEL 4` de Airtable. Mostralo con la fila esperando. **Sacá acá la captura `33-panel-aprobacion.png`.**

"Este panel muestra qué está esperando decisión humana ahora mismo. En este momento, este lead."

> **Acción:** volvé a Gmail y hacé clic en **APROBAR Y ENVIAR**.

---

### Bloque 4 · Resultado y paneles (2:30 a 3:00)

> **Pantalla:** Gmail, el mail recibido en la casilla del lead.

**Decís:**

"El email sale con el asunto y el cuerpo que aprobé."

> **Acción:** Airtable, tabla `Leads`, expandí el registro. Mostrá `Estado`, `Fuentes_Citadas` y `Confianza_IA`.

"El lead queda con las citas vinculadas como relación. Puedo abrir cualquiera y ver exactamente qué leyó la IA para escribirle."

> **Acción:** `PANEL 3`, costos.

"El panel de costos usa los tokens que devuelve la API, no una estimación. Sobre mil leads mensuales con veinte por ciento calificando VIP, esto cuesta **siete dólares con setenta y cuatro al mes**. Usar el modelo más caro para todo y para todos, sin router, costaría **cincuenta y seis**. Ochenta y seis por ciento de ahorro, y la palanca principal es una sola decisión: el ochenta por ciento de los leads nunca llega al modelo caro."

---

## Los números que podés decir de memoria

| Dato | Valor real medido |
|---|---|
| Score del lead de la demo | 78 sobre 100 |
| Tokens del clasificador | 1048 entrada, 275 salida |
| Costo del clasificador | 0,0024 USD |
| Tokens del redactor | 2059 entrada, 1360 salida |
| Costo del redactor | 0,0266 USD |
| Costo mensual, 1000 leads | 7,74 USD |
| Costo sin router, todo con el modelo caro | 56,41 USD |
| Ahorro | 86 % |
| Costo por lead ingresado | 0,0077 USD |
| Costo por propuesta redactada | 0,0387 USD |
| Tasa de error del sistema | 0,17 |
| Gasto total de todas las pruebas | 0,033438 USD |

---

## Tres formas de abrir

Elegí la que te salga más natural.

**Opción A · Directa**
> "Una consultora recibe leads por el formulario del sitio. El problema no es recibirlos: es que alguien los lea, decida cuáles valen la pena y escriba un primer contacto que no suene a plantilla."

**Opción B · Por el número**
> "Este sistema procesa mil leads al mes por siete dólares con setenta y cuatro. No porque use un modelo barato, sino porque el ochenta por ciento de los leads nunca llega al modelo caro. Les muestro cómo."

**Opción C · Por la objeción**
> "El problema de automatizar el contacto comercial con IA no es técnico, es de confianza: nadie quiere que un modelo le invente un precio a un cliente. Este sistema resuelve eso de dos maneras, y las dos se ven en la demo."

---

## Si te pasás de tiempo

Recortá en este orden:

1. La explicación del filtro anti bucle en el bloque 2, que ya está documentada en el PDF
2. El detalle del `usage` y por qué HTTP Request en vez del nodo nativo
3. El panel 3: decí solo el número final, sin mostrar la pantalla

**No recortes nunca:** el fragmento sin verificar, la verificación de citas y el clic de aprobación. Esos tres sostienen los criterios 2, 4 y 5 de la rúbrica, que son el 60 % de la nota.

---

## Después de grabar

- [ ] Subilo a YouTube como **no listado** o a Loom
- [ ] Probá el enlace en ventana de incógnito
- [ ] Pasámelo y lo pego en el README
- [ ] No te olvides de la captura `33-panel-aprobacion.png`
