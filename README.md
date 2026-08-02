# Ecosistema de Automatización IA Autónomo · Motor de Leads con RAG y HITL

Entrega final del curso de automatización con IA.
Sistema en producción que resuelve un proceso comercial de punta a punta: recibe un lead, lo califica con IA, recupera conocimiento verificado de una base propia, redacta el primer contacto anclado a esa evidencia, y espera aprobación humana antes de enviar nada.

**Caso de negocio:** *Nexo IA Consulting*, consultora que implementa automatización con IA para pymes de LATAM.

---

## Las cuatro categorías obligatorias

| Categoría | Herramienta | Rol en el sistema |
|---|---|---|
| **Orquestador** | n8n Cloud | 49 nodos en el flujo principal + 5 en el manejador de errores |
| **Base de datos** | Airtable | 4 tablas vinculadas: memoria, biblioteca RAG y registro de auditoría |
| **Procesamiento IA** | Anthropic Claude | `claude-haiku-4-5` clasifica, `claude-sonnet-5` redacta con RAG |
| **Canal de salida** | Gmail API | Aprobación, propuesta al lead y alertas, con mapeo de Thread ID |

---

## Los 5 entregables de la rúbrica

| # | Criterio | Peso | Dónde está |
|---|---|---|---|
| 1 | Mapa de arquitectura | 20 % | [PDF](documentacion/entrega-final-arquitectura-y-documentacion.pdf), capítulo 1 (página apaisada) |
| 2 | Estructuras de datos documentadas | 20 % | [PDF](documentacion/entrega-final-arquitectura-y-documentacion.pdf), capítulo 2 · detalle en [ESQUEMA-AIRTABLE.md](airtable/ESQUEMA-AIRTABLE.md) |
| 3 | Matriz de costos y optimización | 20 % | [PDF](documentacion/entrega-final-arquitectura-y-documentacion.pdf), capítulo 3 |
| 4 | Seguridad y resiliencia | 20 % | [PDF](documentacion/entrega-final-arquitectura-y-documentacion.pdf), capítulo 4 |
| 5 | Dashboard de control | 20 % | [PDF](documentacion/entrega-final-arquitectura-y-documentacion.pdf), capítulo 5 · enlaces públicos abajo |

---

## Enlaces obligatorios

### Base de datos en modo lectura
- Base `Proyecto Coder` (`appGQx75f5oiCwjkJ`): [Abrir en modo lectura](https://airtable.com/appGQx75f5oiCwjkJ/shrvkhma5CW3UzqxE)

### Dashboard de control (5 vistas públicas)
| Panel | Qué muestra | Enlace |
|---|---|---|
| 1 · Embudo Comercial | Leads por estado, en Kanban | [Abrir](https://airtable.com/appGQx75f5oiCwjkJ/shrhhryKh1fdGByfi) |
| 2 · Salud del Sistema | Tasa de error por etapa del pipeline | [Abrir](https://airtable.com/appGQx75f5oiCwjkJ/shrt6ZEjsIU3oLXC8) |
| 3 · Costos por Modelo | Gasto y tokens por modelo | [Abrir](https://airtable.com/appGQx75f5oiCwjkJ/shr9TOqOweGuIApNG) |
| 4 · Cola de Aprobación | Qué espera decisión humana ahora | [Abrir](https://airtable.com/appGQx75f5oiCwjkJ/shrCKn25dE8HNeuiY) |
| 5 · Calidad del Conocimiento | Qué fragmentos usa realmente la IA | [Abrir](https://airtable.com/appGQx75f5oiCwjkJ/shrRoE3lnzB3ZbvCU) |

### Video demo
- [Ver la demo (2:30)](https://youtu.be/ea4_cd2DsHU)

---

## Contenido del repositorio

```
.
├── README.md                        este archivo
├── GUIA-DE-MONTAJE.md               paso a paso para reproducir el sistema
├── GUION-VIDEO.md                   guion cronometrado de la demo de 3 minutos
├── PLAN-DE-EVIDENCIAS.md            orden de capturas, tests y grabacion
├── ANTES-DE-ENTREGAR.md             checklist final de 7 puntos
├── documentacion/
│   ├── entrega-final-arquitectura-y-documentacion.pdf    28 páginas, los 5 criterios
│   └── prompts-del-sistema.md                            los 4 prompts transcritos completos
├── flujos/
│   ├── nexo-motor-leads-principal.json          49 nodos
│   └── nexo-manejador-errores-global.json        5 nodos
├── airtable/
│   ├── ESQUEMA-AIRTABLE.md                      campos, tipos, fórmulas y vistas
│   └── semilla-base-conocimiento.csv            17 fragmentos para el RAG
└── evidencias/
    ├── formulario-demo.html                     formulario de contacto con los 8 escenarios
    ├── payloads-prueba/                         8 escenarios + script de test
    └── screenshots/                             capturas del flujo funcionando
```

---

## Cómo funciona, en una pasada

```
Formulario web
   ↓ POST
Webhook n8n  →  normalización y minimización de datos  →  validación estricta
   ↓                                                         ↓ falla
filtro anti-bucle (hash + ventana 24 h)                   HTTP 400 + log
   ↓
alta en Airtable (Empresa + Lead)  →  HTTP 202 al formulario
   ↓
IA clasificadora (Haiku, temp 0, JSON forzado)  →  score 0-100
   ↓
ROUTER
   ├── VIP (≥75)      →  recupera KB verificada  →  redacta con Sonnet  →  verifica citas
   │                        ↓
   │                     HITL: email con borrador + 2 botones  →  ESPERA
   │                        ↓ clic humano
   │                     envío al lead  →  registro de Thread ID  →  confirmación en el hilo
   ├── Medio (40-74)  →  encolar en nurture, sin contacto
   ├── Descarte (<40) →  archivar
   └── Sin score      →  revisión manual
```

Toda ruta de error escribe en `Log_Ejecuciones`, que es la fuente del panel de salud.

---

## Lo que hace distinto a este sistema

**El RAG es auditable, no declarativo.**
El modelo devuelve los `record_id` de los fragmentos que dice haber usado. Un nodo posterior los cruza contra los que realmente se recuperaron y descarta cualquiera inventado, baja la confianza y fuerza revisión humana. Las citas que sobreviven quedan guardadas como relación en Airtable. Se puede abrir cualquier lead y ver exactamente qué leyó la IA para escribirle.

**El router es una decisión económica.**
Solo el 20 % de los leads llega al modelo caro. Esa sola decisión explica la mayor parte del 85 % de ahorro documentado en el capítulo 3 del PDF.

**La configuración vive en un solo nodo.**
Umbrales, modelos, precios, IDs de tabla y destinatarios están en `CFG - Parametros del Sistema`. Subir el umbral VIP de 75 a 85 es cambiar un número: el prompt, el router y el email de aprobación se ajustan solos.

**Nada crítico ocurre sin un humano.**
El nodo Wait detiene la ejecución. Si nadie responde en 48 horas, el lead se marca como vencido y **no se lo contacta**. La omisión nunca dispara la acción.

---

## Check de seguridad

| Pregunta | Respuesta |
|---|---|
| ¿Hay filtro anti bucles infinitos? | Sí. Hash de deduplicación con ventana de 24 h, más ausencia deliberada de triggers sobre la propia base de datos. |
| ¿Se comparan tipos de datos correctos? | Sí. Casteo explícito en origen, `typeValidation: strict` en todos los IF y el Switch, y operadores tipados. El escenario de prueba 06 lo verifica con datos sucios a propósito. |
| ¿El prompt de IA es dinámico? | Sí. 23 expresiones dinámicas entre los cuatro campos: umbrales, fecha, datos del lead y contexto RAG. Ningún valor escrito a mano. Transcripción completa en [`documentacion/prompts-del-sistema.md`](documentacion/prompts-del-sistema.md). |

Detalle completo en el capítulo 4 del PDF.

---

## Reproducirlo

Ver [`GUIA-DE-MONTAJE.md`](GUIA-DE-MONTAJE.md). Unos 90 minutos desde cero.

El JSON del flujo se importa sin credenciales: trae marcadores `REEMPLAZAR_ID_CRED_*` en lugar de identificadores reales. Ninguna clave de API está en este repositorio.

---

## Costo de operación

Sobre 1000 leads mensuales, con un 20 % calificando como VIP:

| Escenario | USD / mes | Ahorro |
|---|---|---|
| **Diseño implementado** (Haiku clasifica, Sonnet redacta solo a VIP) | **7,74** | — |
| Sonnet para las dos tareas | 12,58 | 39 % |
| Opus para todo y para todos, sin router | 56,41 | **86 %** |

**0,0077 USD por lead ingresado. 0,0387 USD por propuesta redactada.**

Los tokens de estas cifras están **medidos en ejecuciones reales contra la API**, no estimados. El capítulo 3 del PDF documenta la diferencia entre la estimación inicial y la medición, y por qué la redacción costó más del doble de lo previsto.

Matriz de decisión completa por tarea, con las alternativas descartadas y sus motivos, en el capítulo 3 del PDF.
