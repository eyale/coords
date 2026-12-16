const path = require('path');
const { chromium } = require('playwright');

const source = path.resolve(__dirname, 'AppIcon.svg');
const output = path.resolve(__dirname, 'AppIcon-rgba.png');

(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1024, height: 1024 }, deviceScaleFactor: 1 });
  await page.goto(`file://${source}`);
  await page.screenshot({ path: output });
  await browser.close();
})();
