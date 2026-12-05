import * as THREE from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { PMREMGenerator } from 'three';
import './style.css';

const mount = document.querySelector('#world');
const status = document.querySelector('#status');
const hint = document.querySelector('#hint');
const scene = new THREE.Scene();
scene.background = null;
scene.fog = new THREE.Fog(0xaab8ad, 92, 230);

const camera = new THREE.PerspectiveCamera(56, innerWidth / innerHeight, 0.1, 320);
const renderer = new THREE.WebGLRenderer({ antialias: true, powerPreference: 'high-performance' });
renderer.setPixelRatio(Math.min(devicePixelRatio, 1.35));
renderer.setSize(innerWidth, innerHeight);
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.outputColorSpace = THREE.SRGBColorSpace;
renderer.toneMapping = THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure = 1.02;
mount.appendChild(renderer.domElement);

// Build a compact daylight reflection environment for physically based materials.
// The sky dome remains the visible background; this PMREM supplies soft, coherent
// reflections to glass, painted surfaces and other glTF/PBR materials without
// downloading a large HDR file.
function createDaylightEnvironment() {
  const canvas = document.createElement('canvas');
  canvas.width = 1024;
  canvas.height = 512;
  const context = canvas.getContext('2d');
  const sky = context.createLinearGradient(0, 0, 0, 512);
  sky.addColorStop(0, '#547b9a');
  sky.addColorStop(0.42, '#a8b9bb');
  sky.addColorStop(0.68, '#e1cdb0');
  sky.addColorStop(1, '#7c8275');
  context.fillStyle = sky;
  context.fillRect(0, 0, 1024, 512);

  // Broad, soft solar glow and a restrained bright core create natural specular cues.
  const sunGlow = context.createRadialGradient(690, 190, 3, 690, 190, 150);
  sunGlow.addColorStop(0, 'rgba(255,245,220,0.95)');
  sunGlow.addColorStop(0.12, 'rgba(255,231,190,0.48)');
  sunGlow.addColorStop(0.42, 'rgba(255,220,175,0.12)');
  sunGlow.addColorStop(1, 'rgba(255,220,175,0)');
  context.fillStyle = sunGlow;
  context.fillRect(520, 20, 340, 340);

  const environmentSource = new THREE.CanvasTexture(canvas);
  environmentSource.mapping = THREE.EquirectangularReflectionMapping;
  environmentSource.colorSpace = THREE.SRGBColorSpace;
  environmentSource.needsUpdate = true;
  const pmrem = new PMREMGenerator(renderer);
  pmrem.compileEquirectangularShader();
  const environment = pmrem.fromEquirectangular(environmentSource).texture;
  environmentSource.dispose();
  pmrem.dispose();
  scene.environment = environment;
  scene.environmentIntensity = 0.62;
}
createDaylightEnvironment();

// A procedural sky gives the scene a readable horizon and soft daylight gradient
// without downloading a large HDR environment map.
const skyMaterial = new THREE.ShaderMaterial({
  side: THREE.BackSide,
  depthWrite: false,
  uniforms: {
    uTop: { value: new THREE.Color(0x587d9a) },
    uHorizon: { value: new THREE.Color(0xd9c9ad) },
    uSunDirection: { value: new THREE.Vector3(-0.48, 0.42, 0.76).normalize() },
    uSunColor: { value: new THREE.Color(0xffdfb0) }
  },
  vertexShader: `
    varying vec3 vWorldDirection;
    void main() {
      vec4 worldPosition = modelMatrix * vec4(position, 1.0);
      vWorldDirection = normalize(worldPosition.xyz - cameraPosition);
      gl_Position = projectionMatrix * viewMatrix * worldPosition;
    }
  `,
  fragmentShader: `
    uniform vec3 uTop;
    uniform vec3 uHorizon;
    uniform vec3 uSunDirection;
    uniform vec3 uSunColor;
    varying vec3 vWorldDirection;
    void main() {
      vec3 direction = normalize(vWorldDirection);
      float height = clamp(direction.y * 0.5 + 0.5, 0.0, 1.0);
      float gradient = smoothstep(0.12, 0.88, height);
      vec3 sky = mix(uHorizon, uTop, gradient);
      float sun = pow(max(dot(direction, normalize(uSunDirection)), 0.0), 190.0);
      float glow = pow(max(dot(direction, normalize(uSunDirection)), 0.0), 12.0);
      sky += uSunColor * (sun * 0.72 + glow * 0.075);
      float haze = pow(1.0 - max(direction.y, 0.0), 3.2);
      sky = mix(sky, uHorizon, haze * 0.22);
      gl_FragColor = vec4(sky, 1.0);
    }
  `
});
const skyDome = new THREE.Mesh(new THREE.SphereGeometry(270, 32, 20), skyMaterial);
skyDome.frustumCulled = false;
skyDome.renderOrder = -10;
scene.add(skyDome);

scene.add(new THREE.HemisphereLight(0xf0f4ee, 0x65705d, 1.65));
const sun = new THREE.DirectionalLight(0xffe7c8, 2.8);
sun.position.set(-32, 48, 22);
sun.castShadow = true;
sun.shadow.mapSize.set(2048, 2048);
sun.shadow.bias = -0.00012;
sun.shadow.camera.left = -52; sun.shadow.camera.right = 52;
sun.shadow.camera.top = 52; sun.shadow.camera.bottom = -52;
sun.shadow.normalBias = 0.035;
scene.add(sun);

const mat = (color, roughness = 0.88, extra = {}) => new THREE.MeshStandardMaterial({ color, roughness, ...extra });
const groundMat = new THREE.MeshStandardMaterial({ color: 0xffffff, roughness: 1, vertexColors: true });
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

// Lightweight procedural surface maps add scale and material variation without
// shipping large texture packs or increasing network requests.
function makeSurfaceMap(base, repeatX, repeatY, seed = 1, speckles = 5200) {
  const canvas = document.createElement('canvas');
  canvas.width = 256;
  canvas.height = 256;
  const context = canvas.getContext('2d');
  context.fillStyle = base;
  context.fillRect(0, 0, 256, 256);
  let state = seed >>> 0;
  const random = () => {
    state = (state * 1664525 + 1013904223) >>> 0;
    return state / 4294967296;
  };
  for (let i = 0; i < speckles; i++) {
    const light = random() > .52;
    const alpha = .035 + random() * .12;
    context.fillStyle = light
      ? `rgba(255,255,255,${alpha})`
      : `rgba(12,15,14,${alpha})`;
    const size = random() > .94 ? 2 : 1;
    context.fillRect(random() * 256, random() * 256, size, size);
  }
  const texture = new THREE.CanvasTexture(canvas);
  texture.wrapS = THREE.RepeatWrapping;
  texture.wrapT = THREE.RepeatWrapping;
  texture.repeat.set(repeatX, repeatY);
  texture.colorSpace = THREE.SRGBColorSpace;
  texture.anisotropy = Math.min(renderer.capabilities.getMaxAnisotropy(), 4);
  return texture;
}
roadMat.map = makeSurfaceMap('#626a68', 7, 42, 711, 6800);
pathMat.map = makeSurfaceMap('#c2bba9', 5, 34, 419, 4200);
curbMat.map = makeSurfaceMap('#b8b3a5', 3, 28, 223, 2600);
// A map is multiplied by the material colour; white preserves the authored surface tones.
roadMat.color.setHex(0xffffff);
pathMat.color.setHex(0xffffff);
curbMat.color.setHex(0xffffff);
roadMat.needsUpdate = true;
pathMat.needsUpdate = true;
curbMat.needsUpdate = true;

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

// Rolling, vertex-painted terrain replaces the single flat green slab.
// The height variation is deliberately subtle so the district stays walkable.
const terrainGeometry = new THREE.PlaneGeometry(220, 220, 100, 100);
terrainGeometry.rotateX(-Math.PI / 2);
const terrainPositions = terrainGeometry.attributes.position;
const terrainColors = [];
for (let i = 0; i < terrainPositions.count; i++) {
  const x = terrainPositions.getX(i);
  const z = terrainPositions.getZ(i);
  const broad = Math.sin(x * 0.055) * Math.cos(z * 0.047) * 0.045;
  const detail = Math.sin(x * 0.19 + z * 0.11) * 0.012;
  terrainPositions.setY(i, broad + detail);
  const variation = (Math.sin(x * 0.21) * Math.cos(z * 0.17) + 1) * 0.5;
  const color = new THREE.Color().setRGB(
    0.34 + variation * 0.055,
    0.40 + variation * 0.075,
    0.29 + variation * 0.045
  );
  terrainColors.push(color.r, color.g, color.b);
}
terrainGeometry.setAttribute('color', new THREE.Float32BufferAttribute(terrainColors, 3));
terrainGeometry.computeVertexNormals();
const terrain = new THREE.Mesh(terrainGeometry, groundMat);
terrain.receiveShadow = true;
terrain.frustumCulled = false;
scene.add(terrain);

// A proper crossroad, broad pedestrian pavements, raised kerbs and road markings.
box(8.6, .10, 112, roadMat, 0, .025, 0, false);
box(112, .10, 8.6, roadMat, 0, .025, 0, false);
box(2.8, .14, 112, pathMat, -5.7, .015, 0, false);
box(2.8, .14, 112, pathMat, 5.7, .015, 0, false);
box(112, .14, 2.8, pathMat, 0, .015, -5.7, false);
box(112, .14, 2.8, pathMat, 0, .015, 5.7, false);
for (const x of [-4.42, 4.42]) box(.22, .16, 112, curbMat, x, .12, 0, false);
for (const z of [-4.42, 4.42]) box(112, .16, .22, curbMat, 0, .12, z, false);

// Broken centre lines and pedestrian crossing bars make the street scale legible.
const roadMark = mat(0xd6d1bd, .92);
for (let i = -5; i <= 5; i++) {
  box(.105, .014, 2.2, roadMark, 0, .087, i * 9, false);
  box(2.2, .014, .105, roadMark, i * 9, .087, 0, false);
}
for (const side of [-1, 1]) {
  for (let i = 0; i < 6; i++) {
    box(.62, .014, .16, roadMark, -3.3 + i * 1.32, .09, side * 3.15, false);
    box(.16, .014, .62, roadMark, side * 3.15, .09, -3.3 + i * 1.32, false);
  }
}

// Distant low garden berms and planted edges soften the hard boundary of the block.
const vergeMat = mat(0x52684c);
for (const [x,z,w,d] of [[-55,-55,34,2.2],[55,-55,34,2.2],[-55,55,34,2.2],[55,55,34,2.2]]) {
  box(w, .32, d, vergeMat, x, .015, z, false);
}

// Wind-swept grass tufts add texture to lawn areas without thousands of draw calls.
const grassGeometry = new THREE.ConeGeometry(.075, .42, 3);
grassGeometry.translate(0, .21, 0);
const grassInstances = new THREE.InstancedMesh(grassGeometry, mat(0x718b5d), 1050);
const grassDummy = new THREE.Object3D();
let grassIndex = 0;
let grassSeed = 941;
const randomGrass = () => {
  grassSeed = (grassSeed * 1664525 + 1013904223) >>> 0;
  return grassSeed / 4294967296;
};
while (grassIndex < 1050) {
  const x = (randomGrass() - .5) * 104;
  const z = (randomGrass() - .5) * 104;
  const inRoadOrPavement = (Math.abs(x) < 7.2 || Math.abs(z) < 7.2);
  const nearHouse = Math.abs(x) > 13 && Math.abs(x) < 29 && Math.abs(z) > 14 && Math.abs(z) < 50;
  if (inRoadOrPavement || nearHouse) continue;
  grassDummy.position.set(x, .02, z);
  grassDummy.rotation.y = randomGrass() * Math.PI;
  const scale = .55 + randomGrass() * .9;
  grassDummy.scale.set(scale, scale, scale);
  grassDummy.updateMatrix();
  grassInstances.setMatrixAt(grassIndex++, grassDummy.matrix);
}
grassInstances.instanceMatrix.needsUpdate = true;
grassInstances.receiveShadow = true;
scene.add(grassInstances);

window.__worldDiagnostics = {
  terrainSegments: 100,
  grassTufts: grassIndex,
  roadMarkings: 34,
  surfaceMaps: 3,
  sceneVersion: 'district-art-direction-02',
  cameraZoom: 'pinch-and-wheel'
};

// Real, licensed Kenney neighbourhood assets replace the earlier primitive houses and trees.
const cityAssetLoader = new GLTFLoader();
const cityAssetCache = new Map();
const cityAssetState = { loaded: 0, failed: 0, expected: 30 };
const worldObstacles = [];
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
    // Register solid world geometry only after its matching visual asset loads.
    // Houses use a conservative footprint; trees use their trunk collision radius.
    worldObstacles.push({
      x, z,
      radius: name.startsWith('house_') ? 5.65 : (name === 'tree_large' ? 0.82 : 0.68),
      type: name.startsWith('house_') ? 'house' : 'tree'
    });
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
// A varied outer tree line gives the district a natural horizon rather than an abrupt map edge.
[
  [-61,-48,'tree_large'],[-48,-64,'tree_small'],[-22,-67,'tree_large'],
  [18,-66,'tree_small'],[48,-63,'tree_large'],[64,-42,'tree_small'],
  [-65,18,'tree_small'],[-62,48,'tree_large'],[-42,66,'tree_small'],
  [-12,68,'tree_large'],[22,67,'tree_small'],[51,62,'tree_large']
].forEach(([x,z,name], index) =>
  addCityAsset(name, x, z, name === 'tree_large' ? 5.8 : 4.1, (index % 3) * .38, name === 'tree_large' ? treeLargePalette : treeSmallPalette, 'height')
);

// Small authored garden details connect each house to the street and reduce the showroom effect.
const hedgeMat = mat(0x405b40);
const flowerBedMat = mat(0x665e49);
const drivewayMat = mat(0xaaa99a);
const fenceMat = mat(0xddd4c1);
for (const sideX of [-1, 1]) {
  for (const sideZ of [-1, 1]) {
    const hx = sideX * 20;
    const hz = sideZ * 22;
    // A short driveway, front walk and planting beds are placed outside each home footprint.
    box(6.0, .055, 3.4, drivewayMat, hx - sideX * 9.5, .025, hz, false);
    box(1.15, .045, 5.4, pathMat, hx - sideX * 4.8, .025, hz + sideZ * 3.2, false);
    box(5.2, .16, .72, flowerBedMat, hx, .03, hz + sideZ * 8.3, false);
    box(4.8, .48, .48, hedgeMat, hx - sideX * 5.4, .02, hz + sideZ * 5.7);
    box(4.8, .48, .48, hedgeMat, hx + sideX * 5.4, .02, hz + sideZ * 5.7);
    // Low fence sections frame the private garden without enclosing the player.
    for (let post = -2; post <= 2; post++) {
      box(.12, .72, .12, fenceMat, hx + post * 1.45, .02, hz + sideZ * 9.1, false);
    }
    box(6.0, .12, .10, fenceMat, hx, .38, hz + sideZ * 9.1, false);
  }
}

// Distant layered tree silhouettes create depth beyond the playable block.
const distantTreeMat = mat(0x526c55);
const distantTreeTop = mat(0x657b5b);
for (let i = 0; i < 28; i++) {
  const angle = (i / 28) * Math.PI * 2;
  const radius = 84 + (i % 4) * 4;
  const x = Math.cos(angle) * radius;
  const z = Math.sin(angle) * radius;
  const trunk = new THREE.Mesh(new THREE.CylinderGeometry(.22, .34, 3.2, 6), trunkMat);
  trunk.position.set(x, 1.6, z);
  scene.add(trunk);
  const crown = new THREE.Mesh(new THREE.IcosahedronGeometry(2.2 + (i % 3) * .45, 1), distantTreeTop);
  crown.position.set(x, 4.0, z);
  crown.scale.set(1, 1.35, 1);
  crown.castShadow = true;
  scene.add(crown);
}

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
    // Align the imported character's actual lowest mesh point with the ground plane.
    model.updateMatrixWorld(true);
    const characterBounds = new THREE.Box3().setFromObject(model);
    model.position.y -= characterBounds.min.y;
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
let yaw = 0, pitch = .16, dragging = false, lastX = 0, lastY = 0;
let moveX = 0, moveZ = 0, running = false;
const cameraZoom = { distance: 4.25, target: 4.25, min: 1.9, max: 9.5 };
const cameraPointers = new Map();
let pinchStartDistance = 0;
const pointerGap = (a, b) => Math.hypot(a.x - b.x, a.y - b.y);
function setCameraZoom(distance) {
  cameraZoom.target = THREE.MathUtils.clamp(distance, cameraZoom.min, cameraZoom.max);
}
window.__cameraDiagnostics = () => ({
  distance: cameraZoom.distance,
  target: cameraZoom.target,
  min: cameraZoom.min,
  max: cameraZoom.max
});
window.__worldCollisionDiagnostics = () => ({
  obstacleCount: worldObstacles.length,
  houses: worldObstacles.filter(item => item.type === 'house').length,
  trees: worldObstacles.filter(item => item.type === 'tree').length,
  playerRadius: 0.38,
  groundAligned: characterReady
});
if (import.meta.env.DEV) {
  window.__gameDebug = {
    movePlayerTo(x, z) { player.position.set(x, 0, z); },
    playerPosition() { return { x: player.position.x, y: player.position.y, z: player.position.z }; }
  };
}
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
    cameraPointers.set(e.pointerId, { x: e.clientX, y: e.clientY });
    renderer.domElement.setPointerCapture(e.pointerId);
    if (cameraPointers.size === 1) {
      dragging = true; lastX = e.clientX; lastY = e.clientY;
    } else if (cameraPointers.size === 2) {
      const points = [...cameraPointers.values()];
      pinchStartDistance = pointerGap(points[0], points[1]);
      dragging = false;
    }
  }
});
renderer.domElement.addEventListener('pointermove', e => {
  if (!cameraPointers.has(e.pointerId)) return;
  cameraPointers.set(e.pointerId, { x: e.clientX, y: e.clientY });
  if (cameraPointers.size >= 2) {
    const points = [...cameraPointers.values()];
    const nextGap = pointerGap(points[0], points[1]);
    if (pinchStartDistance > 0) setCameraZoom(cameraZoom.target - (nextGap - pinchStartDistance) * .018);
    pinchStartDistance = nextGap;
    dragging = false;
    return;
  }
  if (!dragging) return;
  yaw -= (e.clientX - lastX) * .0045;
  pitch = THREE.MathUtils.clamp(pitch + (e.clientY - lastY) * .0028, -.12, .62);
  lastX = e.clientX; lastY = e.clientY;
});
function releaseCameraPointer(e) {
  cameraPointers.delete(e.pointerId);
  if (cameraPointers.size < 2) pinchStartDistance = 0;
  if (cameraPointers.size === 1) {
    const remaining = [...cameraPointers.values()][0];
    lastX = remaining.x; lastY = remaining.y;
    dragging = true;
  } else {
    dragging = false;
  }
}
renderer.domElement.addEventListener('pointerup', releaseCameraPointer);
renderer.domElement.addEventListener('pointercancel', releaseCameraPointer);
renderer.domElement.addEventListener('wheel', e => {
  e.preventDefault();
  setCameraZoom(cameraZoom.target + e.deltaY * .0045);
}, { passive: false });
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
  const proposedX = player.position.x + direction.x * dt * speed;
  const proposedZ = player.position.z + direction.z * dt * speed;
  // Resolve each axis independently so the player can slide along walls and trunks
  // instead of sticking on a diagonal approach.
  const playerRadius = 0.38;
  const isBlocked = (x, z) => worldObstacles.some(obstacle => {
    const dx = x - obstacle.x;
    const dz = z - obstacle.z;
    const minDistance = obstacle.radius + playerRadius;
    return dx * dx + dz * dz < minDistance * minDistance;
  });
  const nextX = THREE.MathUtils.clamp(proposedX, -49, 49);
  const nextZ = THREE.MathUtils.clamp(proposedZ, -49, 49);
  if (!isBlocked(nextX, player.position.z)) player.position.x = nextX;
  if (!isBlocked(player.position.x, nextZ)) player.position.z = nextZ;
  if (moving) {
    player.rotation.y = Math.atan2(direction.x, direction.z);
    walkTime += dt * (running ? 11 : 7);
  }
  playCharacterClip(moving ? (running ? 'Run' : 'Walk') : 'Idle');
  if (characterMixer) characterMixer.update(dt);
  player.position.y = moving ? Math.abs(Math.sin(walkTime * 2)) * .012 : 0;

  cameraTarget.set(player.position.x, player.position.y + 1.28, player.position.z);
  cameraZoom.distance += (cameraZoom.target - cameraZoom.distance) * (1 - Math.exp(-dt * 8));
  const distance = cameraZoom.distance;
  desiredCamera.set(
    cameraTarget.x + Math.sin(yaw) * Math.cos(pitch) * distance,
    cameraTarget.y + (Math.sin(pitch) + .16) * distance,
    cameraTarget.z + Math.cos(yaw) * Math.cos(pitch) * distance
  );
  camera.position.lerp(desiredCamera, 1 - Math.exp(-dt * 6.5));
  skyDome.position.copy(camera.position);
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
  renderer.setPixelRatio(Math.min(devicePixelRatio, 1.35));
  renderer.setSize(innerWidth, innerHeight);
});
