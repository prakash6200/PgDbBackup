const express = require("express");
const fs = require("fs");
const parser = require("cron-parser");
const multer = require("multer");
const cron = require("node-cron");
const path = require("path");
const runBackup = require("./runBackup");

const app = express();
app.use(express.static("public"));

// PEM file storage path fix (ABSOLUTE path)
const storage = multer.diskStorage({
  destination: (req, file, cb) =>
    cb(null, path.join(__dirname, "uploads")),
  filename: (req, file, cb) =>
    cb(null, Date.now() + "-" + file.originalname)
});
const upload = multer({ storage });

let backupTasks = [];

// CREATE BACKUP JOB (with cron)
app.post("/create-backup", upload.single("PEM_FILE"), (req, res) => {
  if (!req.file) return res.status(400).json({ error: "PEM file is required" });

  // Fix permissions for SSH
  fs.chmodSync(req.file.path, "400");

  const config = {
    PEM_FILE: req.file.path,
    SERVER_USER: req.body.SERVER_USER,
    SERVER_IP: req.body.SERVER_IP,
    DB_HOST: req.body.DB_HOST,
    DB_USER: req.body.DB_USER,
    DB_PASSWORD: req.body.DB_PASSWORD,
    DB_NAME: req.body.DB_NAME,
    DB_PORT: req.body.DB_PORT,
    interval: req.body.interval,
    BACKUP_PATH: req.body.BACKUP_PATH || "./backups"
  };

  // First test backup run
  runBackup(config, (err, output) => {
    if (err) console.error("FIRST RUN FAILED:", err);
    else console.log("FIRST RUN SUCCESS:", config.DB_NAME);
  });

  // Auto Scheduled backup
  const job = cron.schedule(config.interval, () => {
    runBackup(config, (err, output) => {
      if (err) console.error("AUTO BACKUP FAILED:", err);
      else console.log("AUTO BACKUP SUCCESS:", config.DB_NAME);
    });
  });

  backupTasks.push({ config, job });
  return res.json({ status: "success", message: "Backup scheduled!", config });
});

// SHOW ACTIVE SERVICES
app.get("/services", (req, res) => {
  const services = backupTasks.map(b => {
    let nextRun = "N/A";
    try {
      const interval = parser.parseExpression(b.config.interval);
      nextRun = interval.next().toString();
    } catch (err) {
      nextRun = "Invalid cron expression";
    }

    return {
      ...b.config,
      nextRun
    };
  });

  res.json(services);
});

app.listen(3000, () => console.log("🚀 LIVE on: http://localhost:3000"));
