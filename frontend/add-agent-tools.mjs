// Adds the agent tools to T3 Code and Pi. build.sh runs it the first time it installs them.
//
//   node frontend/add-agent-tools.mjs ~/.local/share/facelift/mcp/server.mjs
//
// It only ever adds a "facelift" entry: one that is there stays as it is, and so does a file it
// can't read.
import * as fs from "node:fs";
import * as os from "node:os";
import * as path from "node:path";

const server = path.resolve(process.argv[2]);
const say = (text) => console.log(`facelift: ${text}`);
const entry = { command: "node", args: [server] };

function add(name, folder, file, value) {
  if (!fs.existsSync(folder)) return;
  const shown = path.join(folder, file);
  try {
    // Written next to the real file, so a link to it stays a link.
    const exists = fs.existsSync(shown);
    const target = exists ? fs.realpathSync(shown) : shown;
    const config = exists ? JSON.parse(fs.readFileSync(target, "utf8")) : {};
    const isObject = (part) => typeof part === "object" && part !== null && !Array.isArray(part);
    if (!isObject(config) || !isObject(config.mcpServers ?? {})) throw new Error("unexpected content");
    if (config.mcpServers?.facelift) return say(`${name} already has the agent tools`);
    config.mcpServers = { ...config.mcpServers, facelift: value };
    const mode = exists ? fs.statSync(target).mode & 0o777 : 0o600;
    const next = `${target}.facelift-new`;
    fs.writeFileSync(next, `${JSON.stringify(config, null, 2)}\n`, { mode });
    fs.renameSync(next, target);
    say(`added the agent tools to ${name}, in ${shown}`);
  } catch (error) {
    say(`could not add the agent tools to ${name}, in ${shown}: ${error.message}`);
    say("add them yourself, see frontend/README.md");
  }
}

const home = os.homedir();
add("T3 Code", path.join(process.env.T3CODE_HOME || path.join(home, ".t3"), "userdata"), "settings.json", entry);
add("Pi", process.env.PI_CODING_AGENT_DIR || path.join(home, ".pi/agent"), "mcp.json", {
  ...entry,
  // Pi otherwise shows an agent one line about the server, and it reaches for the shell instead.
  toolExposure: { docker_containers: "direct", kubernetes_status: "direct" },
});
