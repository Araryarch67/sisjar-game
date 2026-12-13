import * as THREE from "three";

// The 3D runner: a trail through a canyon, four lettered gates (A-D) or a sealed barrier,
// the hunter in front and the region's monster at the end. Everything is built from primitives.

export interface Theme {
  accent: string;
  fog: string;
  sky: string;
  sun: string;
  sun_energy: number;
}

type GateMode = "mcq" | "barrier";

const LANE_XS = [-4.8, -1.6, 1.6, 4.8];
const BOSS_POS = new THREE.Vector3(0, 0, -46);
const GATE_START_Z = -40;
const GATE_WAIT_Z = -9;
const STRIP_SPACING = 9;
const STRIP_COUNT = 10;

function checkerTexture(a: string, b: string): THREE.CanvasTexture {
  const c = document.createElement("canvas");
  c.width = c.height = 2;
  const g = c.getContext("2d")!;
  g.fillStyle = a;
  g.fillRect(0, 0, 2, 2);
  g.fillStyle = b;
  g.fillRect(1, 0, 1, 1);
  g.fillRect(0, 1, 1, 1);
  const t = new THREE.CanvasTexture(c);
  t.magFilter = THREE.NearestFilter;
  t.minFilter = THREE.NearestFilter;
  t.wrapS = t.wrapT = THREE.RepeatWrapping;
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

function letterTexture(ch: string): THREE.CanvasTexture {
  const c = document.createElement("canvas");
  c.width = c.height = 128;
  const g = c.getContext("2d")!;
  g.font = "bold 96px Georgia, serif";
  g.textAlign = "center";
  g.textBaseline = "middle";
  g.lineWidth = 10;
  g.strokeStyle = "rgba(0,0,0,0.6)";
  g.strokeText(ch, 64, 70);
  g.fillStyle = "#ffffff";
  g.fillText(ch, 64, 70);
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

const mat = (color: string, extra: THREE.MeshStandardMaterialParameters = {}) =>
  new THREE.MeshStandardMaterial({ color, roughness: 0.9, ...extra });

function box(parent: THREE.Object3D, size: [number, number, number], m: THREE.Material, pos: [number, number, number]) {
  const mesh = new THREE.Mesh(new THREE.BoxGeometry(...size), m);
  mesh.position.set(...pos);
  mesh.castShadow = true;
  mesh.receiveShadow = true;
  parent.add(mesh);
  return mesh;
}

// Block stand-ins for roadside scenery.
function prop(kind: number): THREE.Group {
  const g = new THREE.Group();
  const rock = mat("#6f6a60");
  const bark = mat("#5a4632");
  const leaf = mat("#4f6b3a");
  switch (kind % 4) {
    case 0:
      box(g, [0.35, 2.2, 0.35], bark, [0, 1.1, 0]);
      box(g, [1.6, 1.2, 1.6], leaf, [0, 2.7, 0]);
      break;
    case 1:
      box(g, [0.35, 2.6, 0.35], bark, [0, 1.3, 0]);
      break;
    case 2:
      box(g, [0.8, 0.6, 0.8], bark, [0, 0.3, 0]);
      break;
    default: {
      const b = box(g, [1.0, 0.7, 0.9], rock, [0, 0.35, 0]);
      b.rotation.set(0.2, Math.random() * Math.PI, 0.1);
    }
  }
  return g;
}

// Hunter: a glowing orb with two gyroscope rings.
function buildHero(): THREE.Group {
  const g = new THREE.Group();
  const core = new THREE.Mesh(
    new THREE.IcosahedronGeometry(0.45, 1),
    new THREE.MeshStandardMaterial({ color: "#bff3ea", emissive: "#5fd6c4", emissiveIntensity: 1.2, flatShading: true }),
  );
  core.position.y = 1.1;
  g.add(core);
  for (const [r, tilt] of [[0.75, 0.4], [0.95, -0.6]] as const) {
    const ring = new THREE.Mesh(
      new THREE.TorusGeometry(r, 0.035, 8, 48),
      new THREE.MeshStandardMaterial({ color: "#8fd3c7", emissive: "#4fb8aa", emissiveIntensity: 0.9 }),
    );
    ring.position.y = 1.1;
    ring.rotation.x = Math.PI / 2 + tilt;
    ring.userData.spin = tilt > 0 ? 1.4 : -1.1;
    g.add(ring);
  }
  return g;
}

// Each region's monster from primitives, about 14 units tall.
function buildBoss(stage: string, accent: string): THREE.Group {
  const g = new THREE.Group();
  const glow = new THREE.MeshStandardMaterial({ color: accent, emissive: accent, emissiveIntensity: 1.6 });
  if (stage === "ch1") {
    const stone = mat("#7b7466", { flatShading: true });
    box(g, [5, 4, 3.5], stone, [0, 2, 0]);
    box(g, [2.2, 2, 2], stone, [0, 5, 0]);
    box(g, [6.5, 3.5, 4], stone, [0, 7.6, 0]);
    box(g, [3, 2.4, 2.6], stone, [0, 10.6, 0]);
    box(g, [1.6, 5, 1.6], stone, [-4.4, 6.5, 0]);
    box(g, [1.6, 5, 1.6], stone, [4.4, 6.5, 0]);
    box(g, [0.5, 0.4, 0.2], glow, [-0.6, 10.9, 1.35]);
    box(g, [0.5, 0.4, 0.2], glow, [0.6, 10.9, 1.35]);
    box(g, [0.25, 3, 0.2], glow, [0, 7.6, 2.05]);
  } else if (stage === "ch2") {
    const cloak = mat("#2b2533", { flatShading: true });
    const robe = new THREE.Mesh(new THREE.ConeGeometry(3.2, 10, 7, 1, true), cloak);
    robe.position.y = 6;
    g.add(robe);
    const hood = new THREE.Mesh(new THREE.SphereGeometry(1.5, 8, 6), cloak);
    hood.position.y = 11.6;
    g.add(hood);
    for (const x of [-0.55, 0.55]) box(g, [0.35, 0.25, 0.2], glow, [x, 11.6, 1.35]);
    for (const s of [-1, 1]) {
      const arm = box(g, [0.5, 5, 0.5], cloak, [s * 3.2, 8, 0.5]);
      arm.rotation.z = s * 0.6;
    }
    g.userData.float = true;
  } else if (stage === "ch3") {
    const scale = mat("#3a2a24", { flatShading: true });
    for (let i = 0; i < 7; i++) {
      const s = 3.2 - i * 0.3;
      const seg = box(g, [s, s, s], scale, [Math.sin(i * 0.9) * 1.6, 1.6 + i * 1.6, -i * 0.4]);
      seg.userData.wave = i;
      box(seg, [s * 0.3, 0.2, s * 1.02], glow, [0, s * 0.2, 0]);
    }
    const head = box(g, [3.2, 2.2, 4], scale, [0, 12.6, 0.8]);
    head.userData.wave = 7;
    box(head, [0.5, 0.35, 0.2], glow, [-0.8, 0.4, 2.05]);
    box(head, [0.5, 0.35, 0.2], glow, [0.8, 0.4, 2.05]);
    for (const s of [-1, 1]) {
      const wing = box(g, [7, 0.2, 3.5], scale, [s * 4.5, 8, -1]);
      wing.rotation.z = s * 0.35;
    }
  } else {
    const shell = mat("#1d1a22", { flatShading: true, roughness: 0.4, metalness: 0.4 });
    const body = new THREE.Mesh(new THREE.IcosahedronGeometry(4.2, 0), shell);
    body.position.y = 7;
    g.add(body);
    const eye = new THREE.Mesh(new THREE.SphereGeometry(1.5, 16, 12), glow);
    eye.position.set(0, 7, 3.4);
    g.add(eye);
    for (const [r, t] of [[6, 0.5], [7.2, -0.4]] as const) {
      const ring = new THREE.Mesh(new THREE.TorusGeometry(r, 0.12, 6, 64), glow);
      ring.position.y = 7;
      ring.rotation.x = Math.PI / 2 + t;
      ring.userData.spin = t > 0 ? 0.6 : -0.45;
      g.add(ring);
    }
    for (let i = 0; i < 5; i++) {
      const horn = new THREE.Mesh(new THREE.ConeGeometry(0.5, 3, 5), shell);
      horn.position.set((i - 2) * 1.5, 11.2 - Math.abs(i - 2) * 0.6, 0);
      horn.rotation.z = (i - 2) * -0.3;
      g.add(horn);
    }
    g.userData.float = true;
  }
  g.traverse((o) => {
    if ((o as THREE.Mesh).isMesh) (o as THREE.Mesh).castShadow = true;
  });
  return g;
}

interface Gate {
  root: THREE.Group;
  label: THREE.Mesh;
  light: THREE.PointLight;
}

interface Spark {
  mesh: THREE.Mesh;
  vel: THREE.Vector3;
  life: number;
}

export class Arena {
  onGateHit: (lane: number) => void = () => {};
  onBarrier: () => void = () => {};

  paused = true;
  lane = -1;

  private renderer: THREE.WebGLRenderer;
  private scene = new THREE.Scene();
  private camera = new THREE.PerspectiveCamera(60, 16 / 9, 0.1, 400);
  private sun = new THREE.DirectionalLight("#ffffff", 2);
  private hemi = new THREE.HemisphereLight("#ffffff", "#444444", 1.2);
  private fog = new THREE.FogExp2("#888888", 0.02);
  private groundTex: THREE.CanvasTexture[] = [];
  private strips: THREE.Group[] = [];
  private player = new THREE.Group();
  private hero = buildHero();
  private gatesRoot = new THREE.Group();
  private gates: Gate[] = [];
  private barrier = new THREE.Group();
  private veilMat = new THREE.MeshStandardMaterial({ transparent: true, opacity: 0.25, side: THREE.DoubleSide });
  private bossRoot = new THREE.Group();
  private boss: THREE.Group | null = null;
  private bossStage = "ch1";
  private sparks: Spark[] = [];
  private mode: GateMode = "mcq";
  private gateZ = GATE_START_Z;
  private dashing = false;
  private waiting = false;
  private shake = 0;
  private time = 0;
  private lunge = 0;
  private bossFlash = 0;
  private bossSink = 0;
  private bossDying = false;
  private raf = 0;
  private last = 0;
  private host: HTMLElement;
  private resizeObs: ResizeObserver;

  constructor(host: HTMLElement) {
    this.host = host;
    this.renderer = new THREE.WebGLRenderer({ antialias: true });
    this.renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
    this.renderer.shadowMap.enabled = true;
    this.renderer.toneMapping = THREE.ACESFilmicToneMapping;
    host.appendChild(this.renderer.domElement);
    this.build();
    this.resizeObs = new ResizeObserver(() => this.resize());
    this.resizeObs.observe(host);
    this.resize();
    this.last = performance.now();
    this.raf = requestAnimationFrame(this.tick);
  }

  dispose() {
    cancelAnimationFrame(this.raf);
    this.resizeObs.disconnect();
    this.renderer.dispose();
    this.renderer.domElement.remove();
  }

  private resize() {
    const w = this.host.clientWidth || 1;
    const h = this.host.clientHeight || 1;
    this.renderer.setSize(w, h);
    this.camera.aspect = w / h;
    this.camera.updateProjectionMatrix();
  }

  private build() {
    const s = this.scene;
    s.fog = this.fog;
    s.add(this.hemi);
    this.sun.position.set(-12, 22, 10);
    this.sun.castShadow = true;
    this.sun.shadow.mapSize.set(2048, 2048);
    Object.assign(this.sun.shadow.camera, { left: -30, right: 30, top: 30, bottom: -30, far: 80 });
    s.add(this.sun);

    const trail = checkerTexture("#6b5a45", "#5e4f3d");
    trail.repeat.set(4, 40);
    const side = checkerTexture("#4a5a3c", "#415034");
    side.repeat.set(8, 28);
    this.groundTex = [trail, side];
    const plane = (w: number, tex: THREE.Texture, x: number, y: number) => {
      const m = new THREE.Mesh(new THREE.PlaneGeometry(w, 140), new THREE.MeshStandardMaterial({ map: tex, roughness: 1 }));
      m.rotation.x = -Math.PI / 2;
      m.position.set(x, y, -55);
      m.receiveShadow = true;
      s.add(m);
    };
    plane(14, trail, 0, 0);
    plane(40, side, -27, -0.05);
    plane(40, side, 27, -0.05);

    // Canyon walls frame the lair
    const cliff = mat("#6c665b", { flatShading: true });
    for (let i = 0; i < 7; i++) {
      for (const sd of [-1, 1]) {
        const h = 10 + Math.random() * 8;
        const c = box(s, [8, h, 18], cliff, [sd * (26 + Math.random() * 6), h / 2 - 1, -8 - i * 20]);
        c.rotation.y = (Math.random() - 0.5) * 0.4;
      }
    }

    for (let i = 0; i < STRIP_COUNT; i++) {
      const strip = new THREE.Group();
      strip.position.z = -i * STRIP_SPACING;
      for (const sd of [-1, 1]) {
        const p = prop(Math.floor(Math.random() * 4));
        p.scale.setScalar(1.2 + Math.random() * 0.8);
        p.position.set(sd * (9.5 + Math.random() * 3.5), 0, (Math.random() - 0.5) * 4);
        strip.add(p);
      }
      this.strips.push(strip);
      s.add(strip);
    }

    this.player.add(this.hero);
    const lantern = new THREE.PointLight("#ffc27a", 6, 7);
    lantern.position.set(0.6, 1.6, -0.4);
    this.player.add(lantern);
    s.add(this.player);

    const stone = mat("#7a7468");
    for (let i = 0; i < 4; i++) {
      const root = new THREE.Group();
      root.position.x = LANE_XS[i];
      for (const px of [-1.3, 1.3]) box(root, [0.45, 3.4, 0.45], stone, [px, 1.7, 0]);
      box(root, [3.2, 0.45, 0.55], stone, [0, 3.55, 0]);
      const label = new THREE.Mesh(
        new THREE.PlaneGeometry(1.4, 1.4),
        new THREE.MeshBasicMaterial({ map: letterTexture(String.fromCharCode(65 + i)), transparent: true, fog: false }),
      );
      label.position.y = 1.9;
      root.add(label);
      const light = new THREE.PointLight("#ffffff", 3, 4);
      light.position.set(0, 2.2, 0.6);
      root.add(light);
      this.gatesRoot.add(root);
      this.gates.push({ root, label, light });
    }
    this.gatesRoot.visible = false;
    s.add(this.gatesRoot);

    const veil = new THREE.Mesh(new THREE.PlaneGeometry(14, 5), this.veilMat);
    veil.position.y = 2.5;
    this.barrier.add(veil);
    for (const x of [-7.2, 7.2]) box(this.barrier, [0.8, 6, 0.8], stone, [x, 3, 0]);
    this.barrier.visible = false;
    s.add(this.barrier);

    this.bossRoot.position.copy(BOSS_POS);
    s.add(this.bossRoot);
  }

  setTheme(stage: string, th: Theme) {
    this.scene.background = new THREE.Color(th.sky);
    this.fog.color.set(th.fog);
    this.fog.density = 0.022;
    this.sun.color.set(th.sun);
    this.sun.intensity = th.sun_energy * 2.2;
    this.hemi.color.set(th.sky);
    this.hemi.groundColor.set(th.fog).multiplyScalar(0.5);
    for (const g of this.gates) g.light.color.set(th.accent);
    this.veilMat.color.set(th.accent);
    this.veilMat.emissive.set(th.accent);
    if (this.boss) this.bossRoot.remove(this.boss);
    this.bossStage = stage;
    this.boss = buildBoss(stage, th.accent);
    this.boss.rotation.y = 0;
    this.bossRoot.add(this.boss);
    this.bossSink = 0;
    this.bossDying = false;
    this.bossRoot.rotation.set(0, 0, 0);
    this.bossRoot.position.copy(BOSS_POS);
  }

  startGate(mode: GateMode) {
    this.mode = mode;
    this.lane = -1;
    this.gateZ = GATE_START_Z;
    this.dashing = false;
    this.waiting = false;
    this.gatesRoot.visible = mode === "mcq";
    this.barrier.visible = mode === "barrier";
    for (const g of this.gates) g.root.visible = true;
    this.paused = false;
  }

  // Potion 50:50: the gate sinks away and can no longer be picked.
  hideGate(i: number) {
    this.gates[i].root.visible = false;
    if (this.lane === i) this.lane = -1;
  }

  setLane(i: number) {
    if (this.dashing) return;
    this.lane = i;
  }

  dash() {
    if (this.mode !== "mcq" || this.lane < 0 || this.dashing) return;
    this.dashing = true;
    this.paused = false;
  }

  // Hide the gate or seal and hold the run until the next question loads.
  resolveGate(correct: boolean) {
    const origin = this.mode === "mcq" && this.lane >= 0
      ? new THREE.Vector3(LANE_XS[this.lane], 2, this.gateZ)
      : new THREE.Vector3(0, 2.5, this.gateZ);
    this.spawnSparks(origin, correct ? "#ffd27a" : "#ff5c5c", 40, 1);
    this.gatesRoot.visible = false;
    this.barrier.visible = false;
    this.dashing = false;
    this.paused = true;
  }

  // Back to the menu: no gate, no seal, nothing moving.
  idle() {
    this.gatesRoot.visible = false;
    this.barrier.visible = false;
    this.dashing = false;
    this.lane = -1;
    this.paused = true;
  }

  attackBoss(crit: boolean) {
    const from = this.player.position.clone().add(new THREE.Vector3(0, 1.2, -0.5));
    const to = this.bossCenter();
    const bolt = new THREE.Mesh(
      new THREE.SphereGeometry(crit ? 0.6 : 0.4, 12, 10),
      new THREE.MeshBasicMaterial({ color: crit ? "#ffd24c" : "#9ff3e6" }),
    );
    this.scene.add(bolt);
    const start = performance.now();
    const fly = () => {
      const t = Math.min(1, (performance.now() - start) / 320);
      bolt.position.lerpVectors(from, to, t);
      bolt.position.y += Math.sin(t * Math.PI) * 2;
      if (t < 1) requestAnimationFrame(fly);
      else {
        this.scene.remove(bolt);
        this.bossFlash = 1;
        this.shake = crit ? 0.5 : 0.3;
        this.spawnSparks(to, crit ? "#ffd24c" : "#9ff3e6", crit ? 60 : 36, 2.5);
      }
    };
    requestAnimationFrame(fly);
  }

  bossAttack() {
    this.lunge = 1;
    this.shake = 0.6;
  }

  bossDefeated() {
    this.bossDying = true;
  }

  bossScreenPos(): { x: number; y: number } {
    const p = this.bossCenter().project(this.camera);
    return { x: (p.x * 0.5 + 0.5) * this.host.clientWidth, y: (-p.y * 0.5 + 0.5) * this.host.clientHeight };
  }

  private bossCenter() {
    return this.bossRoot.position.clone().add(new THREE.Vector3(0, 8 - this.bossSink, 0));
  }

  private spawnSparks(origin: THREE.Vector3, color: string, count: number, size: number) {
    const geo = new THREE.BoxGeometry(0.12 * size, 0.12 * size, 0.12 * size);
    const m = new THREE.MeshBasicMaterial({ color });
    for (let i = 0; i < count; i++) {
      const mesh = new THREE.Mesh(geo, m);
      mesh.position.copy(origin);
      this.scene.add(mesh);
      const v = new THREE.Vector3(Math.random() - 0.5, Math.random() * 0.9, Math.random() - 0.5).normalize();
      this.sparks.push({ mesh, vel: v.multiplyScalar(4 + Math.random() * 6 * size), life: 0.7 + Math.random() * 0.5 });
    }
  }

  private tick = (now: number) => {
    const dt = Math.min(0.05, (now - this.last) / 1000);
    this.last = now;
    this.time += dt;
    this.update(dt);
    this.renderer.render(this.scene, this.camera);
    this.raf = requestAnimationFrame(this.tick);
  };

  private update(dt: number) {
    const moving = !this.paused;
    const speed = this.dashing ? 26 : 9;

    if (moving) {
      for (const tex of this.groundTex) tex.offset.y += (speed * dt) / 3.5;
      for (const strip of this.strips) {
        strip.position.z += speed * dt;
        if (strip.position.z > 8) strip.position.z -= STRIP_COUNT * STRIP_SPACING;
      }
      const stopZ = this.dashing ? 0 : this.mode === "barrier" ? -6 : GATE_WAIT_Z;
      this.gateZ = Math.min(stopZ, this.gateZ + speed * dt);
      if (this.gateZ >= stopZ) {
        if (this.dashing) {
          this.dashing = false;
          this.paused = true;
          this.onGateHit(this.lane);
        } else if (this.mode === "barrier" && !this.waiting) {
          this.waiting = true;
          this.paused = true;
          this.onBarrier();
        }
      }
    }
    this.gatesRoot.position.z = this.gateZ;
    this.barrier.position.z = this.gateZ;
    this.gates.forEach((g, i) => {
      g.label.scale.setScalar(i === this.lane ? 1.25 + Math.sin(this.time * 6) * 0.06 : 1);
      g.light.intensity = i === this.lane ? 9 : 3;
    });
    this.veilMat.opacity = 0.2 + Math.sin(this.time * 3) * 0.06;

    const targetX = this.lane < 0 ? 0 : LANE_XS[this.lane];
    this.player.position.x += (targetX - this.player.position.x) * Math.min(1, dt * 8);
    this.hero.position.y = Math.sin(this.time * (moving ? 9 : 2.5)) * (moving ? 0.12 : 0.06);
    this.hero.children.forEach((c) => {
      if (c.userData.spin) c.rotation.z += c.userData.spin * dt;
    });

    if (this.boss) {
      this.boss.traverse((o) => {
        if (o.userData.spin) o.rotation.z += o.userData.spin * dt;
        if (o.userData.wave !== undefined) o.position.x = Math.sin(this.time * 1.6 + o.userData.wave * 0.7) * 1.4;
      });
      const float = this.boss.userData.float ? Math.sin(this.time * 1.3) * 0.6 + 0.8 : 0;
      this.lunge = Math.max(0, this.lunge - dt * 1.8);
      const lungeZ = Math.sin((1 - this.lunge) * Math.PI) * (this.lunge > 0 ? 14 : 0);
      if (this.bossDying) {
        this.bossSink = Math.min(16, this.bossSink + dt * 5);
        this.bossRoot.rotation.z = Math.min(0.6, this.bossRoot.rotation.z + dt * 0.4);
        if (Math.random() < 0.3) this.spawnSparks(this.bossCenter(), "#ff9a3c", 3, 1.5);
      }
      this.boss.position.set(0, float - this.bossSink + Math.sin(this.time * 2) * 0.15, lungeZ);
      this.bossFlash = Math.max(0, this.bossFlash - dt * 3);
      this.boss.traverse((o) => {
        const m = (o as THREE.Mesh).material as THREE.MeshStandardMaterial | undefined;
        if (m && "emissive" in m) {
          m.userData.base ??= m.emissive.getHex();
          m.userData.baseIntensity ??= m.emissiveIntensity;
          const flashing = this.bossFlash > 0;
          m.emissive.setHex(flashing ? 0xffffff : m.userData.base);
          m.emissiveIntensity = flashing ? Math.max(m.userData.baseIntensity, this.bossFlash * 0.8) : m.userData.baseIntensity;
        }
      });
    }

    for (let i = this.sparks.length - 1; i >= 0; i--) {
      const sp = this.sparks[i];
      sp.life -= dt;
      sp.vel.y -= 14 * dt;
      sp.mesh.position.addScaledVector(sp.vel, dt);
      if (sp.life <= 0) {
        this.scene.remove(sp.mesh);
        this.sparks.splice(i, 1);
      }
    }

    this.shake = Math.max(0, this.shake - dt * 1.5);
    const px = this.player.position.x;
    this.camera.fov += ((this.dashing ? 70 : 60) - this.camera.fov) * Math.min(1, dt * 5);
    this.camera.updateProjectionMatrix();
    this.camera.position.set(
      px * 0.25 + (Math.random() - 0.5) * this.shake,
      2.4 + (Math.random() - 0.5) * this.shake,
      4.6,
    );
    this.camera.lookAt(px * 0.15, 1.2 + (this.bossStage === "final" ? 0.6 : 0), -16);
  }
}
