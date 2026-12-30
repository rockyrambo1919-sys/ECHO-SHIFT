import * as THREE from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';

const canvas=document.getElementById('echo3d');
const renderer=new THREE.WebGLRenderer({canvas,antialias:true,alpha:false,powerPreference:'high-performance'});
renderer.setPixelRatio(Math.min(devicePixelRatio||1,1.5));
renderer.setSize(innerWidth,innerHeight,false);
renderer.shadowMap.enabled=true;renderer.shadowMap.type=THREE.PCFSoftShadowMap;
renderer.outputColorSpace=THREE.SRGBColorSpace;renderer.toneMapping=THREE.ACESFilmicToneMapping;renderer.toneMappingExposure=1.15;
const scene=new THREE.Scene();scene.background=new THREE.Color(0x050817);scene.fog=new THREE.Fog(0x050817,45,165);
const camera=new THREE.PerspectiveCamera(54,innerWidth/innerHeight,.1,240);
scene.add(new THREE.HemisphereLight(0x9bdcff,0x101326,2.1));
const sun=new THREE.DirectionalLight(0xffffff,3.4);sun.position.set(-8,14,9);sun.castShadow=true;sun.shadow.mapSize.set(1024,1024);scene.add(sun);
const cyan=new THREE.PointLight(0x00dfff,36,45);cyan.position.set(-6,5,-18);scene.add(cyan);
const pink=new THREE.PointLight(0xd52cff,28,40);pink.position.set(8,4,-35);scene.add(pink);
const M=(c,metal=.15,rough=.4,em=0)=>new THREE.MeshStandardMaterial({color:c,metalness:metal,roughness:rough,emissive:em,emissiveIntensity:.7});
const roadMat=M(0x101522,.3,.85),groundMat=M(0x070b18,0,.98),glass=M(0x071626,.7,.18),rubber=M(0x090d14,.05,.92),rim=M(0x8798aa,.85,.23),light=M(0xb8f7ff,.2,.2,0x36baff),tail=M(0xff183c,.2,.25,0xff002b);
const ground=new THREE.Mesh(new THREE.PlaneGeometry(260,340),groundMat);ground.rotation.x=-Math.PI/2;ground.position.set(0,-.18,-85);ground.receiveShadow=true;scene.add(ground);
const road=new THREE.Mesh(new THREE.PlaneGeometry(15,300),roadMat);road.rotation.x=-Math.PI/2;road.position.set(0,-.08,-85);road.receiveShadow=true;scene.add(road);
for(const x of [-7.35,7.35]){const rail=new THREE.Mesh(new THREE.BoxGeometry(.09,.08,300),M(0x00dfff,.4,.25,0x007d9b));rail.position.set(x,-.01,-85);scene.add(rail);}
for(let z=8;z>-290;z-=9){const d=new THREE.Mesh(new THREE.BoxGeometry(.12,.025,3.8),M(0x9bc7e8,.1,.4,0x1b3555));d.position.set(0,-.045,z);scene.add(d);}
for(const side of [-1,1])for(let i=0;i<34;i++){const h=5+(i*17%18),w=2.2+(i*7%3),z=-i*8-5,x=side*(11+w/2);const b=new THREE.Mesh(new THREE.BoxGeometry(w,h,3.4),M(i%3===0?0x192947:0x101b32,.25,.7));b.position.set(x,h/2-.1,z);b.castShadow=true;scene.add(b);for(let y=1;y<h-.5;y+=1.35)for(let j=0;j<2;j++){const win=new THREE.Mesh(new THREE.PlaneGeometry(.34,.55),M(i%2?0x079bb6:0x9b28ba,.1,.35,i%2?0x006a83:0x5b126c));win.position.set(x-side*(w/2+.012),y,z-1.72+j*1.35);scene.add(win);}}
const platform=new THREE.Mesh(new THREE.CylinderGeometry(4.5,4.5,.18,64),M(0x111d35,.55,.3));platform.position.y=-.04;platform.receiveShadow=true;scene.add(platform);
const showroomFloor=new THREE.Mesh(new THREE.PlaneGeometry(34,28),M(0x080d1b,.68,.24));showroomFloor.rotation.x=-Math.PI/2;showroomFloor.position.set(0,-.17,1);showroomFloor.receiveShadow=true;scene.add(showroomFloor);
for(let i=0;i<7;i++){const strip=new THREE.Mesh(new THREE.BoxGeometry(28,.018,.035),M(i%2?0x8b2cff:0x00dfff,.25,.25,i%2?0x5812a8:0x007eaa));strip.position.set(0,-.145,-8+i*3);scene.add(strip);}
const showroomGlow=new THREE.PointLight(0x00bfff,52,30);showroomGlow.position.set(0,6,5);scene.add(showroomGlow);
const ring=new THREE.Mesh(new THREE.TorusGeometry(4.15,.035,8,96),M(0x00dfff,.3,.25,0x00b8e6));ring.rotation.x=Math.PI/2;ring.position.y=.07;scene.add(ring);

const names=['VORTEX GT','PHANTOM R','SOLAR X','ELECTRA GT','V12 AURORA','TRACK RS','VIPER V8','NOVA S','TITAN SUV'];
const files=['wedge-supercar.glb','gt-race-supercar.glb','electric-hypercar.glb','electric-super-gt.glb','v12-grand-tourer.glb','front-engine-track-supercar.glb','american-v8-supercar.glb','four-door-super-saloon.glb','super-suv.glb'];
const colors=[0x08d8ff,0xd72cff,0xffb72b,0x42c8ff,0xe9edf4,0x48f07d,0xff6a24,0xb7c4d5,0x8e9ba8];
const loader=new GLTFLoader(),cache=new Map();
function makeFallback(index){
 const root=new THREE.Group(),paint=M(colors[index],.82,.22),darkPaint=M(new THREE.Color(colors[index]).multiplyScalar(.56),.75,.28),wheelGeo=new THREE.CylinderGeometry(.43,.43,.28,24),tireGeo=new THREE.CylinderGeometry(.5,.5,.3,24);
 const add=(geo,mat,x,y,z)=>{const m=new THREE.Mesh(geo,mat);m.position.set(x,y,z);m.castShadow=true;m.receiveShadow=true;root.add(m);return m;};
 // Sculpted low hypercar body using a tapered multi-section hull.
 const sections=[[-2.25,.25,.62,.48],[-1.55,.38,.9,.57],[-.65,.42,1.0,.62],[.85,.38,.96,.58],[1.75,.28,.78,.49],[2.12,.2,.58,.4]];
 const verts=[],idx=[];for(const [z,y,w,h] of sections){verts.push(-w,y-h,z,w,y-h,z,-w,y+h,z,w,y+h,z);}
 for(let i=0;i<sections.length-1;i++){let a=i*4,b=a+4;idx.push(a,b,a+1,a+1,b,b+1,a+2,a+3,b+2,a+3,b+3,b+2,a,a+2,b,a+2,b+2,b);}
 const geo=new THREE.BufferGeometry();geo.setAttribute('position',new THREE.Float32BufferAttribute(verts,3));geo.setIndex(idx);geo.computeVertexNormals();add(geo,paint,0,0,0);
 // Cabin, panoramic glazing and roof.
 const cabin=add(new THREE.BoxGeometry(1.28,.48,1.25),glass,0,.77,-.15);cabin.scale.set(1,.82,1);
 add(new THREE.BoxGeometry(1.45,.12,1.4),darkPaint,0,1.0,-.2);
 add(new THREE.BoxGeometry(1.78,.11,.44),darkPaint,0,.51,1.12);
 add(new THREE.BoxGeometry(1.72,.1,.38),darkPaint,0,.52,-1.7);
 // Wheel arches and four detailed wheels.
 for(const x of [-.92,.92])for(const z of [-1.35,1.35]){const tire=add(tireGeo,rubber,x,.48,z);tire.rotation.z=Math.PI/2;const hub=add(wheelGeo,rim,x,.48,z);hub.rotation.z=Math.PI/2;const cap=add(new THREE.CylinderGeometry(.12,.12,.305,16),M(0x152536,.9,.2),x,.48,z);cap.rotation.z=Math.PI/2;for(let k=0;k<5;k++){const spoke=add(new THREE.BoxGeometry(.045,.035,.28),light,x,.48,z);spoke.rotation.y=k*Math.PI/5;}}
 // Premium aero package: carbon splitters, sculpted sills, vents and raised GT wing.
 const carbon=M(0x080d16,.72,.28),trim=M(0x172536,.82,.22),vent=M(0x02060d,.18,.55);
 add(new THREE.BoxGeometry(2.02,.085,.22),carbon,0,.255,-2.12);
 add(new THREE.BoxGeometry(1.86,.11,.2),carbon,0,.25,2.08);
 for(const x of [-.91,.91]){
  add(new THREE.BoxGeometry(.16,.16,2.65),carbon,x,.29,-.02);
  add(new THREE.BoxGeometry(.22,.08,.56),trim,x,.48,-.9);
  add(new THREE.BoxGeometry(.2,.07,.5),vent,x,.47,.72);
  // Side mirrors and aerodynamic end plates.
  const mirror=add(new THREE.BoxGeometry(.25,.11,.2),darkPaint,x*1.22,.78,-.62);
  mirror.rotation.z=x<0?-.12:.12;
  add(new THREE.BoxGeometry(.08,.38,.12),carbon,x*1.03,.86,1.58);
 }
 // Rear wing with two supports and a broad carbon blade.
 for(const x of [-.62,.62])add(new THREE.BoxGeometry(.075,.48,.1),carbon,x,.82,1.78);
 const wing=add(new THREE.BoxGeometry(2.18,.105,.38),darkPaint,0,1.08,1.82);wing.rotation.x=-.06;
 add(new THREE.BoxGeometry(1.2,.045,.36),vent,0,.54,-.58);
 for(let k=0;k<5;k++)add(new THREE.BoxGeometry(.045,.025,.32),trim,-.42+k*.21,.565,-.58);
 // Distinct front/rear light bars and diffuser fins.
 add(new THREE.BoxGeometry(1.18,.055,.045),light,0,.47,-2.285);
 add(new THREE.BoxGeometry(1.36,.06,.05),tail,0,.46,2.255);
 for(let k=-2;k<=2;k++)add(new THREE.BoxGeometry(.055,.16,.28),carbon,k*.29,.28,2.12);
 // Metallic wheel-arch accents and brake-disc faces.
 for(const x of [-.92,.92])for(const z of [-1.35,1.35]){
  const disc=add(new THREE.CylinderGeometry(.29,.29,.035,24),M(0x46586b,.8,.32),x,.48,z);
  disc.rotation.z=Math.PI/2;
 }
 return root;
}
async function getCar(i){
 if(!cache.has(i)){
  cache.set(i,loader.loadAsync('./assets/cars/'+files[i]).then(g=>{
   const root=g.scene;
   root.traverse(o=>{if(o.isMesh){o.castShadow=true;o.receiveShadow=true;if(o.material){const mats=Array.isArray(o.material)?o.material:[o.material];for(const m of mats){if(m.map)m.map.colorSpace=THREE.SRGBColorSpace;m.needsUpdate=true;}}}});
   return root;
  }).catch(()=>makeFallback(i)));
 }
 return (await cache.get(i)).clone(true);
}
function prepare(root,scale=1){
 root.scale.setScalar(scale);
 // Normalize every imported model around its own footprint so all nine cars sit
 // on the same garage platform and road plane despite differing source pivots.
 root.updateMatrixWorld(true);
 const bounds=new THREE.Box3().setFromObject(root),size=bounds.getSize(new THREE.Vector3()),center=bounds.getCenter(new THREE.Vector3());
 const maxDim=Math.max(size.x,size.y,size.z)||1;
 const fit=4.35/maxDim;
 root.scale.multiplyScalar(fit);
 root.position.x-=center.x*fit;
 root.position.z-=center.z*fit;
 root.position.y-=bounds.min.y*fit;
 root.traverse(o=>{if(o.isMesh){o.castShadow=true;o.receiveShadow=true;}});
 return root;
}
let selected=-1,player=null,rivals=[],busy=false,lastMode='menu',elapsed=0,last=0;
async function choose(i){selected=i;if(player){scene.remove(player);player=null;}const obj=await getCar(i);player=prepare(obj,.92);player.position.set(0,0,0);scene.add(player);const info=document.getElementById('carInfo');if(info)info.textContent=names[i]+' · 3D HYPERCAR · AWD';document.querySelectorAll('.carpick').forEach((b,j)=>b.style.borderColor=j===i?'#00eaff':'#335277');}
const garage=document.getElementById('garage');if(garage){garage.innerHTML=names.map((n,i)=>'<button class="carpick" data-car="'+i+'">'+n+'</button>').join('');garage.querySelectorAll('[data-car]').forEach(b=>b.addEventListener('click',()=>{const i=+b.dataset.car;window.ECHO_GAME?.setCar(i);choose(i);}));}
choose(0).then(()=>{window.__ECHO_3D_READY=true;});
async function createRivals(i){for(const r of rivals)scene.remove(r);rivals=[];for(let j=0;j<3;j++){const obj=prepare(await getCar((i+[1,4,6][j])%9),.8);obj.position.set([-2.3,2.3,0][j],0,-18-j*17);obj.rotation.y=Math.PI;scene.add(obj);rivals.push(obj);}}
function resize(){renderer.setSize(innerWidth,innerHeight,false);camera.aspect=innerWidth/innerHeight;camera.updateProjectionMatrix();}addEventListener('resize',resize);
function animate(now){requestAnimationFrame(animate);const dt=Math.min(.05,(now-last)/1000||0);last=now;elapsed+=dt;const s=window.ECHO_GAME?.getState?.()||{mode:'menu',car:0,playerX:0,speed:0,boosting:false,paused:false};
 if(s.car!==selected&&!busy){busy=true;choose(s.car).finally(()=>busy=false);}
 if(s.mode==='race'&&lastMode!=='race')createRivals(s.car);
 if(s.mode!=='race'&&lastMode==='race'){for(const r of rivals)scene.remove(r);rivals=[];}
 lastMode=s.mode;
 if(s.mode==='race'){camera.position.set((s.playerX||0)*.22,5.3,10.6);camera.lookAt((s.playerX||0)*.1,.55,-8);if(player){player.position.x=s.playerX||0;player.position.z=0;player.rotation.y=Math.PI;player.position.y=Math.sin(elapsed*9)*.012;}rivals.forEach((r,i)=>{r.position.z+=dt*((s.speed||180)*.045-(i*1.7+4));if(r.position.z>12)r.position.z=-105-i*18;});}
 else{camera.position.set(0,4.3,10.8);camera.lookAt(0,.5,0);if(player){player.position.set(0,0,0);player.rotation.y=Math.sin(elapsed*.24)*.13;}}
 renderer.render(scene,camera);
}
requestAnimationFrame(animate);
