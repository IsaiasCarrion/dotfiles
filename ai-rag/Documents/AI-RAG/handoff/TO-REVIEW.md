# Revisión de promoción de conocimiento

Cola activa de revisión humana. Todavía no se enviaron documentos.

## Formato de entrada

Copia este bloque para cada candidato:

```markdown
### <Asunto breve>

- **Estado:** pendiente de revisión
- **Enviado:** YYYY-MM-DD
- **Enviado por:** <agente o humano>
- **Origen:** <ruta relativa a la sesión, investigación o borrador>
- **Motivo de revisión:** <por qué se requiere aprobación humana>
- **Evidencia:** <hechos verificados, comandos, resúmenes de salida>
- **Incertidumbres:** <qué no está verificado>
- **Destino propuesto:** <ruta relativa en el espacio de trabajo y ubicación en Obsidian si aplica>
- **Validación requerida:** <verificaciones humanas necesarias>
- **Decisión del revisor:** <pendiente | aprobado | rechazado> — <fecha y notas>
```

## Lista de verificación

- [ ] Las afirmaciones están verificadas o etiquetadas claramente como `VERIFIED`, `ASSUMED`, `PROPOSED`, `PENDING` u `OBSOLETE`.
- [ ] No hay credenciales ni secretos.
- [ ] Los enlaces y metadatos son correctos.
- [ ] No existe documentación permanente en conflicto.
- [ ] El destino en Obsidian está definido.
- [ ] Los cambios están listos para el control de versiones con Git.

## Reglas

- Los agentes pueden crear, completar y actualizar entradas en este archivo.
- Solo un humano puede escribir una decisión de aprobación o mover una entrada a `handoff/approved/`.
- Ver [handoff/README.md](README.md), [RULES.md](../RULES.md) y [AGENTS.md](../AGENTS.md).
