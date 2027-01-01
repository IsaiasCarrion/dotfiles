---
name: documentacion-tecnica-es
description: Redactar y revisar documentación técnica en español uniforme para este repositorio. Usar al crear, editar o auditar README, docs/, AGENTS.md y mensajes de ayuda de scripts.
---

# Documentación técnica en español

Aplicar estas reglas a toda la documentación versionada en `~/dotfiles`.

## Idioma y estilo

- Escribir en español técnico claro y uniforme; usar el mismo tratamiento en
  todo el documento (imperativo con voseo o impersonal, sin mezclarlo).
- Traducir títulos, secciones, mensajes de ayuda, avisos y errores de scripts.
- Conservar en su forma original nombres de archivos, rutas, comandos, claves de
  configuración, paquetes, unidades systemd y nombres propios de herramientas.
- Evitar anglicismos innecesarios; si un término inglés es el nombre oficial,
  explicarlo la primera vez en español.
- Preferir frases cortas, voz activa y pasos numerados para procedimientos.

## Exactitud y verificabilidad

- Contrastar cada afirmación con el repositorio o el sistema real antes de
  escribirla.
- Distinguir explícitamente entre **verificado**, **documentado** y **pendiente**.
- No declarar PASS ni “funciona” sin una comprobación ejecutada; si falta una
  parte, indicar **PARTIAL** y el motivo.
- No inventar rutas, opciones, versiones ni resultados de comandos.
- Mantener la jerarquía documental: `AGENTS.md` (reglas), `README.md` (entrada),
  `docs/architecture.md` (mapa técnico), `docs/inventory.md` (estado) y
  documentos específicos por componente.

## Seguridad y privacidad

- Nunca incluir secretos, tokens, claves, credenciales, sesiones, logs ni
  contenido de `service.json` o `auth.json`.
- Mostrar solo rutas, nombres, permisos y metadatos cuando se auditen archivos
  sensibles.
- Documentar comandos seguros y destructivos por separado; señalar riesgos,
  respaldos necesarios y autorización requerida.
- No documentar valores reales de credenciales revocadas ni reproducir
  hallazgos sensibles de la historia de Git.

## Formato

- Usar Markdown con encabezados jerárquicos, listas y bloques de código con
  lenguaje cuando corresponda.
- Enlaces relativos válidos entre documentos del repositorio.
- Comandos reproducibles desde `~/dotfiles`, con rutas entre comillas cuando
  contengan variables o espacios.
- Ejemplos de opciones con `--apply` y simulación por defecto cuando aplique.
- Mantener un glosario solo si aporta; no duplicar documentos completos.

## Lista de comprobación antes de cerrar

1. `grep` de términos heredados y enlaces Markdown rotos.
2. Revisar que las rutas citadas existan y que los comandos citados sean los
   vigentes.
3. Confirmar que el estado real coincide con `docs/inventory.md`.
4. Ejecutar `./scripts/test.sh` y `./scripts/verify.sh --repo` si el cambio
   toca documentación o scripts.
