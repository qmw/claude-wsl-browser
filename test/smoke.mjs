// Starts the launcher the way Claude Code does and opens a page headless. Run: node test/smoke.mjs
import { spawn } from "node:child_process";
import { createInterface } from "node:readline";
import { fileURLToPath } from "node:url";

const launch = fileURLToPath(new URL("../plugins/wsl-browser/bin/launch.sh", import.meta.url));
const server = spawn("bash", [launch], {
  stdio: ["pipe", "pipe", "inherit"],
  env: { ...process.env, WSL_BROWSER_ISOLATED: "1", WSL_BROWSER_HEADLESS: process.env.HEADED ? "0" : "1" },
});
const fail = (why) => {
  console.error("FAILED:", why);
  server.kill();
  process.exit(1);
};
setTimeout(() => fail("timeout"), 120000).unref();
server.on("exit", (code) => fail(`server exited with ${code}`));

const waiting = new Map();
createInterface({ input: server.stdout }).on("line", (line) => {
  let m;
  try {
    m = JSON.parse(line);
  } catch {
    fail(`stdout is not MCP: ${line}`);
  }
  waiting.get(m.id)?.(m);
});
let id = 0;
const send = (msg) => server.stdin.write(JSON.stringify({ jsonrpc: "2.0", ...msg }) + "\n");
const request = (method, params) =>
  new Promise((resolve) => {
    waiting.set(++id, resolve);
    send({ id, method, params });
  });

await request("initialize", {
  protocolVersion: "2025-06-18",
  capabilities: {},
  clientInfo: { name: "smoke", version: "0" },
});
send({ method: "notifications/initialized" });
const { result } = await request("tools/call", {
  name: "browser_navigate",
  arguments: { url: "data:text/html,<title>hello wsl</title><h1>hi</h1>" },
});
const text = (result?.content ?? []).map((c) => c.text).join("\n");
if (result?.isError || !text.includes("hello wsl")) fail(text || "no result");
console.log("ok: the browser opened a page");
server.removeAllListeners("exit");
server.kill();
process.exit(0);
