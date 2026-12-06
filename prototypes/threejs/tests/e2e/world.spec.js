import { test, expect } from '@playwright/test';
import { mkdir } from 'node:fs/promises';

test('rebuilt tropical district starts, renders, and preserves gameplay foundations', async ({ page }) => {
  const pageErrors = [];
  const consoleErrors = [];
  page.on('pageerror', error => pageErrors.push(error.message));
  page.on('console', message => { if (message.type() === 'error') consoleErrors.push(message.text()); });

  await page.setViewportSize({ width: 844, height: 390 });
  await page.goto('http://127.0.0.1:5173/GOOD-AND-EVIL/');

  const canvas = page.locator('#world canvas');
  await expect(canvas).toBeVisible();
  await expect(page.locator('.orientation-prompt')).toBeHidden();
  await expect(page.locator('html')).toHaveAttribute('data-character-state', 'ready', { timeout: 15_000 });
  await expect(page.locator('html')).toHaveAttribute('data-character-asset', 'casual-man');
  await expect(page.locator('html')).toHaveAttribute('data-city-assets-state', 'ready', { timeout: 90_000 });
  await expect(page.locator('html')).toHaveAttribute('data-hdri-state', 'ready');
  await expect(page.locator('html')).toHaveAttribute('data-street-lamp-state', 'ready');
  await expect(page.locator('html')).toHaveAttribute('data-facade-state', 'ready');
  await expect(page.locator('#status'), `Browser page errors: ${JSON.stringify(pageErrors)}; console errors: ${JSON.stringify(consoleErrors)}`).toContainText('LIVE', { timeout: 12_000 });
  await mkdir('test-results', { recursive: true });
  await page.screenshot({ path: 'test-results/first-living-district.png' });
  const initialCamera = await page.evaluate(() => window.__cameraDiagnostics());
  const spawnRotation = await page.evaluate(() => window.__gameDebug.playerRotation());
  expect(Math.abs(Math.abs(spawnRotation) - Math.PI)).toBeLessThan(0.02);
  expect(initialCamera.distance).toBeGreaterThanOrEqual(4.1);
  expect(initialCamera.distance).toBeLessThanOrEqual(4.4);
  const canvasBounds = await canvas.boundingBox();
  expect(canvasBounds).not.toBeNull();
  await page.mouse.move(canvasBounds.x + canvasBounds.width / 2, canvasBounds.y + canvasBounds.height / 2);
  await page.mouse.wheel(0, 240);
  await expect.poll(async () => page.evaluate(() => window.__cameraDiagnostics().target)).toBeGreaterThan(initialCamera.target);
  const collisionDiagnostics = await page.evaluate(() => window.__worldCollisionDiagnostics());
  expect(collisionDiagnostics).toMatchObject({ obstacleCount: 30, houses: 8, trees: 22, playerRadius: 0.38, groundAligned: true });
  // Walk directly toward a loaded house: the player must stop at its collision boundary.
  await page.evaluate(() => window.__gameDebug.movePlayerTo(-20, -14));
  await page.keyboard.down('w');
  await page.waitForTimeout(2600);
  await page.keyboard.up('w');
  const blockedPosition = await page.evaluate(() => window.__gameDebug.playerPosition());
  expect(blockedPosition.z).toBeGreaterThan(-16.2);
  expect(blockedPosition.z).toBeLessThan(-14.02);
  const worldDiagnostics = await page.evaluate(() => window.__worldDiagnostics);
  expect(worldDiagnostics).toMatchObject({
    terrainSegments: 1,
    grassTufts: 0,
    surfaceMaps: 3,
    sceneVersion: 'living-district-rigged-character-08',
    licensedModels: 2,
    pbrMaterials: 7,
    hdri: true,
    streetLights: 14,
    transitStops: 2,
    benches: 2,
    parkedVehicles: 6,
    ambientPedestrians: 4,
    shadeTrees: 4,
    drainGrates: 18,
    serviceCabinets: 10,
    bollards: 36
  });
  const dimensions = await canvas.evaluate(node => ({
    width: node.width,
    height: node.height,
    cssWidth: node.getBoundingClientRect().width,
    cssHeight: node.getBoundingClientRect().height
  }));
  expect(dimensions.width).toBeGreaterThan(0);
  expect(dimensions.height).toBeGreaterThan(0);
  expect(dimensions.cssWidth).toBeGreaterThan(0);
  expect(dimensions.cssHeight).toBeGreaterThan(0);
  expect(pageErrors).toEqual([]);
});

test('portrait touch devices receive the landscape instruction', async ({ browser }) => {
  const context = await browser.newContext({
    viewport: { width: 390, height: 844 },
    isMobile: true,
    hasTouch: true
  });
  const page = await context.newPage();
  const pageErrors = [];
  page.on('pageerror', error => pageErrors.push(error.message));

  await page.goto('http://127.0.0.1:5173/GOOD-AND-EVIL/');
  await expect(page.locator('.orientation-prompt')).toBeVisible();
  await expect(page.locator('.orientation-prompt')).toContainText('ROTATE YOUR DEVICE');
  await expect(page.locator('#world canvas')).toBeVisible();
  expect(pageErrors).toEqual([]);

  await context.close();
});