import express from "express";
import fetch from "node-fetch";

const app = express();
const PORT = 3000; // proxy จะรันที่ http://localhost:3000

// ✅ proxy endpoint
app.get("/proxy", async (req, res) => {
  const imageUrl = req.query.url;
  if (!imageUrl) {
    return res.status(400).send("Missing url parameter");
  }

  try {
    const response = await fetch(imageUrl);
    const contentType = response.headers.get("content-type");

    const buffer = await response.arrayBuffer();

    res.set("Access-Control-Allow-Origin", "*");
    res.set("Content-Type", contentType || "image/jpeg");
    res.send(Buffer.from(buffer));
  } catch (err) {
    console.error("❌ Proxy error:", err);
    res.status(500).send("Image fetch failed");
  }
});

app.listen(PORT, () => {
  console.log(`✅ Proxy server running at http://localhost:${PORT}`);
});
