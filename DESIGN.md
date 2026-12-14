---
name: athox
description: Sistema visual de la app Flutter nativa.
colors:
  primary: "#5B16E8"
  background: "#000000"
  surface: "#111113"
  foreground: "#FFFFFF"
  muted: "#AAAAAF"
  divider: "#28282C"
  outline: "#414145"
  progress-track: "#353538"
typography:
  headlineLarge:
    fontSize: "36px"
    fontWeight: 300
    letterSpacing: "-1px"
  headlineMedium:
    fontSize: "30px"
    fontWeight: 300
    letterSpacing: "-0.6px"
  titleLarge:
    fontSize: "22px"
    fontWeight: 500
  titleMedium:
    fontSize: "17px"
    fontWeight: 500
  bodyLarge:
    fontSize: "17px"
    lineHeight: 1.5
  bodyMedium:
    fontSize: "15px"
    lineHeight: 1.5
  bodySmall:
    fontSize: "13px"
    lineHeight: 1.45
  labelLarge:
    fontSize: "15px"
    fontWeight: 600
rounded:
  control: "14px"
  surface: "16px"
  progress: "4px"
spacing:
  xs: "4px"
  sm: "8px"
  compact: "12px"
  md: "16px"
  roomy: "20px"
  page: "24px"
  section: "28px"
  lg: "32px"
  xl: "40px"
components:
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.foreground}"
    rounded: "{rounded.control}"
    typography: "{typography.labelLarge}"
  input:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.control}"
  progress-card:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.surface}"
    padding: "{spacing.page}"
---

# Design System: athox

## Overview

Identidad fijada por el usuario: negro puro, blanco, un único acento morado, sans ligera y aire. App nativa en modo Operate: controles reconocibles, progreso legible y acciones accesibles. La autoridad visual es el código Flutter, especialmente `lib/core/theme.dart`, `lib/core/brand.dart` y `lib/app.dart`.

## Colors

### Primary

Morado para acciones primarias, selección, progreso e insignias ganadas. Texto blanco sobre morado. Los iconos de la navegación inferior permanecen blancos, también dentro del indicador seleccionado.

### Neutral

Negro en el fondo, superficie oscura en tarjetas y campos, blanco en contenido principal y gris en texto secundario. Separadores, contornos y pista de progreso usan sus tokens neutrales. Los avisos flotantes invierten la pareja: fondo blanco y texto negro. Los errores se explican con texto y semántica; no incorporan otro acento.

## Typography

Sans predeterminada de Flutter/plataforma, sin una familia personalizada. Titulares ligeros; títulos de peso medio y etiquetas de acción seminegritas. Los tamaños de la cabecera equivalen a unidades lógicas de Flutter; `px` es su representación portable en la cabecera. Se conserva el escalado de texto del sistema.

La marca se escribe `athox`, siempre en minúsculas; el wordmark usa peso 300, tamaño proporcional al símbolo y espaciado de letras de -1.

## Layout

Margen horizontal de pantalla (24 dp), contenido principal centrado con ancho máximo (760 dp) y editor con máximo (680 dp). Navegación inferior por debajo de 720 dp; rail a partir de ese ancho. Cabecera de la aplicación (72 dp). Las listas usan espacio vertical y separadores; los filtros y opciones se distribuyen con `Wrap` y separación de 8 dp.

## Elevation & Depth

Las superficies de contenido son planas: contraste tonal y espacio, sin sombras personalizadas. Diálogos, navegación, campos y estados conservan el comportamiento Material 3 de Flutter; la cabecera y la navegación inferior eliminan el tinte de superficie.

## Shapes

Controles y campos suavemente redondeados; tarjetas de progreso con radio propio. Iconografía Cupertino monocroma. El símbolo vectorial conserva dos chevrones blancos finos, con extremos redondeados, y un rombo morado superior. El icono de aplicación sigue el compromiso de círculo negro.

## Components

- **Botones:** primario morado con texto blanco; contorneado con texto blanco. Tamaño mínimo (48 × 52 dp). Opciones de dificultad: superficie y contorno neutrales en reposo, morado al seleccionar. Estados de interacción y deshabilitado nativos.
- **Campos:** relleno de superficie, contorno neutral, etiqueta y mensajes de validación visibles. Foco y selección según el tema Material 3.
- **Chips:** `ChoiceChip` nativo para frecuencia, stat y filtros; estado seleccionado y etiqueta explícitos.
- **Navegación:** tres destinos con icono y etiqueta; indicador morado, navegación inferior negra y rail negro en anchuras amplias.
- **Progreso:** tarjeta con padding de página, barra de 5 dp y etiqueta semántica de XP. Transición de XP (650 ms, `easeOutCubic`) y cambio de nivel (450 ms). Al subir de nivel, diálogo con confeti blanco y morado (1800 ms). `disableAnimations` anula esas animaciones; completar y guardar aportan háptica.

## Do's and Don'ts

- **Do** conservar negro, blanco y el único acento morado, tipografía ligera y espacio amplio.
- **Do** reutilizar widgets nativos y mantener etiquetas, semántica y escalado del sistema.
- **Do** mostrar progreso real y una celebración puntual, sin presión ni penalizaciones.
- **Don't** sustituir el símbolo o cambiar `athox` a mayúsculas.
- **Don't** añadir colores de acento, familias tipográficas o sombras decorativas sin una decisión explícita.
