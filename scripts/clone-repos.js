const fs = require("fs");
const path = require("path");
const { execSync } = require("child_process");

const reposFile = path.join(__dirname, "../repos.json");
if (!fs.existsSync(reposFile)) {
  console.error("Error: repos.json not found!");
  process.exit(1);
}

const config = JSON.parse(fs.readFileSync(reposFile, "utf8"));
const appsDir = path.join(__dirname, "../apps");

if (!fs.existsSync(appsDir)) {
  fs.mkdirSync(appsDir, { recursive: true });
}

for (const repo of config.repos) {
  const repoDir = path.join(appsDir, repo.name);
  if (fs.existsSync(repoDir)) {
    console.log(`[Meta-Repo] App '${repo.name}' already exists at apps/${repo.name}. Skipping clone.`);
  } else {
    console.log(`[Meta-Repo] Cloning '${repo.name}' from ${repo.url}...`);
    try {
      execSync(`git clone ${repo.url} "${repoDir}"`, { stdio: "inherit" });
      console.log(`[Meta-Repo] Successfully cloned '${repo.name}'.`);
    } catch (err) {
      console.error(`[Meta-Repo] Failed to clone '${repo.name}':`, err.message);
    }
  }
}
