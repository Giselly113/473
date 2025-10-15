import sharp from "sharp";
import fs from "fs";

const baseImage = "Design_sem_nome-removebg-preview.png"; // sua imagem base
const sizes = [72, 96, 128, 144, 152, 192, 384, 512];

if (!fs.existsSync("images")) fs.mkdirSync("images");

sizes.forEach((size) => {
  sharp(baseImage)
    .resize(size, size)
    .toFile(`images/icon-${size}x${size}.png`)
    .then(() => console.log(`✅ Criado: icon-${size}x${size}.png`))
    .catch((err) => console.error(err));
});

// Cria um ícone "maskable" (para Android)
sharp(baseImage)
  .resize(512, 512)
  .extend({
    top: 50,
    bottom: 50,
    left: 50,
    right: 50,
    background: { r: 255, g: 255, b: 255, alpha: 0 }
  })
  .toFile("images/icon-maskable-512x512.png")
  .then(() => console.log("✅ Criado: icon-maskable-512x512.png"));
