# Athox — Brief para Codex

Tagline: "Vive tu vida como un juego". Estética premium moderna: negro puro, blanco y morado eléctrico (#5B16E8) como único acento; tipografía sans limpia y ligera, mucho aire.
Logo: símbolo de doble chevrón blanco (línea fina) con rombo morado + wordmark "athox" en minúsculas, con peso decreciente letra a letra (a 900, t 800, h 600, o 500, x 400). Icono de app: símbolo sobre negro, versión redonda.

App móvil Flutter (Android + iOS) que convierte la vida real en un videojuego.
Idioma de la UI: español (preparar i18n para inglés después).

## Pilares (todos en el producto, por fases)
1. **Hábitos y progreso (RPG ligero)**: XP, niveles y stats de vida (Salud, Mente, Social, Dinero, Creatividad). El avatar es secundario: basta una tarjeta de nivel/stats, sin editor de personaje complejo.
2. **Misiones diarias**: quests diarias/semanales (propias y sugeridas), rachas, logros/insignias, recompensas al completar.
3. **Social/competitivo**: amigos, retos entre amigos, gremios, ranking semanal.

## Fases
- **Fase 1 (MVP, offline)**: crear hábitos/misiones, completar → XP + nivel + stats, rachas, logros, pantalla de perfil. Almacenamiento local (Drift/SQLite o Hive).
- **Fase 2**: notificaciones locales, misiones sugeridas diarias, más logros, temas visuales.
- **Fase 3**: cuentas (Supabase), amigos, retos, gremios, ranking.

## Requisitos técnicos
- Flutter estable, Dart null-safety, Riverpod para estado, go_router para navegación.
- Arquitectura por features (`lib/features/<feature>/{data,domain,ui}`).
- Tests unitarios para la lógica de XP/niveles/rachas (es el corazón del juego).
- UI estilo iOS-friendly y limpia, con feedback tipo juego (animación al subir de nivel, confeti, haptics).
- Sin anuncios ni dark patterns; privacidad primero.

## Primer paso para Codex
Crea el proyecto Flutter en esta carpeta, implementa la Fase 1 y deja `README.md` con cómo ejecutarlo.
