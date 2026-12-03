export default async function run(page, ui) {
  await page.waitForTimeout(6000);
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.focus());
  await page.keyboard.press('Enter');
  await page.waitForTimeout(1500);

  const shots = [];
  for (const [label, w, h] of [['wide', 1600, 900], ['narrow', 700, 900]]) {
    await page.setViewportSize({ width: w, height: h });
    await page.waitForTimeout(2500);
    const p = `C:\\Users\\stefa\\VSCode\\shufflemaster\\_tmp_probe_${label}.png`;
    await page.screenshot({ path: p });
    shots.push(p);
  }
  return shots;
}
