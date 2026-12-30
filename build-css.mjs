import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const [, , imagePath, outPath = path.join(here, "capy-wallpaper.css")] = process.argv;

if (!imagePath) {
  console.error("Usage: node build-css.mjs <wallpaper-image> [output.css]");
  process.exit(1);
}

const MIME = {
  ".png": "image/png",
  ".webp": "image/webp",
  ".jpg": "image/jpeg",
  ".jpeg": "image/jpeg",
  ".gif": "image/gif",
  ".avif": "image/avif",
};

const ext = path.extname(imagePath).toLowerCase();
const mime = MIME[ext];
if (!mime) {
  console.error(`Unsupported image type: ${ext || "(none)"}`);
  process.exit(1);
}

const template = fs.readFileSync(path.join(here, "capy-wallpaper.template.css"), "utf8");
const dataUrl = `data:${mime};base64,${fs.readFileSync(imagePath).toString("base64")}`;
const css = template.replace("__WALLPAPER_DATA_URL__", dataUrl);

fs.writeFileSync(outPath, css);
console.log(`wrote ${outPath} (${(css.length / 1024).toFixed(0)} KB)`);
