const fs = require("fs");
const https = require("https");

const dir = "./screenshots";
if (!fs.existsSync(dir)) {
  fs.mkdirSync(dir);
}

const screenshots = [
  { url: "https://via.placeholder.com/540x720.png?text=Tela+1", path: `${dir}/tela1.png` },
  { url: "https://via.placeholder.com/1080x1920.png?text=Tela+2", path: `${dir}/tela2.png` }
];

screenshots.forEach(s => {
  https.get(s.url, res => {
    const file = fs.createWriteStream(s.path);
    res.pipe(file);
    console.log(`Gerado: ${s.path}`);
  });
});
