import * as THREE from 'three';
import './style.css';

const mount = document.querySelector('#world');
const status = document.querySelector('#status');
const scene = new THREE.Scene();
scene.background = new THREE.Color(0x9bb4b4);
scene.fog = new THREE.Fog(0x9bb4b4, 34, 105);

const camera = new THREE.PerspectiveCamera(58, innerWidth / innerHeight, 0.1, 180);
const renderer = new THREE.WebGLRenderer({ antialias: true, powerPreference: 'high-performance' });
renderer.setPixelRatio(Math.min(devicePixelRatio, 1.6));
renderer.setSize(innerWidth, innerHeight);
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.outputColorSpace = THREE.SRGBColorSpace;
renderer.toneMapping = THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure = 1.05;
mount.appendChild(renderer.domElement);

scene.add(new THREE.HemisphereLight(0xe3eff0, 0x65705c, 2.0));
const sun = new THREE.DirectionalLight(0xffe5bd, 2.6);
sun.position.set(-18, 30, 12);
sun.castShadow = true;
sun.shadow.mapSize.set(1024, 1024);
sun.shadow.camera.left = -35; sun.shadow.camera.right = 35;
sun.shadow.camera.top = 35; sun.shadow.camera.bottom = -35;
scene.add(sun);

const mat = (color, roughness = 0.9) => new THREE.MeshStandardMaterial({ color, roughness });
const groundMat = mat(0x75816d);
const roadMat = mat(0x3d4545);
const pavementMat = mat(0xb5ae9b);
const wallMats = [0xc9b99c, 0xb7c0b4, 0xc6a995, 0xd0c9b8].map(c => mat(c));
const roofMat = mat(0x55524a);
const darkMat = mat(0x35464a, 0.45);
const leafMat = mat(0x536d50);
const trunkMat = mat(0x66513d);

function block(w, h, d, material, x, y, z, shadow = true) {
  const mesh = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), material);
  mesh.position.set(x, y + h / 2, z);
  mesh.castShadow = shadow; mesh.receiveShadow = true; scene.add(mesh);
  return mesh;
}

block(180, 0.3, 180, groundMat, 0, -0.3, 0, false);
block(9, 0.08, 92, roadMat, 0, 0, 0, false);
block(92, 0.08, 8, roadMat, 0, 0.01, 0, false);
block(12, 0.18, 92, pavementMat, -10.5, 0, 0, false);
block(12, 0.18, 92, pavementMat, 10.5, 0, 0, false);
block(92, 0.18, 11, pavementMat, 0, 0, -9.5, false);
block(92, 0.18, 11, pavementMat, 0, 0, 9.5, false);

function house(x, z, w, d, h, index) {
  const wall = wallMats[index % wallMats.length];
  block(w, h, d, wall, x, 0.16, z);
  const roof = new THREE.Mesh(new THREE.ConeGeometry(Math.max(w, d) * 0.76, 2.1, 4), roofMat);
  roof.position.set(x, h + 1.2, z); roof.rotation.y = Math.PI / 4;
  roof.castShadow = true; scene.add(roof);
  const frontZ = z + d / 2 + 0.035;
  for (const wx of [-w * 0.27, w * 0.27]) {
    block(w * 0.19, 1.15, 0.09, darkMat, x + wx, 1.25, frontZ, false);
  }
  block(0.9, 2.0, 0.1, mat(0x594b3d), x, 0.16, frontZ + 0.01, false);
}

house(-19, -18, 12, 12, 7, 0);
house(20, -20, 13, 11, 8, 1);
house(-21, 20, 11, 13, 6, 2);
house(20, 20, 14, 12, 7, 3);

function tree(x, z, scale = 1) {
  const trunk = new THREE.Mesh(new THREE.CylinderGeometry(.22 * scale, .34 * scale, 2.1 * scale, 7), trunkMat);
  trunk.position.set(x, 1.05 * scale, z); trunk.castShadow = true; scene.add(trunk);
  const crown = new THREE.Mesh(new THREE.IcosahedronGeometry(1.35 * scale, 1), leafMat);
  crown.position.set(x, 2.55 * scale, z); crown.castShadow = true; crown.receiveShadow = true; scene.add(crown);
}
[[-13,-15], [13,-14], [-14,14], [14,15], [-29,0], [29,0], [0,-29], [0,29]].forEach(([x,z],i) => tree(x,z, i % 3 === 0 ? 1.15 : .9));

// Player proxy: intentionally a controller/scale test, not final character art.
const player = new THREE.Group();
const body = new THREE.Mesh(new THREE.CapsuleGeometry(.42, .85, 4, 8), mat(0x283d43, .72));
body.position.y = 1.05; body.castShadow = true; player.add(body);
const head = new THREE.Mesh(new THREE.SphereGeometry(.27, 12, 10), mat(0xb78e70));
head.position.y = 1.9; head.castShadow = true; player.add(head);
player.position.set(0, 0, 4); scene.add(player);

let yaw = 0, pitch = 0.22, dragging = false, lastX = 0, lastY = 0;
let moveX = 0, moveZ = 0;
const keys = new Set();
const stick = document.querySelector('#stick');
const knob = document.querySelector('#knob');
let stickPointer = null;
const maxStick = 34;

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

renderer.domElement.addEventListener('pointerdown', e => {
  if (e.pointerType === 'mouse' || e.clientX > innerWidth * .35) {
    dragging = true; lastX = e.clientX; lastY = e.clientY;
    renderer.domElement.setPointerCapture(e.pointerId);
  }
});
renderer.domElement.addEventListener('pointermove', e => {
  if (!dragging) return;
  yaw -= (e.clientX - lastX) * .005;
  pitch = THREE.MathUtils.clamp(pitch + (e.clientY - lastY) * .003, -.05, .72);
  lastX = e.clientX; lastY = e.clientY;
});
renderer.domElement.addEventListener('pointerup', () => dragging = false);
renderer.domElement.addEventListener('pointercancel', () => dragging = false);
addEventListener('keydown', e => keys.add(e.key.toLowerCase()));
addEventListener('keyup', e => keys.delete(e.key.toLowerCase()));

const clock = new THREE.Clock();
const cameraTarget = new THREE.Vector3();
const desiredCamera = new THREE.Vector3();
let frames = 0, sampleTime = 0;
function animate() {
  requestAnimationFrame(animate);
  const dt = Math.min(clock.getDelta(), .04);
  const forward = (keys.has('w') || keys.has('arrowup') ? 1 : 0) - (keys.has('s') || keys.has('arrowdown') ? 1 : 0) - moveZ;
  const sideways = (keys.has('d') || keys.has('arrowright') ? 1 : 0) - (keys.has('a') || keys.has('arrowleft') ? 1 : 0) + moveX;
  const input = new THREE.Vector2(sideways, forward);
  if (input.lengthSq() > 1) input.normalize();
  const direction = new THREE.Vector3(input.x, 0, input.y).applyAxisAngle(new THREE.Vector3(0,1,0), yaw);
  player.position.addScaledVector(direction, dt * 5.0);
  player.position.x = THREE.MathUtils.clamp(player.position.x, -43, 43);
  player.position.z = THREE.MathUtils.clamp(player.position.z, -43, 43);
  if (input.lengthSq() > .01) player.rotation.y = Math.atan2(direction.x, direction.z);

  cameraTarget.set(player.position.x, player.position.y + 1.25, player.position.z);
  const distance = 7.2;
  desiredCamera.set(
    cameraTarget.x + Math.sin(yaw) * Math.cos(pitch) * distance,
    cameraTarget.y + (Math.sin(pitch) + .28) * distance,
    cameraTarget.z + Math.cos(yaw) * Math.cos(pitch) * distance
  );
  camera.position.lerp(desiredCamera, 1 - Math.exp(-dt * 7));
  camera.lookAt(cameraTarget);
  renderer.render(scene, camera);

  frames++; sampleTime += dt;
  if (sampleTime > 1.2) {
    status.textContent = `LIVE · ${Math.round(frames / sampleTime)} FPS SAMPLE`;
    frames = 0; sampleTime = 0;
  }
}
animate();

addEventListener('resize', () => {
  camera.aspect = innerWidth / innerHeight;
  camera.updateProjectionMatrix();
  renderer.setPixelRatio(Math.min(devicePixelRatio, 1.6));
  renderer.setSize(innerWidth, innerHeight);
});
