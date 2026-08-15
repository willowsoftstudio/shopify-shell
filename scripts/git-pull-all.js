const fs = require("fs");
const path = require("path");
const { execSync } = require("child_process");

const appsDir = path.join(__dirname, "../apps");
if (!fs.existsSync(appsDir)) process.exit(0);

const dirs = fs.readdirSync(appsDir);
for (const dir of dirs) {
  const fullPath = path.join(appsDir, dir);
  if (fs.statSync(fullPath).isDirectory() && fs.existsSync(path.join(fullPath, ".git"))) {
    console.log(`[Meta-Repo] Pulling latest changes in apps/${dir}...`);
    try {
      execSync("git pull", { cwd: fullPath, stdio: "inherit" });
    } catch (err) {
      console.error(`[Meta-Repo] Failed to pull in apps/${dir}:`, err.message);
    }
  }
}
