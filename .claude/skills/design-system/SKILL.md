---
name: design-system

description: Reglas del sistema de diseño del cliente Ecotur-ASOPRADO. Úsala SIEMPRE antes de crear o cambiar una pantalla, un widget, un color, un estilo de texto, un icono, un espaciado o un texto que lee el usuario, y al planear o auditar una fase que toque lib/screens, lib/widgets o lib/theme.
---

# Ecotur-ASOPRADO · Sistema de diseño

Una interfaz parece hecha a pedazos cuando cada pantalla decide sus propios colores, tamaños y radios. Aquí
esas decisiones se toman una vez, en `lib/theme/`, y cada pantalla se construye solo con ellas.

## Dirección visual: "Arrozal" (decidida por David el 23 dic)

Verde profundo, fotografía a sangre con el texto encima, titulares con carácter y botones de píldora. La
referencia son las mesas "B · Arrozal" del lienzo `https://claude.ai/artifact/VEFXF2A7dscMfAgVWUT63r`. La
paleta sale del logotipo de ASOPRADO (el azul del nombre, el naranja de su línea, el verde de los cultivos y
el celeste de la gota), sin copiarlo: David pidió que vaya alineada con él, no atada a él.

**Colores** (el contraste está medido; el de un par nuevo se mide antes de usarlo):

| Nombre | Valor | Uso | Contraste |
|---|---|---|---|
| `forest` | `#123524` | Fondo oscuro: portada, pie, velo sobre las fotos | blanco encima, 13,5:1 |
| `canvas` | `#FBFAF6` | Fondo de página | — |
| `surface` | `#FFFFFF` | Tarjetas, hojas, campos | — |
| `ink` | `#16281F` | Texto principal | 14,8:1 sobre `canvas` |
| `inkMuted` | `#4A5F53` | Texto de apoyo | 6,6:1 sobre `canvas` |
| `action` | `#F26A1B` | Fondo del botón principal, y solo eso | texto `onAction`, 6,0:1 |
| `onAction` | `#1A1206` | Texto sobre `action` | — |
| `actionText` | `#B4470B` | Naranja cuando es texto sobre fondo claro | 5,2:1 sobre `canvas` |
| `info` | `#1B3FA8` | Enlaces, elemento seleccionado, foco | 8,7:1 sobre `canvas`; blanco encima, 9,0:1 |
| `infoTint` | `#DDF1FA` | Fondo de un aviso informativo | `ink` encima, 13,3:1 |
| `positive` | `#1F7A3A` | Disponible, confirmada, éxito | 5,2:1 sobre `canvas` |
| `onForestMuted` | `#BFE3C8` | Texto de apoyo sobre `forest` | 9,6:1 |
| `danger` | `#B3261E` | Error | 6,3:1 sobre `canvas` |
| `line` | `#D5DDD6` | Bordes y separadores | — |
| `skeleton` | `#DCE3DC` | Marcadores de carga | — |
| `disabledFill` / `disabledText` | `#EFF1EC` / `#55685C` | Lo que no se puede elegir | 5,2:1 |

El naranja es de la acción principal y hay una por pantalla. El azul informa y selecciona; nunca compite con
el naranja en un mismo botón.

**Tipografía.** Titulares en Bricolage Grotesque (pesos 700 y 800); todo lo demás en DM Sans (400, 500 y 700).
Las dos tienen licencia abierta (OFL); se empaquetan en `assets/fonts/` y se declaran en `pubspec.yaml`, con
esos pesos y ninguno más. Escala: `display` 64 px en escritorio y 36 en teléfono; `h1` 32; `h2` 24; `h3` 20;
`body` 16; `bodySmall` 14; `label` 13. Interlineado 1,05 a 1,15 en titulares y 1,5 en texto.

**Forma.** Radios: 6 (tarjetas y fotos), 12 (campos), 24 (hojas inferiores) y píldora (botones y selectores).
Espaciado: 4, 8, 12, 16, 20, 24, 32, 48 y 64. Ancho máximo del contenido en escritorio: 1120 px. Sombras solo
en lo que flota (una hoja, un menú).

**Iconos.** Material, siempre la variante `_outlined`.

**Fotografías.** A sangre, con un velo de `forest` de abajo hacia arriba para que el texto se lea. Una tarjeta
sin foto cargada muestra su marcador de carga, no un icono de imagen rota. El logotipo de ASOPRADO va entero,
nunca recortado.

**Textos.** De tú, frases cortas, sin mayúsculas sostenidas salvo rótulos de una o dos palabras; el tono es de
aventura y agroturismo al alcance de cualquiera. Los estados de una reserva son los cuatro de la API:
"Pendiente de pago", "Confirmada", "Cancelada" y "Vencida".

## Reglas que no dependen de la dirección

1. **Un solo origen.** Colores, estilos de texto, radios, espaciados y sombras viven en `lib/theme/`. En
   `lib/screens/` y `lib/widgets/` no aparece `Color(0x…)`, `fontSize:`, `fontFamily:` ni
   `BorderRadius.circular(<número>)`. Si falta un valor, se añade al tema, una vez, con su nombre por uso
   (`surface`, `onSurfaceMuted`, `danger`), nunca por apariencia (`grey2`, `blueDark`).
2. **Componentes base antes que pantallas.** Botón primario y secundario, campo de texto, tarjeta, aviso
   (éxito, error), estado vacío, estado de error con reintento y esqueleto de carga existen una vez y se
   reutilizan. Una pantalla no vuelve a dibujar un botón.
3. **Cuatro estados por pantalla con datos:** cargando, vacío, error y con datos. Ninguno es una pantalla en
   blanco ni un texto técnico.
4. **Un juego de iconos, un trazo.** No se mezclan variantes rellenas y de contorno.
5. **Fuentes empaquetadas.** Toda familia y todo peso que el código pide está declarado en `pubspec.yaml`.
   Un peso que no está empaquetado no se pide.
6. **Jerarquía con pocos tamaños.** La escala tipográfica es corta y cada tamaño tiene un papel (título de
   pantalla, título de sección, cuerpo, apoyo, rótulo). Un tamaño nuevo necesita un papel nuevo.
7. **Teléfono y escritorio.** Cada pantalla se diseña para los dos con `ResponsiveHelper`: en escritorio el
   contenido tiene un ancho máximo y no se estira; en teléfono, las zonas que se tocan miden al menos 48 px.
8. **Contraste y accesibilidad.** Texto normal con contraste de al menos 4,5:1 sobre su fondo; el color nunca
   es la única señal de un estado; los controles sin texto llevan `Semantics` o `tooltip`.
9. **Textos que dicen la verdad.** Español claro, de tú, sin jerga técnica ni mayúsculas sostenidas en frases.
   Un rótulo afirma solo lo que la API afirma. Un error dice qué pasó y qué puede hacer la persona.
10. **Movimiento con motivo.** Una animación explica un cambio de estado o no existe.

## Lo que delata una interfaz genérica (no lo hagas)

Degradados decorativos, sombras en todo, tres familias tipográficas, insignias que no informan
("DESTACADO"), iconos de estilos mezclados, tarjetas dentro de tarjetas, textos de relleno, un color de
acento distinto por pantalla y bordes redondeados de un tamaño distinto en cada componente.

## Checklist de una fase de interfaz

- [ ] Las líneas que añado en `lib/screens/` y `lib/widgets/` no llevan colores, tamaños, familias ni radios
      escritos a mano.
- [ ] Uso los componentes base; si creé uno, es reutilizable y vive en `lib/widgets/common/`.
- [ ] La pantalla pinta cargando, vacío, error y con datos.
- [ ] La revisé a 375 px y a 1280 px de ancho (lo declara el handoff: David la mira).
- [ ] Ningún texto promete lo que la API no dice.
