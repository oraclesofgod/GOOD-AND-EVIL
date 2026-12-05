import * as THREE from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import './style.css';

const mount = document.querySelector('#world');
const status = document.querySelector('#status');
const hint = document.querySelector('#hint');
const scene = new THREE.Scene();
scene.background = new THREE.Color(0x9eb9b8);
scene.fog = new THREE.Fog(0x9eb9b8, 68, 175);

const camera = new THREE.PerspectiveCamera(56, innerWidth / innerHeight, 0.1, 220);
const renderer = new THREE.WebGLRenderer({ antialias: true, powerPreference: 'high-performance' });
renderer.setPixelRatio(Math.min(devicePixelRatio, 1.5));
renderer.setSize(innerWidth, innerHeight);
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.outputColorSpace = THREE.SRGBColorSpace;
renderer.toneMapping = THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure = 1.08;
mount.appendChild(renderer.domElement);

scene.add(new THREE.HemisphereLight(0xe7f2ed, 0x596451, 2.05));
const sun = new THREE.DirectionalLight(0xffe3bb, 2.45);
sun.position.set(-32, 48, 22);
sun.castShadow = true;
sun.shadow.mapSize.set(2048, 2048);
sun.shadow.camera.left = -52; sun.shadow.camera.right = 52;
sun.shadow.camera.top = 52; sun.shadow.camera.bottom = -52;
sun.shadow.normalBias = 0.035;
scene.add(sun);

const mat = (color, roughness = 0.88, extra = {}) => new THREE.MeshStandardMaterial({ color, roughness, ...extra });
const groundMat = mat(0x71866b);
const grassMat = [0x71866b, 0x7d906f, 0x687e65].map(c => mat(c));
const roadMat = mat(0x3c4648);
const curbMat = mat(0xc2bda9);
const pathMat = mat(0xc9c1ad);
const wallMats = [0xc9b99f, 0xb9c4bb, 0xc8ad99, 0xd4cbbb].map(c => mat(c));
const roofMat = mat(0x514f4a);
const trimMat = mat(0xe1d9c8);
const glassMat = mat(0x344e55, 0.28, { metalness: 0.12 });
const doorMat = mat(0x654e3e);
const leafMat = [0x496a4d, 0x58764e, 0x667b50].map(c => mat(c));
const trunkMat = mat(0x69513b);
const metalMat = mat(0x424b4b, 0.5, { metalness: 0.42 });

function box(w, h, d, material, x, y, z, shadow = true) {
  const mesh = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), material);
  mesh.position.set(x, y + h / 2, z);
  mesh.castShadow = shadow;
  mesh.receiveShadow = true;
  scene.add(mesh);
  return mesh;
}
function sphere(radius, material, x, y, z, scale = 1, segments = 12) {
  const mesh = new THREE.Mesh(new THREE.SphereGeometry(radius, segments, Math.max(8, segments - 2)), material);
  mesh.position.set(x, y, z); mesh.scale.setScalar(scale);
  mesh.castShadow = true; mesh.receiveShadow = true; scene.add(mesh);
  return mesh;
}

// A small, legible neighbourhood block with streets, planted verges and four distinct homes.
box(190, .35, 190, groundMat, 0, -.36, 0, false);
box(13, .12, 112, roadMat, 0, 0, 0, false);
box(112, .12, 13, roadMat, 0, .01, 0, false);
box(15, .18, 112, pathMat, -14, 0, 0, false);
box(15, .18, 112, pathMat, 14, 0, 0, false);
box(112, .18, 14, pathMat, 0, 0, -14, false);
box(112, .18, 14, pathMat, 0, 0, 14, false);
for (const x of [-6.65, 6.65]) box(.18, .12, 112, curbMat, x, .12, 0, false);
for (const z of [-6.65, 6.65]) box(112, .12, .18, curbMat, 0, .12, z, false);
for (let i = -5; i <= 5; i++) {
  box(.12, .012, 2.4, mat(0xb6b6a6), 0, .125, i * 9, false);
  box(2.4, .012, .12, mat(0xb6b6a6), i * 9, .125, 0, false);
}

// Real, licensed Kenney neighbourhood assets replace the earlier primitive houses and trees.
const cityAssetLoader = new GLTFLoader();
const cityAssetCache = new Map();
const cityAssetState = { loaded: 0, failed: 0, expected: 18 };
document.documentElement.dataset.cityAssetsState = 'loading';

function getCityAsset(name) {
  if (!cityAssetCache.has(name)) {
    cityAssetCache.set(name, new Promise((resolve, reject) => {
      cityAssetLoader.load(
        `${import.meta.env.BASE_URL}assets/city/${name}.glb`,
        resolve,
        undefined,
        reject
      );
    }));
  }
  return cityAssetCache.get(name).then(gltf => gltf.scene.clone(true));
}

async function addCityAsset(name, x, z, targetSize, rotation = 0, palette = {}, fitAxis = 'width') {
  try {
    const model = await getCityAsset(name);
    model.updateMatrixWorld(true);
    const bounds = new THREE.Box3().setFromObject(model);
    const size = bounds.getSize(new THREE.Vector3());
    const center = bounds.getCenter(new THREE.Vector3());
    model.position.x -= center.x;
    model.position.y -= bounds.min.y;
    model.position.z -= center.z;
    model.traverse(object => {
      if (!object.isMesh) return;
      object.castShadow = true;
      object.receiveShadow = true;
      for (const material of (Array.isArray(object.material) ? object.material : [object.material])) {
        if (!material) continue;
        if (material.color && palette[material.name] !== undefined) {
          material.color.setHex(palette[material.name]);
        }
        if ('roughness' in material) material.roughness = 0.86;
        if ('metalness' in material) material.metalness = 0;
      }
    });
    const fitDimension = fitAxis === 'height' ? size.y : Math.max(size.x, size.z);
    const scale = targetSize / Math.max(fitDimension, 0.001);
    const root = new THREE.Group();
    root.position.set(x, 0, z);
    root.rotation.y = rotation;
    root.scale.setScalar(scale);
    root.add(model);
    scene.add(root);
    root.updateMatrixWorld(true);
    cityAssetState.loaded += 1;
    if (cityAssetState.loaded === cityAssetState.expected) {
      document.documentElement.dataset.cityAssetsState = 'ready';
    }
  } catch (error) {
    cityAssetState.failed += 1;
    document.documentElement.dataset.cityAssetsState = 'failed';
    console.error(`City asset failed to load: ${name}`, error);
  }
}

const housePalettes = [
  { _defaultMat: 0xd9d3c8, roof: 0x46515a, border: 0x858b8e, door: 0x584536, window: 0x8db5c3 },
  { _defaultMat: 0xd6c9b7, roof: 0x4b5158, border: 0x898d8b, door: 0x654a37, window: 0x91b8c6 },
  { _defaultMat: 0xcbd1d0, roof: 0x40515b, border: 0x7f888b, door: 0x4b4038, window: 0x8eafbd },
  { _defaultMat: 0xe0d7c9, roof: 0x56515a, border: 0x8a8d8b, door: 0x5b4434, window: 0x93b7c5 }
];
addCityAsset('house_type01', -20, -22, 14, 0, housePalettes[0]);
addCityAsset('house_type04', 20, -22, 14, 0, housePalettes[1]);
addCityAsset('house_type08', -20, 22, 14, Math.PI, housePalettes[2]);
addCityAsset('house_type12', 20, 22, 14, Math.PI, housePalettes[3]);
addCityAsset('house_type08', -20, -45, 14, 0, housePalettes[2]);
addCityAsset('house_type12', 20, -45, 14, 0, housePalettes[3]);
addCityAsset('house_type01', -20, 45, 14, Math.PI, housePalettes[0]);
addCityAsset('house_type04', 20, 45, 14, Math.PI, housePalettes[1]);

const treeLargePalette = { roof: 0x638b63, wood: 0x72543b };
const treeSmallPalette = { roof: 0x78966b, wood: 0x72543b };
[[-14,-16], [14,-16], [-14,16], [14,16], [-37,0], [37,0]].forEach(([x,z]) =>
  addCityAsset('tree_large', x, z, 5.2, 0, treeLargePalette, 'height')
);
[[-38,-40], [38,-40], [-38,40], [38,40]].forEach(([x,z]) =>
  addCityAsset('tree_small', x, z, 3.6, 0, treeSmallPalette, 'height')
);

// Streetlights and low garden walls help the district read as a lived-in place.
function streetlight(x, z) {
  const pole = new THREE.Mesh(new THREE.CylinderGeometry(.07, .1, 4.6, 8), metalMat);
  pole.position.set(x, 2.3, z); pole.castShadow = true; scene.add(pole);
  box(.75, .1, .22, metalMat, x + .25, 4.5, z, false);
  sphere(.16, mat(0xffe3a1, .25, { emissive: 0x6b4b20, emissiveIntensity: .3 }), x + .58, 4.48, z, 1, 10);
}
[[-8,-8], [8,-8], [-8,8], [8,8]].forEach(([x,z]) => streetlight(x,z));
// Rigged, animated player character. The GLB is a licensed Quaternius asset.
const player = new THREE.Group();
const characterPalette = {
  Shirt: 0x3d4b40,
  Pants: 0x25272a,
  Skin: 0xc49a7c,
  Hair: 0x2a2019,
  Socks: 0x1c1c1e,
  Eyes: 0x101010
};
let characterMixer = null;
let characterActions = {};
let activeCharacterClip = null;
let characterReady = false;
document.documentElement.dataset.characterState = 'loading';

function playCharacterClip(name) {
  const next = characterActions[name];
  if (!next || activeCharacterClip === name) return;
  next.reset().fadeIn(0.22).play();
  if (activeCharacterClip) characterActions[activeCharacterClip]?.fadeOut(0.22);
  activeCharacterClip = name;
}

const characterLoader = new GLTFLoader();
characterLoader.load(
  `${import.meta.env.BASE_URL}assets/player-man.glb`,
  gltf => {
    const model = gltf.scene;
    model.scale.setScalar(1.78 / 4.84);
    model.traverse(object => {
      if (!object.isMesh) return;
      object.castShadow = true;
      object.receiveShadow = true;
      object.frustumCulled = false;
      const materials = Array.isArray(object.material) ? object.material : [object.material];
      for (const material of materials) {
        if (!material || !material.color) continue;
        if (characterPalette[material.name] !== undefined) {
          material.color.setHex(characterPalette[material.name]);
        }
        material.roughness = 0.85;
        material.metalness = 0;
      }
    });
    player.add(model);
    characterMixer = new THREE.AnimationMixer(model);
    characterActions = Object.fromEntries(
      gltf.animations.map(clip => [clip.name, characterMixer.clipAction(clip)])
    );
    characterReady = true;
    document.documentElement.dataset.characterState = 'ready';
    playCharacterClip('Idle');
  },
  undefined,
  error => {
    console.error('Player character asset failed to load', error);
    document.documentElement.dataset.characterState = 'failed';
    status.textContent = 'CHARACTER ASSET FAILED';
  }
);

player.position.set(0, 0, 4);
scene.add(player);

// Input: left virtual stick moves, dragging the world looks around, run button toggles speed.
let yaw = 0, pitch = .18, dragging = false, lastX = 0, lastY = 0;
let moveX = 0, moveZ = 0, running = false;
const keys = new Set();
const stick = document.querySelector('#stick');
const knob = document.querySelector('#knob');
const runButton = document.querySelector('#run');
const actionButton = document.querySelector('#action');
let stickPointer = null;
const maxStick = 36;
stick.addEventListener('pointerdown', e => {
  stickPointer = e.pointerId; stick.setPointerCapture(e.pointerId); updateStick(e);
});
stick.addEventListener('pointermove', e => { if (e.pointerId === stickPointer) updateStick(e); });
function updateStick(e) {
  const r = stick.getBoundingClientRect();
  const dx = e.clientX - (r.left + r.width / 2), dy = e.clientY - (r.top + r.height / 2);
  const len = Math.hypot(dx,dy), scale = Math.min(1, maxStick / Math.max(1,len));
  const x = dx * scale, y = dy * scale;
  knob.style.transform = `translate(${x}px,${y}px)`;
  moveX = x / maxStick; moveZ = y / maxStick;
}
function releaseStick(e) {
  if (e.pointerId !== stickPointer) return;
  stickPointer = null; moveX = 0; moveZ = 0; knob.style.transform = 'translate(0,0)';
}
stick.addEventListener('pointerup', releaseStick);
stick.addEventListener('pointercancel', releaseStick);
runButton.addEventListener('pointerdown', e => { e.preventDefault(); running = true; runButton.classList.add('active'); });
for (const type of ['pointerup','pointercancel','pointerleave']) runButton.addEventListener(type, () => { running = false; runButton.classList.remove('active'); });
actionButton.addEventListener('click', () => {
  hint.textContent = 'Explore the district · A first encounter is coming soon';
  actionButton.classList.add('active');
  setTimeout(() => actionButton.classList.remove('active'), 220);
});
renderer.domElement.addEventListener('pointerdown', e => {
  if (e.pointerType === 'mouse' || e.clientX > innerWidth * .32) {
    dragging = true; lastX = e.clientX; lastY = e.clientY;
    renderer.domElement.setPointerCapture(e.pointerId);
  }
});
renderer.domElement.addEventListener('pointermove', e => {
  if (!dragging) return;
  yaw -= (e.clientX - lastX) * .0045;
  pitch = THREE.MathUtils.clamp(pitch + (e.clientY - lastY) * .0028, -.12, .62);
  lastX = e.clientX; lastY = e.clientY;
});
renderer.domElement.addEventListener('pointerup', () => dragging = false);
renderer.domElement.addEventListener('pointercancel', () => dragging = false);
addEventListener('keydown', e => { keys.add(e.key.toLowerCase()); if (e.key === 'Shift') running = true; });
addEventListener('keyup', e => { keys.delete(e.key.toLowerCase()); if (e.key === 'Shift') running = false; });

const clock = new THREE.Clock();
const cameraTarget = new THREE.Vector3();
const desiredCamera = new THREE.Vector3();
const up = new THREE.Vector3(0,1,0);
let frames = 0, sampleTime = 0, walkTime = 0;
function animate() {
  requestAnimationFrame(animate);
  const dt = Math.min(clock.getDelta(), .04);
  const forward = (keys.has('w') || keys.has('arrowup') ? 1 : 0) - (keys.has('s') || keys.has('arrowdown') ? 1 : 0) - moveZ;
  const sideways = (keys.has('d') || keys.has('arrowright') ? 1 : 0) - (keys.has('a') || keys.has('arrowleft') ? 1 : 0) + moveX;
  const input = new THREE.Vector2(sideways, forward);
  if (input.lengthSq() > 1) input.normalize();
  const moving = input.lengthSq() > .012;
  // Positive input.y means joystick pushed upward; the camera faces +Z at yaw 0, so forward is -Z.
  const direction = new THREE.Vector3(input.x, 0, -input.y).applyAxisAngle(up, yaw);
  const speed = running ? 4.4 : 2.0;
  player.position.addScaledVector(direction, dt * speed);
  player.position.x = THREE.MathUtils.clamp(player.position.x, -49, 49);
  player.position.z = THREE.MathUtils.clamp(player.position.z, -49, 49);
  if (moving) {
    player.rotation.y = Math.atan2(direction.x, direction.z);
    walkTime += dt * (running ? 11 : 7);
  }
  playCharacterClip(moving ? (running ? 'Run' : 'Walk') : 'Idle');
  if (characterMixer) characterMixer.update(dt);
  player.position.y = moving ? Math.abs(Math.sin(walkTime * 2)) * .012 : 0;

  cameraTarget.set(player.position.x, player.position.y + 1.42, player.position.z);
  const distance = 5.2;
  desiredCamera.set(
    cameraTarget.x + Math.sin(yaw) * Math.cos(pitch) * distance,
    cameraTarget.y + (Math.sin(pitch) + .22) * distance,
    cameraTarget.z + Math.cos(yaw) * Math.cos(pitch) * distance
  );
  camera.position.lerp(desiredCamera, 1 - Math.exp(-dt * 6.5));
  camera.lookAt(cameraTarget);
  renderer.render(scene, camera);
  frames++; sampleTime += dt;
  if (sampleTime > 1.2) {
    status.textContent = `LIVE · ${Math.round(frames / sampleTime)} FPS`;
    frames = 0; sampleTime = 0;
  }
}
animate();

addEventListener('resize', () => {
  camera.aspect = innerWidth / innerHeight;
  camera.updateProjectionMatrix();
  renderer.setPixelRatio(Math.min(devicePixelRatio, 1.5));
  renderer.setSize(innerWidth, innerHeight);
});
