# research/

Investigaciones que todavía no son conocimiento permanente. Cada investigación es un directorio propio; no hay notas planas sueltas ni directorios `pending/`/`validated/`.

## Estructura

```text
research/
├── active/<nombre>/
│   ├── README.md        (opcional: pregunta, alcance, índice)
│   ├── sources.md       (opcional: fuentes externas y referencias usadas)
│   ├── hypotheses.md    (opcional: hipótesis y criterios de falsación)
│   ├── experiments/     (opcional: procedimientos y configuraciones probadas)
│   ├── evidence/        (opcional: salidas, datos y observaciones saneadas)
│   ├── analysis.md      (opcional: interpretación de la evidencia)
│   └── conclusion.md    (opcional: conclusión y próximos pasos)
└── archive/<nombre>/    (investigación completada, si se conserva)
```

Crea solo los archivos que aporten valor; no dejes carpetas ni plantillas vacías. Distingue siempre hipótesis, observaciones, interpretación y conclusiones. Las fuentes externas pertenecen a la investigación que las usa; `knowledge/references/` es material permanente de consulta, no bibliografía.

## Ciclo de vida

1. Crea `research/active/<nombre>/` y registra la pregunta y las fuentes relevantes.
2. Separa hipótesis de evidencia; enlaza experimentos y observaciones.
3. Analiza y concluye con el nivel de confianza y las afirmaciones no verificadas.
4. Si se completa, puedes moverlo a `research/archive/<nombre>/`.
5. Promueve las conclusiones útiles a `knowledge/`, `projects/`, `runbooks/`, `architecture/` o `decisions/ADR/` y enlaza la investigación como fundamento desde el documento definitivo.

Usa [templates/research.md](../templates/research.md) para conclusiones o notas técnicas con frontmatter. No hay investigaciones activas registradas actualmente.
