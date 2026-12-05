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

function house(x, z, w, d, h, index) {
  const wall = wallMats[index % wallMats.length];
  box(w, h, d, wall, x, .18, z);
  // Clean roofline and a shallow parapet give each home a deliberate silhouette.
  box(w + .35, .22, d + .35, roofMat, x, h + .18, z);
  box(w + .12, .12, .16, trimMat, x, h - .08, z + d / 2 + .02);
  const frontZ = z + d / 2 + .035;
  const windowY = 2.55;
  for (const wx of [-w * .29, w * .29]) {
    box(w * .23, 1.55, .12, trimMat, x + wx, windowY - .12, frontZ, false);
    box(w * .19, 1.28, .06, glassMat, x + wx, windowY, frontZ + .07, false);
    box(.055, 1.28, .035, metalMat, x + wx, windowY, frontZ + .11, false);
    box(w * .19, .045, .04, metalMat, x + wx, windowY, frontZ + .12, false);
  }
  box(1.05, 2.25, .12, doorMat, x, .18, frontZ + .04, false);
  sphere(.055, mat(0xd4b16e, .35, { metalness: .4 }), x + .34, 1.25, frontZ + .12, 1, 10);
  box(w * .7, .18, 1.15, trimMat, x, .18, frontZ + .42, false);
  // A modest porch canopy.
  box(w * .52, .14, 1.15, roofMat, x, 2.65, frontZ + .55, true);
  for (const px of [-w * .22, w * .22]) box(.12, 2.35, .12, trimMat, x + px, .18, frontZ + .96, false);
  // Side windows add depth when the player walks past the building.
  for (const sz of [-d * .25, d * .25]) {
    box(.08, 1.2, 1.55, trimMat, x + w / 2 + .03, 2.7, z + sz, false);
    box(.05, .98, 1.3, glassMat, x + w / 2 + .08, 2.7, z + sz, false);
  }
}
house(-25, -25, 16, 15, 8, 0);
house(25, -25, 17, 14, 9, 1);
house(-25, 25, 15, 17, 7, 2);
house(25, 25, 18, 16, 8, 3);

function tree(x, z, scale = 1, variant = 0) {
  const trunk = new THREE.Mesh(new THREE.CylinderGeometry(.2 * scale, .32 * scale, 2.7 * scale, 8), trunkMat);
  trunk.position.set(x, 1.35 * scale, z); trunk.castShadow = true; scene.add(trunk);
  const crown = new THREE.Mesh(new THREE.IcosahedronGeometry(1.55 * scale, 1), leafMat[variant % leafMat.length]);
  crown.position.set(x, 3.35 * scale, z); crown.scale.set(1, 1.12, 1);
  crown.castShadow = true; crown.receiveShadow = true; scene.add(crown);
}
[[-15,-18], [15,-18], [-15,18], [15,18], [-36,0], [36,0], [0,-37], [0,37], [-38,-30], [38,30]].forEach(([x,z],i) => tree(x,z, i % 3 === 0 ? 1.12 : .92, i % 3));

// Streetlights and low garden walls help the district read as a lived-in place.
function streetlight(x, z) {
  const pole = new THREE.Mesh(new THREE.CylinderGeometry(.07, .1, 4.6, 8), metalMat);
  pole.position.set(x, 2.3, z); pole.castShadow = true; scene.add(pole);
  box(.75, .1, .22, metalMat, x + .25, 4.5, z, false);
  sphere(.16, mat(0xffe3a1, .25, { emissive: 0x6b4b20, emissiveIntensity: .3 }), x + .58, 4.48, z, 1, 10);
}
[[-8,-8], [8,-8], [-8,8], [8,8]].forEach(([x,z]) => streetlight(x,z));
for (const side of [-1,1]) {
  for (let i = 0; i < 7; i++) {
    const x = side * (19 + (i % 2) * 2);
    const z = -9 + i * 3;
    box(.32, .65, .32, curbMat, x, .18, z, false);
  }
}


/* Authored street dressing: the district gets human-scale details and visual landmarks. */
const woodMat = mat(0x765b43), warmMetal = mat(0x827b68, .55, {metalness:.32});
const planterMat = mat(0x9a8d75), flowerMats = [mat(0xd18d75),mat(0xe1c99a),mat(0xb77c91)];
function bench(x,z,rot=0) {
  const g=new THREE.Group(); g.position.set(x,.18,z); g.rotation.y=rot; scene.add(g);
  for(const y of [.48,.83]) {
    const seat=new THREE.Mesh(new THREE.BoxGeometry(1.75,.12,.42),woodMat); seat.position.y=y; seat.castShadow=true; g.add(seat);
  }
  for(const px of [-.68,.68]) {
    const leg=new THREE.Mesh(new THREE.BoxGeometry(.12,.58,.34),warmMetal); leg.position.set(px,.29,0); leg.castShadow=true; g.add(leg);
    const back=new THREE.Mesh(new THREE.BoxGeometry(.12,.68,.12),warmMetal); back.position.set(px,1.08,.14); g.add(back);
  }
  const backrest=new THREE.Mesh(new THREE.BoxGeometry(1.75,.12,.13),woodMat); backrest.position.set(0,1.25,.14); g.add(backrest);
}
function planter(x,z) {
  box(1.45,.48,1.05,planterMat,x,.18,z,false);
  for(let i=0;i<5;i++) {
    const px=x+(i-2)*.22, pz=z+((i%2)*.22-.11);
    const stem=new THREE.Mesh(new THREE.CylinderGeometry(.025,.035,.48,5),leafMat[1]); stem.position.set(px,.9,pz); scene.add(stem);
    const bloom=new THREE.Mesh(new THREE.SphereGeometry(.13,8,7),flowerMats[i%flowerMats.length]); bloom.position.set(px,1.17,pz); scene.add(bloom);
  }
}
function car(x,z,color,rot=0) {
  const g=new THREE.Group(); g.position.set(x,.18,z); g.rotation.y=rot; scene.add(g);
  const bodyMat=mat(color,.48,{metalness:.18});
  const body=new THREE.Mesh(new THREE.BoxGeometry(2.05,.62,4.05),bodyMat); body.position.y=.62; body.castShadow=true; g.add(body);
  const cabin=new THREE.Mesh(new THREE.BoxGeometry(1.72,.72,2.12),glassMat); cabin.position.set(0,1.25,-.12); cabin.castShadow=true; g.add(cabin);
  const roof=new THREE.Mesh(new THREE.BoxGeometry(1.78,.12,2.18),bodyMat); roof.position.set(0,1.64,-.12); g.add(roof);
  for(const side of [-1,1]) for(const zz of [-1.32,1.32]) {
    const wheel=new THREE.Mesh(new THREE.CylinderGeometry(.34,.34,.18,12),mat(0x202526,.85)); wheel.rotation.z=Math.PI/2; wheel.position.set(side*1.02,.38,zz); g.add(wheel);
  }
  for(const side of [-1,1]) {
    const lamp=new THREE.Mesh(new THREE.BoxGeometry(.28,.16,.06),mat(0xf2dca9,.3,{emissive:0x5b4820,emissiveIntensity:.18}));
    lamp.position.set(side*.68,.7,2.05); g.add(lamp);
  }
}
bench(-18,-8,.18); bench(18,8,Math.PI+.18);
planter(-18,-10); planter(18,10);
car(-25,-11,0x596b70,.12); car(25,11,0x8d6650,Math.PI+.12);
for (const x of [-33,33]) {
  // Low boundary walls and repeated posts create a more believable property edge.
  box(7,.65,.28,curbMat,x,.18,-30,false);
  for(let i=-3;i<=3;i++) box(.16,1.35,.16,trimMat,x+i*1.05,.18,-30,false);
}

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
  const distance = 7.8;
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
