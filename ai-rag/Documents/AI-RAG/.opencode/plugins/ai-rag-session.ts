import { spawnSync } from "node:child_process"
import { existsSync, readFileSync } from "node:fs"
import { homedir } from "node:os"
import { join } from "node:path"

const DEFAULT_STATE = join(homedir(), ".local", "state", "ai-rag")
const CONTEXT_FILE = join(DEFAULT_STATE, "context.json")

type RuntimeContext = {
  stateDir: string
  project: string
}

function resolveContext(workspace: string): RuntimeContext {
  let stateDir = process.env.AI_RAG_STATE_DIR || DEFAULT_STATE
  let project = process.env.AI_RAG_PROJECT || "general"
  try {
    if (existsSync(CONTEXT_FILE)) {
      const ctx = JSON.parse(readFileSync(CONTEXT_FILE, "utf8"))
      if (ctx && ctx.workspace === workspace) {
        if (ctx.state_dir) stateDir = ctx.state_dir
        if (ctx.project) project = ctx.project
      }
    }
  } catch {
    // Fail open: el plugin nunca debe romper una sesión de OpenCode.
  }
  return { stateDir, project }
}

function runTracker(
  workspace: string,
  context: RuntimeContext,
  args: string[],
): string | null {
  const script = join(workspace, "scripts", "session-track.py")
  if (!existsSync(script)) return null
  try {
    const result = spawnSync("python3", [script, ...args, "--state-dir", context.stateDir], {
      cwd: workspace,
      encoding: "utf8",
      timeout: 2500,
      env: { ...process.env, AI_RAG_STATE_DIR: context.stateDir },
    })
    if (result.status !== 0) return null
    return (result.stdout || "").trim()
  } catch {
    return null
  }
}

function commandMayModify(command: string): boolean {
  return /(>>|>|\btouch\b|\brm\b|\bmv\b|\bcp\b|\bmkdir\b|\brmdir\b|\bln\b|\bchmod\b|\bchown\b|\btee\b|\bsed\s+-i\b|\btruncate\b|\bpatch\b|\bdd\b|\binstall\b|\bgit\s+(apply|add|commit|reset|checkout|restore|mv|rm)\b|\bnew-session\.py\b|\bnew-handoff\.py\b|\bsession-track\.py\b.*(--create|finalize))/.test(command)
}

function summarizeTool(event: any): { kind: string; summary: string; path?: string; command?: string; possibleChange?: boolean } | null {
  const tool = String(event.tool || "")
  const input = event.input || {}
  const status = String(event.status || "completed")
  if (["write", "edit", "apply_patch", "patch", "multiedit"].includes(tool)) {
    const path = input.path || input.filePath || input.file_path || input.file || ""
    const label = path ? `Archivo modificado: ${path}` : `Herramienta de modificación: ${tool}`
    return { kind: "file", summary: label, path: path || undefined }
  }
  if (["shell", "bash"].includes(tool)) {
    const command = String(input.command || input.cmd || "").replace(/\s+/g, " ").trim()
    if (!command) return null
    return {
      kind: "command",
      summary: `Comando (${status}): ${command.slice(0, 180)}`,
      command,
      possibleChange: commandMayModify(command),
    }
  }
  if (status === "error") {
    return { kind: "error", summary: `Herramienta ${tool} falló` }
  }
  return null
}

export default {
  id: "ai-rag-session-capture",
  async setup(ctx: any) {
    const workspace = String(ctx.location?.directory || process.cwd())
    const runtimeIds = new Map<string, string>()

    const ensureRuntime = (agentSessionId: string): { runtime: string; context: RuntimeContext } | null => {
      const context = resolveContext(workspace)
      const runtime = runTracker(workspace, context, [
        "start", "--root", workspace, "--workspace", workspace,
        "--agent", "opencode", "--agent-session-id", agentSessionId,
        "--project", context.project,
      ])
      if (!runtime) return null
      runtimeIds.set(agentSessionId, runtime)
      return { runtime, context }
    }

    const closeRuntime = (agentSessionId: string, command: string, extra: string[]) => {
      const existing = runtimeIds.get(agentSessionId)
      const context = resolveContext(workspace)
      const runtime = existing || ensureRuntime(agentSessionId)?.runtime
      if (!runtime) return
      runTracker(workspace, context, [command, "--runtime", runtime, ...extra])
      runtimeIds.delete(agentSessionId)
    }

    await ctx.tool.hook("execute.after", (event: any) => {
      try {
        const sessionId = String(event.sessionID || "")
        if (!sessionId) return
        const item = summarizeTool(event)
        if (!item) return
        const current = ensureRuntime(sessionId)
        if (!current) return
        const args = [
          "activity", "--runtime", current.runtime,
          "--kind", item.kind, "--summary", item.summary,
          "--tool", String(event.tool || "unknown"),
          "--status", String(event.status || "completed"),
        ]
        if (item.path) args.push("--path", item.path)
        if (item.command) args.push("--command", item.command)
        if (item.possibleChange) args.push("--possible-change")
        runTracker(workspace, current.context, args)
      } catch {
        // Fallo abierto: no interferir con la herramienta.
      }
    })

    const controller = new AbortController()
    void (async () => {
      try {
        for await (const event of ctx.event.subscribe({ signal: controller.signal })) {
          try {
            const type = String(event.type || "")
            const data = event.data || {}
            const sessionId = String(data.sessionID || "")
            if (!sessionId) continue
            if (type === "session.execution.started") {
              ensureRuntime(sessionId)
            } else if (type === "session.execution.succeeded") {
              closeRuntime(sessionId, "complete", ["--exit-code", "0"])
            } else if (type === "session.execution.interrupted") {
              closeRuntime(sessionId, "interrupt", ["--reason", "sesión interrumpida según evento de OpenCode"])
            } else if (type === "session.execution.failed") {
              closeRuntime(sessionId, "needs-review", ["--reason", "ejecución fallida según evento de OpenCode"])
            } else if (type === "session.error") {
              const err = data.error || {}
              const name = err.name || err._tag || "error"
              closeRuntime(sessionId, "needs-review", ["--reason", `error de sesión OpenCode: ${name}`])
            }
          } catch {
            // Ignorar fallos puntuales de captura.
          }
        }
      } catch {
        // Suscripción abortada al descargar el plugin.
      }
    })()
    return () => controller.abort()
  },
}
