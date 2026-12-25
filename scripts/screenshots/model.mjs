// A fake OpenAI-compatible model that plays the same scripted conversation every
// time: read src/greet.ts, edit it, then reply with some Markdown.
// Usage: node model.mjs <state-dir>
// Writes <state-dir>/port when listening and <state-dir>/done after the last reply.
import fs from "node:fs"
import http from "node:http"

const state = process.argv[2]

const edit = {
  oldString: `export function greet(name: string) {
  return "Hello " + name`,
  newString: `export function greet(name: string, greeting = "Hello"): string {
  return \`\${greeting}, \${name}!\``,
}

const reply = `## Greeting updated

\`greet\` now takes an **optional** greeting and uses a *template string*:

\`\`\`ts
// Defaults to "Hello"
const LIMIT = 42
export function greet(name: string, greeting = "Hello"): string {
  return \`\${greeting}, \${name.slice(0, LIMIT)}!\`
}
\`\`\`

- Existing calls keep working
- See the [TypeScript handbook](https://www.typescriptlang.org/docs/)
`

function toolCall(tools, name, args) {
  const tool = tools.find((tool) => tool.name === name)
  if (!tool) throw new Error(`OpenCode did not offer the "${name}" tool`)
  // The path parameter's name has varied between OpenCode versions.
  const path = Object.keys(tool.parameters.properties).find((key) => /path/i.test(key))
  const call = { name, arguments: JSON.stringify({ [path]: "src/greet.ts", ...args }) }
  return { tool_calls: [{ index: 0, id: `call_${name}`, type: "function", function: call }] }
}

function respond(request) {
  const tools = (request.tools ?? []).map((tool) => tool.function)
  if (!tools.length) return { delta: { content: "Optional greeting" }, finish: "stop" } // session title
  const results = request.messages.filter((message) => message.role === "tool").length
  if (results === 0) return { delta: toolCall(tools, "read", {}), finish: "tool_calls" }
  if (results === 1) return { delta: toolCall(tools, "edit", edit), finish: "tool_calls" }
  return { delta: { content: reply }, finish: "stop", last: true }
}

const server = http.createServer(async (req, res) => {
  let body = ""
  for await (const data of req) body += data
  const { delta, finish, last } = respond(JSON.parse(body))
  const send = (delta, finish_reason = null) =>
    res.write(
      `data: ${JSON.stringify({
        id: "demo",
        object: "chat.completion.chunk",
        created: 1,
        model: "demo",
        choices: [{ index: 0, delta, finish_reason }],
      })}\n\n`,
    )
  res.writeHead(200, { "content-type": "text/event-stream" })
  send({ role: "assistant", ...delta })
  send({}, finish)
  res.end("data: [DONE]\n\n")
  if (last) fs.writeFileSync(`${state}/done`, "")
})

server.listen(0, "127.0.0.1", () => fs.writeFileSync(`${state}/port`, String(server.address().port)))
