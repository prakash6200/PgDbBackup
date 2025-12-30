const fs = require("fs");
const path = require("path");
const { exec } = require("child_process");

function runBackup(config, callback) {
  let script = fs.readFileSync("./backup-template.sh", "utf8");

  Object.keys(config).forEach(key => {
    const safeValue = config[key].toString().replace(/\\/g, '\\\\').replace(/"/g, '\\"');
    script = script.replace(new RegExp(`{{${key}}}`, "g"), safeValue);
  });

  const file = path.join(__dirname, "generated-backup.sh");
  fs.writeFileSync(file, script);
  exec(`chmod +x "${file}"`);

  exec(`bash "${file}"`, (err, stdout, stderr) => {
    if (err) return callback(err, stderr); // Pass stderr for better debugging
    callback(null, stdout);
  });
}

module.exports = runBackup;
