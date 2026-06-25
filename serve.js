/**
 * Local demo server — http://locasellercentral.amazon.co.uk:8080/home
 * Listens on all interfaces; works once hosts maps domain to 127.0.0.1
 */
const http = require("http");
const fs = require("fs");
const path = require("path");

const PORT = 8080;
const HOST = "locasellercentral.amazon.co.uk";
const ROOT = __dirname;

const MIME = {
  ".html": "text/html; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".js": "application/javascript; charset=utf-8",
  ".svg": "image/svg+xml",
  ".png": "image/png",
  ".jpg": "image/jpeg",
  ".jpeg": "image/jpeg",
  ".gif": "image/gif",
  ".ico": "image/x-icon",
  ".json": "application/json",
};

const server = http.createServer((req, res) => {
  let urlPath = (req.url || "/").split("?")[0];

  if (urlPath === "/" || urlPath === "/index.html") {
    res.writeHead(302, { Location: "/home" });
    res.end();
    return;
  }

  if (urlPath === "/home" || urlPath === "/home/") {
    urlPath = "/index.html";
  }

  const filePath = path.join(ROOT, urlPath.replace(/\//g, path.sep));

  if (!filePath.startsWith(ROOT) || !fs.existsSync(filePath) || fs.statSync(filePath).isDirectory()) {
    res.writeHead(404, { "Content-Type": "text/plain; charset=utf-8" });
    res.end("404 Not Found");
    console.log(`[404] ${req.headers.host}${req.url}`);
    return;
  }

  const ext = path.extname(filePath).toLowerCase();
  const type = MIME[ext] || "application/octet-stream";
  const data = fs.readFileSync(filePath);

  res.writeHead(200, { "Content-Type": type, "Content-Length": data.length });
  res.end(data);
  console.log(`[200] ${req.headers.host}${req.url}`);
});

server.listen(PORT, "0.0.0.0", () => {
  console.log(`Seller Central demo: http://${HOST}:${PORT}/home`);
  console.log(`Fallback:          http://localhost:${PORT}/home`);
  console.log("Press Ctrl+C to stop.");
});

server.on("error", (err) => {
  if (err.code === "EADDRINUSE") {
    console.error(`Port ${PORT} is already in use. Close the other server and retry.`);
  } else {
    console.error(err.message);
  }
  process.exit(1);
});
