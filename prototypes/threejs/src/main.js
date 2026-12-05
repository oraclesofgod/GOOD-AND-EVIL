import * as THREE from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { clone as cloneSkeleton } from 'three/addons/utils/SkeletonUtils.js';
import { PMREMGenerator } from 'three';
import { RGBELoader } from 'three/addons/loaders/RGBELoader.js';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';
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
sun.shadow.mapSize.set(1024, 1024);
sun.shadow.bias = -0.00012;
sun.shadow.camera.left = -52; sun.shadow.camera.right = 52;
sun.shadow.camera.top = 52; sun.shadow.camera.bottom = -52;
sun.shadow.normalBias = 0.035;
scene.add(sun);

const mat=(color,roughness=.84,extra={})=>new THREE.MeshStandardMaterial({color,roughness,...extra});
const worldObstacles=[];
const roadMat=mat(0x252a2c,.94), concrete=mat(0xb9b6ad,.94), stone=mat(0x9b8d79,.94);
const metal=mat(0x20282b,.42,{metalness:.68}), glass=mat(0x263d49,.16,{metalness:.48});
const wood=mat(0x684a35,.72), plaster=[0xd7cfc0,0xc9c2b4,0xd9d2c5,0xbeb8ad].map(c=>mat(c,.9));
const roof=mat(0x343b3c,.88), groundMat=mat(0x59664d,1);
const leafMats=[0x244c35,0x315b3b,0x3c6943,0x52794a].map(c=>mat(c,.9,{side:THREE.DoubleSide}));
const flowerMats=[0xc85f79,0xe4b5a5,0xf0d28a].map(c=>mat(c,.82));
function surfaceMap(base,rx,ry,seed,count){
 const c=document.createElement('canvas');c.width=c.height=512;const x=c.getContext('2d');x.fillStyle=base;x.fillRect(0,0,512,512);
 let s=seed>>>0;const rnd=()=>((s=(s*1664525+1013904223)>>>0)/4294967296);
 for(let i=0;i<count;i++){const a=.025+rnd()*.11;x.fillStyle=rnd()>.5?'rgba(255,255,255,'+a+')':'rgba(0,0,0,'+a+')';x.fillRect(rnd()*512,rnd()*512,rnd()>.96?3:1,1);}
 const t=new THREE.CanvasTexture(c);t.wrapS=t.wrapT=THREE.RepeatWrapping;t.repeat.set(rx,ry);t.colorSpace=THREE.SRGBColorSpace;t.anisotropy=Math.min(renderer.capabilities.getMaxAnisotropy(),8);return t;
}
roadMat.map=surfaceMap('#777b78',9,52,811,11000);
concrete.map=surfaceMap('#c3c0b7',8,40,219,6500);
stone.map=surfaceMap('#a99c88',5,3,991,5200);
function box(w,h,d,m,x,y,z,shadow=true){const o=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),m);o.position.set(x,y+h/2,z);o.castShadow=shadow;o.receiveShadow=true;scene.add(o);return o;}
function part(g,w,h,d,m,x,y,z){const o=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),m);o.position.set(x,y+h/2,z);o.castShadow=true;o.receiveShadow=true;g.add(o);return o;}
const plantInstances=[];
function plant(x,z,scale=1,color=0){plantInstances.push({x,z,scale,color});}
function flushPlantInstances(){
 const stemGeo=new THREE.CylinderGeometry(.035,.07,.48,7), stemMesh=new THREE.InstancedMesh(stemGeo,wood,plantInstances.length);
 const flowerGeo=new THREE.SphereGeometry(.19,7,5), flowerMeshes=flowerMats.map(m=>new THREE.InstancedMesh(flowerGeo,m,plantInstances.length*7));
 const matrix=new THREE.Matrix4(), pos=new THREE.Vector3(), quat=new THREE.Quaternion(), scaleVec=new THREE.Vector3(); let stemIndex=0; const flowerIndex=[0,0,0];
 for(const p of plantInstances){scaleVec.setScalar(p.scale);pos.set(p.x,.24*p.scale,p.z);matrix.compose(pos,quat,scaleVec);stemMesh.setMatrixAt(stemIndex++,matrix);for(let i=0;i<7;i++){const a=i*Math.PI*2/7;pos.set(p.x+Math.cos(a)*.27*p.scale,.35*p.scale,p.z+Math.sin(a)*.27*p.scale);scaleVec.set(.19*p.scale,.0912*p.scale,.19*p.scale);matrix.compose(pos,quat,scaleVec);const k=(i+p.color)%3;flowerMeshes[k].setMatrixAt(flowerIndex[k]++,matrix);}}
 stemMesh.instanceMatrix.needsUpdate=true;stemMesh.castShadow=true;scene.add(stemMesh);flowerMeshes.forEach((mesh,i)=>{mesh.count=flowerIndex[i];mesh.instanceMatrix.needsUpdate=true;scene.add(mesh);});
}

const terrain=new THREE.Mesh(new THREE.PlaneGeometry(240,240),groundMat);terrain.rotation.x=-Math.PI/2;terrain.position.y=-.08;terrain.receiveShadow=true;scene.add(terrain);
box(17,.16,190,roadMat,0,-.02,-34,false);
box(3.4,.19,190,concrete,-10.15,.015,-34,false);box(3.4,.19,190,concrete,10.15,.015,-34,false);
for(const s of [-1,1])box(.34,.25,190,stone,s*8.48,.08,-34,false);
const marking=mat(0xd9d5c9,.82);
for(let z=-120;z<55;z+=8)box(.13,.012,3.8,marking,0,.067,z,false);
for(const s of [-1,1])for(let z=-116;z<48;z+=24)for(let i=0;i<7;i++)box(.72,.012,.16,marking,s*7.2,.067,z+i*.92,false);

// Full architectural street frontage: layered two-storey plaster and stone homes,
// recessed glazing, balconies, sun screens, metal gates, gardens and service details.
function makeHouse(x,z,index){
 const g=new THREE.Group();g.position.set(x,0,z);g.rotation.y=x<0?-Math.PI/2:Math.PI/2;scene.add(g);const w=12.4,d=11.2,h=6.2,wall=plaster[index%4];
 part(g,w,.62,d,stone,0,0,0);part(g,w,h,d,wall,0,.62,0);
 part(g,w+.55,.28,d+.55,roof,0,6.62,0);
 part(g,w+.12,.5,.22,wall,0,6.9,-d/2);part(g,w+.12,.5,.22,wall,0,6.9,d/2);
 part(g,.22,.5,d,wall,-w/2,6.9,0);part(g,.22,.5,d,wall,w/2,6.9,0);
 for(const floor of [1.45,4.25])for(const wx of [-3.65,0,3.65]){
  // Deep-set glazing, layered stone reveals, aluminium frames and mullions.
  part(g,2.78,2.08,.16,stone,wx,floor-.04,-d/2-.07);
  part(g,2.48,1.78,.045,metal,wx,floor+.04,-d/2-.17);
  part(g,2.28,1.58,.035,glass,wx,floor+.14,-d/2-.205);
  part(g,.075,1.62,.055,metal,wx,floor+.12,-d/2-.23);
  part(g,2.3,.065,.055,metal,wx,floor+.14,-d/2-.23);
  part(g,.055,1.48,.035,metal,wx-.72,floor+.16,-d/2-.24);
  part(g,.055,1.48,.035,metal,wx+.72,floor+.16,-d/2-.24);
  part(g,2.52,.13,.34,stone,wx,floor-.13,-d/2-.28);
  part(g,2.58,.11,.3,stone,wx,floor+1.91,-d/2-.27);
  part(g,2.08,1.34,.018,mat(0x68716b,.96),wx,floor+.24,-d/2-.247);
  for(const cx of [-.92,.92])part(g,.18,1.48,.025,mat(0xb8ad99,.88),wx+cx,floor+.16,-d/2-.265);
 }
 part(g,1.55,2.65,.22,stone,-4.8,.62,-d/2-.12);part(g,1.08,2.25,.08,wood,-4.8,.62,-d/2-.25);
 part(g,11.6,.18,1.45,concrete,0,3.45,-d/2-.7);part(g,11.5,.78,.08,glass,0,3.62,-d/2-1.38);
 for(let bx=-5.2;bx<=5.2;bx+=1.3)part(g,.055,.84,.1,metal,bx,3.6,-d/2-1.4);
 for(let i=0;i<9;i++)part(g,.12,2.35,.2,wood,5.2+i*.17,4,-d/2-.22);
 // Roof coping, service details and a more articulated street-facing elevation.
 for(let px=-5.4;px<=5.4;px+=1.8){
  part(g,.035,.22,d+.18,metal,px,6.92,0);
  part(g,.62,.38,.52,stone,px,5.02,-d/2-.36);
  part(g,.48,.23,.035,metal,px,5.08,-d/2-.64);
  for(let vent=0;vent<3;vent++)part(g,.34,.025,.025,metal,px,4.99+vent*.07,-d/2-.67);
 }
 for(const sideX of [-1,1]){
  part(g,.12,6.1,.12,metal,sideX*(w/2-.18),3.55,d/2-.15);
  for(let level=0;level<3;level++)part(g,.16,.045,.16,metal,sideX*(w/2-.18),1.2+level*2.35,d/2-.15);
 }
 // Recessed entry with stone surround, glazing, handle and a projecting canopy.
 part(g,1.9,2.85,.22,stone,-4.8,.62,-d/2-.18);
 part(g,1.22,2.34,.06,metal,-4.8,.62,-d/2-.32);
 part(g,1.05,2.16,.035,wood,-4.8,.68,-d/2-.37);
 part(g,.055,.55,.06,metal,-4.39,1.42,-d/2-.42);
 part(g,2.25,.12,1.05,roof,-4.8,3.45,-d/2-.65);
 // Balcony uprights and top rail.
 for(let bx=-5.35;bx<=5.35;bx+=.42)part(g,.045,.82,.055,metal,bx,3.58,-d/2-1.43);
 part(g,11.2,.075,.09,metal,0,4.37,-d/2-1.43);
 for(const side of [-1,1]){part(g,.12,1.55,3,metal,side*(w/2+.06),2.05,1.7);part(g,.04,1.28,2.72,glass,side*(w/2+.13),2.05,1.7);}
 part(g,5.2,.82,.24,stone,-3.6,.05,-d/2-4.1);part(g,3.4,.08,.18,metal,1.3,.95,-d/2-4.1);
 for(let gx=-.2;gx<=2.8;gx+=.48)part(g,.055,.88,.08,metal,gx,.1,-d/2-4.1);
 part(g,4.1,.12,5,concrete,4,.02,-d/2-3);
 for(let p=0;p<8;p++)plant(-5.8+p*1.15,-d/2-2.65,.65,(p+index)%3);
 for(const ax of [-5.35,5.35]){part(g,.72,.46,.52,mat(0xdddcd5,.65),ax,2.15,d/2+.18);part(g,.18,.28,.12,mat(0xffd59a,.3,{emissive:0x6b4218,emissiveIntensity:.35}),ax,1.35,-d/2-.22);}
 worldObstacles.push({x,z,radius:5.65,type:'house'});
}
[[-20,-22],[20,-22],[-20,22],[20,22],[-20,-48],[20,-48],[-20,48],[20,48]].forEach(([x,z],i)=>makeHouse(x,z,i));

// Tropical palms with ringed trunks and individually shaped arching fronds.
const palmRachisMat=mat(0x806341,.96);
function palm(x,z,height=8,spread=4){
 const g=new THREE.Group();g.position.set(x,0,z);scene.add(g);
 const trunk=new THREE.Mesh(new THREE.CylinderGeometry(.19,.34,height,12,8),mat(0x76563b,.98));trunk.position.y=height/2;trunk.castShadow=true;g.add(trunk);
 
 const rachisGeometries=[],leafletGeometries=[];
 for(let i=0;i<11;i++){
  const a=i*Math.PI*2/11,len=spread*(.78+(i%3)*.12),pts=[];
  for(let j=0;j<=10;j++){const t=j/10;pts.push(new THREE.Vector3(Math.cos(a)*len*t,height+Math.sin(t*Math.PI)*.52-t*t*1.15,Math.sin(a)*len*t));}
  const curve=new THREE.CatmullRomCurve3(pts);
  rachisGeometries.push(new THREE.TubeGeometry(curve,16,.027,5,false));
  const vertices=[],indices=[];
  // Paired tapered leaflets along the arching central rib create a pinnate palm silhouette.
  for(let j=2;j<10;j++){
   const t=j/11,p=curve.getPoint(t),radial=new THREE.Vector3(Math.cos(a),0,Math.sin(a));
   const side=new THREE.Vector3(-Math.sin(a),0,Math.cos(a));
   const leafLength=(.88-t*.38)*(.88+(i%3)*.06);
   for(const sign of [-1,1]){
    const base=p.clone().add(side.clone().multiplyScalar(sign*.025));
    const tip=p.clone().add(radial.clone().multiplyScalar(leafLength)).add(new THREE.Vector3(0,-.24*(1-t),0));
    const mid=p.clone().lerp(tip,.58).add(side.clone().multiplyScalar(sign*.19*(1-t*.35)));
    const outer=mid.clone().add(side.clone().multiplyScalar(sign*.11*(1-t*.25)));
    const inner=mid.clone().add(side.clone().multiplyScalar(-sign*.055));
    const offset=vertices.length/3;
    vertices.push(base.x,base.y,base.z,outer.x,outer.y,outer.z,tip.x,tip.y,tip.z,inner.x,inner.y,inner.z);
    indices.push(offset,offset+1,offset+2,offset,offset+2,offset+3);
   }
  }
  const leafGeo=new THREE.BufferGeometry();
  leafGeo.setAttribute('position',new THREE.Float32BufferAttribute(vertices,3));
  leafGeo.setIndex(indices);leafGeo.computeVertexNormals();
  leafletGeometries.push(leafGeo);
 }
 // Merge each palm's fronds into two draw calls; keep the mobile scene lightweight.
 const mergedRachis=mergeGeometries(rachisGeometries,false);
 const rachisMesh=new THREE.Mesh(mergedRachis,palmRachisMat);rachisMesh.castShadow=false;g.add(rachisMesh);
 const mergedLeaflets=mergeGeometries(leafletGeometries,false);
 const leafletMesh=new THREE.Mesh(mergedLeaflets,leafMats[1]);leafletMesh.castShadow=false;leafletMesh.frustumCulled=false;g.add(leafletMesh);
 for(const geometry of [...rachisGeometries,...leafletGeometries])geometry.dispose();
 worldObstacles.push({x,z,radius:.82,type:'tree'});
}
[[-13,-13],[13,-13],[-13,13],[13,13],[-38,-8],[38,-8],[-38,-36],[38,-36],[-38,36],[38,36],[-14,-57],[14,-57],[-47,-57],[47,-57],[-48,0],[48,0],[-48,55],[48,55],[-12,58],[12,58],[-32,62],[32,62]].forEach(([x,z],i)=>palm(x,z,7.2+(i%4)*.65,3.5+(i%3)*.35));
const hedge=mat(0x31553a,.98);
for(const s of [-1,1])for(let z=-58;z<=55;z+=17){box(.9,1,10,hedge,s*14.1,.02,z,false);for(let p=0;p<7;p++)plant(s*(11.2+(p%2)*.6),z-3+p,.52,p%3);}
flushPlantInstances();

const towerMats=[0x667781,0x82949a,0x4a5c67].map(c=>mat(c,.32,{metalness:.35}));
for(let i=0;i<13;i++){const x=-48+i*8,z=-112-(i%3)*9,w=4.5+(i%3)*1.2,h=22+(i*17%34);box(w,h,w*.72,towerMats[i%3],x,0,z,false);for(let y=3;y<h-2;y+=2.2)box(w*.88,.035,.025,glass,x,y,z-w*.37,false);box(w+.3,.35,w*.78,roof,x,h,z,false);}
function car(x,z,color){const body=mat(color,.24,{metalness:.68}),tire=mat(0x17191a,.92),rim=mat(0x9da6a8,.22,{metalness:.85}),g=new THREE.Group();g.position.set(x,0,z);scene.add(g);const add=(w,h,d,m,px,py,pz)=>{const o=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),m);o.position.set(px,py,pz);o.castShadow=true;g.add(o);};add(2.05,.58,4.5,body,0,.72,0);add(1.72,.62,2.35,glass,0,1.28,-.12);for(const sx of [-1,1])for(const sz of [-1,1]){const wheel=new THREE.Mesh(new THREE.CylinderGeometry(.38,.38,.22,18),tire);wheel.rotation.z=Math.PI/2;wheel.position.set(sx*1.02,.4,sz*1.35);g.add(wheel);const hub=new THREE.Mesh(new THREE.CylinderGeometry(.18,.18,.235,16),rim);hub.rotation.z=Math.PI/2;hub.position.copy(wheel.position);g.add(hub);}}
car(4.5,-29,0x202c34);car(-4.6,-67,0x9d9d98);

// Street-life pass: layered public-realm details give the avenue a readable
// human scale without adding expensive per-frame simulation.
const lampMetal=mat(0x343b3d,.38,{metalness:.72});
const lampGlass=mat(0xf3d9a4,.24,{emissive:0x6d5125,emissiveIntensity:.28});
const streetFurniture=mat(0x59615e,.72,{metalness:.35});
const darkRubber=mat(0x202322,.96);
function streetLamp(x,z,flip=1){
  const g=new THREE.Group();g.position.set(x,0,z);scene.add(g);
  const pole=new THREE.Mesh(new THREE.CylinderGeometry(.075,.12,7.1,10),lampMetal);
  pole.position.y=3.55;pole.castShadow=true;g.add(pole);
  const arm=new THREE.Mesh(new THREE.CylinderGeometry(.055,.07,1.55,8),lampMetal);
  arm.rotation.z=Math.PI/2;arm.position.set(flip*.68,6.82,0);g.add(arm);
  const head=new THREE.Mesh(new THREE.BoxGeometry(.48,.14,.32),lampMetal);
  head.position.set(flip*1.35,6.76,0);g.add(head);
  const lens=new THREE.Mesh(new THREE.BoxGeometry(.34,.035,.22),lampGlass);
  lens.position.set(flip*1.35,6.67,0);g.add(lens);
  const base=new THREE.Mesh(new THREE.CylinderGeometry(.2,.24,.32,10),streetFurniture);
  base.position.y=.16;g.add(base);
}
for(let z=-108;z<=38;z+=24){streetLamp(-11.95,z,-1);streetLamp(11.95,z,1);}

// Drain grates, service cabinets and bollards break up the long pavement edges.
const drainMat=mat(0x343a39,.9,{metalness:.55});
for(const side of [-1,1]){
  for(let z=-112;z<=42;z+=18){
    const grate=new THREE.Mesh(new THREE.BoxGeometry(.62,.025,.34),drainMat);
    grate.position.set(side*9.45,.135,z);scene.add(grate);
    for(let k=0;k<5;k++){
      const slot=new THREE.Mesh(new THREE.BoxGeometry(.025,.028,.27),darkRubber);
      slot.position.set(side*9.45-.24+k*.12,.151,z);scene.add(slot);
    }
  }
  for(let z=-96;z<=24;z+=30){
    const cabinet=new THREE.Mesh(new THREE.BoxGeometry(.62,1.05,.42),mat(0x65706c,.78));
    cabinet.position.set(side*11.35,.65,z);cabinet.castShadow=true;scene.add(cabinet);
    for(let k=0;k<3;k++){
      const vent=new THREE.Mesh(new THREE.BoxGeometry(.34,.025,.018),darkRubber);
      vent.position.set(side*11.35,.82-k*.13,z-.22);scene.add(vent);
    }
  }
  for(let z=-104;z<=32;z+=8){
    const bollard=new THREE.Mesh(new THREE.CylinderGeometry(.09,.11,.72,9),lampMetal);
    bollard.position.set(side*8.95,.36,z);bollard.castShadow=true;scene.add(bollard);
    const band=new THREE.Mesh(new THREE.CylinderGeometry(.094,.094,.09,9),mat(0xd5c9a7,.52));
    band.position.set(side*8.95,.52,z);scene.add(band);
  }
}

// Benches and covered transit stops create recognizable places to pause.
function bench(x,z,rotation=0){
  const g=new THREE.Group();g.position.set(x,0,z);g.rotation.y=rotation;scene.add(g);
  const seat=mat(0x70513a,.82),support=lampMetal;
  const plankGeo=new THREE.BoxGeometry(1.85,.11,.16);
  for(let i=0;i<3;i++){const p=new THREE.Mesh(plankGeo,seat);p.position.set(0,.58+i*.15,-.12+i*.01);g.add(p);}
  for(const sx of [-.68,.68]){
    const leg=new THREE.Mesh(new THREE.BoxGeometry(.09,.55,.12),support);leg.position.set(sx,.28,0);g.add(leg);
    const back=new THREE.Mesh(new THREE.BoxGeometry(.09,.85,.1),support);back.position.set(sx,.82,-.28);back.rotation.x=-.12;g.add(back);
  }
}
bench(-10.95,-42,Math.PI/2);bench(10.95,8,-Math.PI/2);
function transitStop(x,z,side=1){
  const g=new THREE.Group();g.position.set(x,0,z);scene.add(g);
  const frame=lampMetal,glassPanel=mat(0x78919a,.18,{metalness:.22,transparent:true,opacity:.38});
  const roofMesh=new THREE.Mesh(new THREE.BoxGeometry(3.7,.16,1.55),roof);roofMesh.position.y=2.55;g.add(roofMesh);
  for(const sx of [-1.72,1.72]){const post=new THREE.Mesh(new THREE.BoxGeometry(.1,2.45,.1),frame);post.position.set(sx,1.25,-.55);g.add(post);}
  const panel=new THREE.Mesh(new THREE.BoxGeometry(3.5,2.05,.035),glassPanel);panel.position.set(0,1.3,-.55);g.add(panel);
  const seat=new THREE.Mesh(new THREE.BoxGeometry(2.25,.12,.42),wood);seat.position.set(0,.55,.1);g.add(seat);
  const sign=new THREE.Mesh(new THREE.BoxGeometry(.72,.92,.09),mat(0x254e4b,.62));sign.position.set(side*1.3,1.65,.3);g.add(sign);
}
transitStop(-10.8,-6,-1);transitStop(10.8,48,1);

// A few parked vehicles with different silhouettes and proportions.
function parkedVehicle(x,z,color,scale=1,rotation=0){
  const g=new THREE.Group();g.position.set(x,0,z);g.rotation.y=rotation;g.scale.setScalar(scale);scene.add(g);
  const bodyMat=mat(color,.28,{metalness:.58}),windowMat=mat(0x243b47,.17,{metalness:.42});
  const body=new THREE.Mesh(new THREE.BoxGeometry(2.05,.68,4.55),bodyMat);body.position.y=.78;body.castShadow=true;g.add(body);
  const cabin=new THREE.Mesh(new THREE.BoxGeometry(1.76,.78,2.35),windowMat);cabin.position.set(0,1.46,-.18);cabin.castShadow=true;g.add(cabin);
  const bumperMat=mat(0x343a3b,.5,{metalness:.5});
  for(const zz of [-2.27,2.27]){const b=new THREE.Mesh(new THREE.BoxGeometry(1.9,.18,.12),bumperMat);b.position.set(0,.55,zz);g.add(b);}
  for(const sx of [-1,1])for(const sz of [-1,1]){
    const wheel=new THREE.Mesh(new THREE.CylinderGeometry(.37,.37,.2,16),darkRubber);wheel.rotation.z=Math.PI/2;wheel.position.set(sx*1.04,.43,sz*1.42);g.add(wheel);
    const hub=new THREE.Mesh(new THREE.CylinderGeometry(.17,.17,.21,12),lampMetal);hub.rotation.z=Math.PI/2;hub.position.copy(wheel.position);g.add(hub);
  }
  const lamp=mat(0xffe6b9,.3,{emissive:0x7c5c2c,emissiveIntensity:.18});
  for(const sx of [-.72,.72]){const light=new THREE.Mesh(new THREE.BoxGeometry(.32,.16,.035),lamp);light.position.set(sx,.82,2.3);g.add(light);}
}
parkedVehicle(-5.1,-14,0x8c918d,.96,Math.PI);
parkedVehicle(5.1,-52,0x6b7880,1.02,0);
parkedVehicle(-5.1,12,0x9b6b48,.92,Math.PI);
parkedVehicle(5.1,-88,0x303a42,1.04,0);

// Ambient pedestrians are instantiated from the rigged character asset after it loads.
// Street trees add canopy variation beyond the palm-lined outer verge.
const shadeBarkMat=mat(0x604632,.98),shadeBranchMat=mat(0x72523a,.96);
const shadeCanopyMats=[0x365b3b,0x416b43,0x527a4a,0x607f4c].map(color=>mat(color,.96));
const shadeCrownGeometry=new THREE.SphereGeometry(1,14,11);
function shadeTree(x,z,scale=1){
 const g=new THREE.Group();g.position.set(x,0,z);g.scale.setScalar(scale);scene.add(g);
 const trunk=new THREE.Mesh(new THREE.CylinderGeometry(.18,.34,3.9,12,5),shadeBarkMat);
 trunk.position.y=1.95;trunk.castShadow=true;g.add(trunk);
 const branchGeometries=[];
 const addBranch=(from,to,radius)=>{
  const delta=new THREE.Vector3().subVectors(to,from),length=delta.length();
  const mesh=new THREE.Mesh(new THREE.CylinderGeometry(radius*.55,radius,length,7),shadeBranchMat);
  mesh.position.copy(from).add(to).multiplyScalar(.5);
  mesh.quaternion.setFromUnitVectors(new THREE.Vector3(0,1,0),delta.normalize());
  mesh.castShadow=true;g.add(mesh);
 };
 const clusters=[[],[],[],[]];
 for(let i=0;i<18;i++){
  const angle=i*2.399,ring=i%3,radius=.62+(ring*.22);
  const center=new THREE.Vector3(Math.cos(angle)*radius,3.75+(i%4)*.43,Math.sin(angle)*radius);
  if(i%3===0)addBranch(new THREE.Vector3(0,2.2,0),center,.09);
  clusters[i%4].push({center,scale:new THREE.Vector3(.92+(i%4)*.12,1.08+(i%3)*.12,.88+(i%5)*.08)});
 }
 // Cluster instances preserve varied canopy colour while keeping draw calls low on phones.
 for(let colorIndex=0;colorIndex<clusters.length;colorIndex++){
  const instances=clusters[colorIndex];
  const canopy=new THREE.InstancedMesh(shadeCrownGeometry,shadeCanopyMats[colorIndex],instances.length);
  const matrix=new THREE.Matrix4(),rotation=new THREE.Quaternion();
  for(let i=0;i<instances.length;i++){
   matrix.compose(instances[i].center,rotation,instances[i].scale);
   canopy.setMatrixAt(i,matrix);
  }
  canopy.instanceMatrix.needsUpdate=true;canopy.castShadow=true;canopy.receiveShadow=true;g.add(canopy);
 }
}
shadeTree(-15.8,-34,1.05);shadeTree(15.8,-16,.92);shadeTree(-15.8,18,.96);shadeTree(15.8,-62,1.08);
const worldDiagnostics={terrainSegments:1,grassTufts:0,roadMarkings:84,surfaceMaps:3,sceneVersion:'living-district-rigged-character-08',cameraZoom:'pinch-and-wheel',licensedModels:0,pbrMaterials:0,hdri:false,streetLights:14,transitStops:2,benches:2,parkedVehicles:6,ambientPedestrians:4,shadeTrees:4,drainGrates:18,serviceCabinets:10,bollards:36};
window.__worldDiagnostics=worldDiagnostics;
document.documentElement.dataset.cityAssetsState='loading';
document.documentElement.dataset.hdriState='loading';
document.documentElement.dataset.streetLampState='loading';
function updateStartupStatus() {
  if (document.documentElement.dataset.cityAssetsState === 'ready' &&
      document.documentElement.dataset.characterState === 'ready') {
    status.textContent = 'LIVE · DISTRICT READY';
  }
}
document.documentElement.dataset.facadeState='loading';

async function loadPolyHavenDistrictAssets(){
 const base=`${import.meta.env.BASE_URL}assets/polyhaven/`;
 const response=await fetch(`${base}manifest.json`);
 if(!response.ok)throw new Error(`District asset manifest returned ${response.status}`);
 const manifest=await response.json();
 const textureLoader=new THREE.TextureLoader();
 const gltfLoader=new GLTFLoader();
 const loadMap=async(id,mapName,colorSpace,repeatX,repeatY)=>{
  const entry=manifest.textures[id],file=entry?.maps?.[mapName];
  if(!file)throw new Error(`Missing ${mapName} map for ${id}`);
  const texture=await textureLoader.loadAsync(`${base}${entry.folder}/${file}`);
  texture.colorSpace=colorSpace;texture.wrapS=texture.wrapT=THREE.RepeatWrapping;
  texture.repeat.set(repeatX,repeatY);texture.anisotropy=Math.min(renderer.capabilities.getMaxAnisotropy(),8);
  return texture;
 };
 const applyPbr=async(material,id,repeatX,repeatY)=>{
  const [map,normalMap,roughnessMap]=await Promise.all([
   loadMap(id,'diff',THREE.SRGBColorSpace,repeatX,repeatY),
   loadMap(id,'nor_gl',THREE.NoColorSpace,repeatX,repeatY),
   loadMap(id,'rough',THREE.NoColorSpace,repeatX,repeatY)
  ]);
  material.map=map;material.normalMap=normalMap;material.roughnessMap=roughnessMap;
  material.normalScale.set(.62,.62);material.roughness=1;material.needsUpdate=true;
 };
 const [lampGltf,facadeGltf]=await Promise.all([
   gltfLoader.loadAsync(`${base}${manifest.models.street_lamp_01.url}`),
   gltfLoader.loadAsync(`${base}${manifest.models.modular_urban_apartments_facade.url}`)
  ]);
 const lamp=lampGltf.scene;lamp.updateMatrixWorld(true);
 const lampBounds=new THREE.Box3().setFromObject(lamp);
 const lampHeight=Math.max(.1,lampBounds.getSize(new THREE.Vector3()).y);
 lamp.scale.setScalar(5.4/lampHeight);lamp.updateMatrixWorld(true);
 for(const side of [-1,1])for(let z=-104;z<50;z+=25){
  const instance=lamp.clone(true);instance.position.set(side*11.9,0,z);
  instance.traverse(o=>{if(o.isMesh){o.castShadow=true;o.receiveShadow=true;}});scene.add(instance);
 }
 document.documentElement.dataset.streetLampState='ready';
 const facade=facadeGltf.scene;facade.updateMatrixWorld(true);
 const facadeBounds=new THREE.Box3().setFromObject(facade);
 const facadeWidth=Math.max(.1,facadeBounds.getSize(new THREE.Vector3()).x);
 const facadeScale=Math.min(.48,30/facadeWidth);
 for(const [x,z] of [[-46,-116],[18,-128]]){
  const instance=facade.clone(true);instance.scale.setScalar(facadeScale);instance.position.set(x,0,z);
  instance.traverse(o=>{if(o.isMesh){o.castShadow=true;o.receiveShadow=true;}});scene.add(instance);
 }
 document.documentElement.dataset.facadeState='ready';
  await Promise.all([
  applyPbr(roadMat,'asphalt_02',8,42),
  applyPbr(concrete,'concrete_floor_01',8,36),
  ...plaster.map(material=>applyPbr(material,'plastered_wall_03',3,2))
 ]);
 worldDiagnostics.pbrMaterials=3+plaster.length;
 const hdr=await new RGBELoader().loadAsync(`${base}${manifest.environment}`);
 const pmrem=new THREE.PMREMGenerator(renderer);
 const environment=pmrem.fromEquirectangular(hdr).texture;
 scene.environment=environment;scene.environmentIntensity=.88;
 hdr.dispose();pmrem.dispose();worldDiagnostics.hdri=true;
 document.documentElement.dataset.hdriState='ready';
 worldDiagnostics.licensedModels=2;
 document.documentElement.dataset.cityAssetsState='ready';
 updateStartupStatus();
}
loadPolyHavenDistrictAssets().catch(error=>{
 console.error('Licensed district asset pipeline failed',error);
 document.documentElement.dataset.cityAssetsState='failed';
 status.textContent='DISTRICT ASSETS FAILED';
});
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

const ambientNpcs=[];
function spawnAmbientNpc(source,clips,config){
 const root=new THREE.Group();
 const model=cloneSkeleton(source);
 const palette={Shirt:config.shirt,Pants:config.pants};
 model.traverse(object=>{
  if(!object.isMesh)return;
  object.castShadow=true;object.receiveShadow=true;object.frustumCulled=false;
  const cloneMaterial=material=>{
   const copy=material.clone();
   if(copy.color&&palette[copy.name]!==undefined)copy.color.setHex(palette[copy.name]);
   copy.roughness=.84;copy.metalness=0;
   return copy;
  };
  object.material=Array.isArray(object.material)?object.material.map(cloneMaterial):cloneMaterial(object.material);
 });
 model.updateMatrixWorld(true);
 const bounds=new THREE.Box3().setFromObject(model);
 model.position.y-=bounds.min.y;
 root.add(model);root.position.set(config.x,0,config.z);
 root.rotation.y=config.speed>0?0:Math.PI;
 scene.add(root);
 const mixer=new THREE.AnimationMixer(model);
 const walk=clips.find(clip=>/walk/i.test(clip.name));
 const idle=clips.find(clip=>/idle/i.test(clip.name));
 const animation=walk||idle||clips[0];
 if(animation)mixer.clipAction(animation).play();
 ambientNpcs.push({root,mixer,speed:config.speed,minZ:config.z-config.range,maxZ:config.z+config.range});
}
const characterLoader = new GLTFLoader();
characterLoader.load(
  `${import.meta.env.BASE_URL}assets/player-casual-man.glb`,
  gltf => {
    const model = gltf.scene;
    model.scale.setScalar(1.0);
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
    [
      {x:-10.55,z:-24,range:5,speed:.62,shirt:0x435b55,pants:0x252b2b},
      {x:10.55,z:-72,range:5,speed:-.54,shirt:0x9b6848,pants:0x333638},
      {x:-10.6,z:28,range:4,speed:-.48,shirt:0x566b85,pants:0x272b32},
      {x:10.55,z:-2,range:4,speed:.58,shirt:0x7c514b,pants:0x35312c}
    ].forEach(config=>spawnAmbientNpc(model,gltf.animations,config));
    worldDiagnostics.ambientPedestrians=ambientNpcs.length;
    characterMixer = new THREE.AnimationMixer(model);
    characterActions = Object.fromEntries(
      gltf.animations.map(clip => [clip.name, characterMixer.clipAction(clip)])
    );
    characterReady = true;
    document.documentElement.dataset.characterAsset = 'casual-man';
    document.documentElement.dataset.characterState = 'ready';
    updateStartupStatus();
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
// The imported character's idle forward axis is +Z; face into the avenue (-Z)
// so the third-person camera naturally sits behind the character from spawn.
player.rotation.y = Math.PI;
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
    playerPosition() { return { x: player.position.x, y: player.position.y, z: player.position.z }; },
    playerRotation() { return player.rotation.y; }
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
  for(const npc of ambientNpcs){
    npc.root.position.z+=npc.speed*dt;
    if(npc.root.position.z>npc.maxZ||npc.root.position.z<npc.minZ){
      npc.speed*=-1;npc.root.rotation.y=npc.speed>0?0:Math.PI;
    }
    npc.mixer.update(dt);
  }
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
