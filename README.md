# RadarOfertas

PWA comunitaria para publicar y encontrar rebajas presenciales de corta duración en el Gran Concepción. Proyecto semestral de Proyecto Informático, Ingeniería Civil Informática, Universidad de Concepción.

## El problema

Las rebajas de góndola (productos por vencer, saldos, liquidaciones de fin de día) duran horas y no se publican en internet. Quien no pasa por el local en ese momento no se entera y paga el precio normal.

## Cómo funciona

Quien ve una rebaja la fotografía, confirma la ubicación del local en el mapa, elige la categoría y la publica. Un moderador la aprueba y desde ese momento aparece en el mapa y en una lista ordenada por cercanía. Cada oferta vence a las 24 h. Para mirar el mapa no hace falta cuenta; para publicar, confirmar o reportar, sí.

## Stack

| Pieza | Tecnología |
|---|---|
| Cliente | PWA en React + Leaflet (Leaflet.markercluster), con estilos en Tailwind CSS |
| API | FastAPI serverless en Vercel |
| Base de datos | PostgreSQL + PostGIS en Supabase |
| Fotos y respaldos | Cloudflare R2 |
| Tareas programadas | GitHub Actions cada hora: purga de ofertas vencidas y `pg_dump` |

Todo corre en niveles gratuitos. El detalle y su justificación están en [docs/prd/PRD.md](docs/prd/PRD.md).

## Estructura

```
radarofertas/
├── AGENTS.md           Instrucciones para agentes de código
├── CLAUDE.md           Apunta a AGENTS.md
├── docs/
│   ├── curso/          Enunciado y rúbricas
│   ├── e1/             SRS entregado en E1
│   ├── e2/             Revisión preliminar de diseño (E2)
│   ├── prd/            PRD: fuente de verdad del producto
│   ├── adr/            Registros de decisiones de arquitectura
│   ├── arquitectura/   Diagramas C4 y de secuencia
│   └── poc/            Prueba de concepto y sus resultados
├── apps/
│   ├── web/            PWA (React + Leaflet + Tailwind)
│   └── api/            API (FastAPI)
├── db/
│   ├── migrations/
│   └── seeds/
├── .github/workflows/
├── .specify/           Spec Kit: constitución, plantillas y scripts
├── .opencode/commands/ Comandos de Spec Kit para OpenCode
├── .claude/skills/     Habilidades de Spec Kit para Claude Code
└── docker-compose.yml  Entorno local: API + PostGIS
```

## Estado

La fase de diseño está cerrada (E1 y E2 entregadas). Existe la base del proyecto: esqueleto de la API y de la PWA, esquema inicial de la base de datos e integración continua. Todavía no hay requisitos funcionales implementados. El alcance para E3 (17-11-2026) está en el [PRD, §14.2](docs/prd/PRD.md).

Para instalar y correr el proyecto, ver la sección "Comandos" de [AGENTS.md](AGENTS.md). Quién hace qué y cómo integrar sin pisarse está en el [plan de desarrollo](docs/plan-desarrollo.md).

## Equipo

Daniel Soto · Cristóbal Figueroa · Alan Ibacache · Alonso Bustos · Martín Figueroa · Joaquín San Martín

## Documentación

Toda la documentación está en [docs/](docs/).
