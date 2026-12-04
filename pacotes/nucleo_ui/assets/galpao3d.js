// Galpão 3D: estantes porta-paletes com os volumes de cada posição.
// Usado pelo widget Galpao3D (Flutter web) através de window.Galpao3D.
// Depende de THREE (r128) e THREE.OrbitControls, carregados antes deste arquivo.
(function () {
  'use strict';

  const COR = { ok: 0x10b981, alerta: 0xf59e0b, perigo: 0xef4444, livre: 0x94a3b8 };
  const CSS = { ok: '#10b981', alerta: '#f59e0b', perigo: '#ef4444', livre: '#94a3b8' };

  const RACK_W = 3.6;
  const RACK_D = 2.4;
  const NIVEL_H = 1.32;
  const BASE_Y = 0.22;
  const CORREDOR = 2.8;
  const UTIL_W = RACK_W - 0.34;
  const VAGA = UTIL_W / 5;
  // módulos de fundo (só para dar profundidade; não são clicáveis)
  const MODULOS_FUNDO = 2;
  const PASSO_MODULO = RACK_D + 0.35;
  const Z_PAREDE = -(RACK_D / 2 + MODULOS_FUNDO * PASSO_MODULO + 6);
  const Z_AVENIDA = RACK_D / 2 + 4.2;

  function rr(ctx, x, y, w, h, r) {
    ctx.beginPath();
    ctx.moveTo(x + r, y);
    ctx.arcTo(x + w, y, x + w, y + h, r);
    ctx.arcTo(x + w, y + h, x, y + h, r);
    ctx.arcTo(x, y + h, x, y, r);
    ctx.arcTo(x, y, x + w, y, r);
    ctx.closePath();
  }

  function textura(canvas, repetir) {
    const t = new THREE.CanvasTexture(canvas);
    t.encoding = THREE.sRGBEncoding;
    t.anisotropy = 8;
    if (repetir) {
      t.wrapS = t.wrapT = THREE.RepeatWrapping;
      t.repeat.set(repetir, repetir);
    }
    return t;
  }

  function tela(w, h) {
    const c = document.createElement('canvas');
    c.width = w;
    c.height = h;
    return [c, c.getContext('2d')];
  }

  // ---------- texturas ----------
  function texPiso(escuro) {
    const [c, x] = tela(512, 512);
    x.fillStyle = escuro ? '#1f2937' : '#c8d1de';
    x.fillRect(0, 0, 512, 512);
    for (let i = 0; i < 6000; i++) {
      x.fillStyle = Math.random() > 0.5 ? 'rgba(255,255,255,0.06)' : 'rgba(15,23,42,0.07)';
      x.fillRect(Math.random() * 512, Math.random() * 512, 2, 2);
    }
    x.strokeStyle = escuro ? '#111827' : '#9aa6b8';
    x.lineWidth = 3;
    x.strokeRect(1.5, 1.5, 509, 509);
    return textura(c, 18);
  }

  function texPapelao() {
    const [c, x] = tela(256, 256);
    x.fillStyle = '#c99d6a';
    x.fillRect(0, 0, 256, 256);
    for (let i = 0; i < 1400; i++) {
      x.fillStyle = Math.random() > 0.5 ? 'rgba(92,56,20,0.07)' : 'rgba(255,240,220,0.07)';
      x.fillRect(Math.random() * 256, Math.random() * 256, 3, 1);
    }
    x.fillStyle = 'rgba(168,121,68,0.75)';
    x.fillRect(112, 0, 32, 256);
    x.fillStyle = '#ffffff';
    rr(x, 20, 150, 70, 46, 4);
    x.fill();
    x.fillStyle = '#0f172a';
    for (let b = 0; b < 12; b++) x.fillRect(28 + b * 5, 160, b % 3 === 0 ? 3 : 1.5, 26);
    x.strokeStyle = '#5c3c1e';
    x.lineWidth = 2;
    x.strokeRect(196, 196, 40, 40);
    x.fillStyle = '#5c3c1e';
    x.font = 'bold 20px sans-serif';
    x.fillText('↑↑', 202, 224);
    return textura(c);
  }

  function texPacote() {
    const [c, x] = tela(256, 128);
    x.fillStyle = '#dde3ea';
    x.fillRect(0, 0, 256, 128);
    x.fillStyle = '#7d8da1';
    x.fillRect(0, 44, 256, 40);
    x.fillStyle = 'rgba(255,255,255,0.35)';
    x.fillRect(18, 0, 22, 128);
    return textura(c);
  }

  function texPlaca(letra, tema, atencao, escuro) {
    const [c, x] = tela(640, 220);
    const g = x.createLinearGradient(0, 0, 0, 220);
    g.addColorStop(0, '#1e293b');
    g.addColorStop(1, '#0f172a');
    x.fillStyle = g;
    rr(x, 12, 12, 616, 196, 22);
    x.fill();
    x.strokeStyle = escuro ? '#334155' : '#475569';
    x.lineWidth = 4;
    x.stroke();
    x.fillStyle = atencao ? '#f59e0b' : '#10b981';
    rr(x, 36, 28, 8, 164, 4);
    x.fill();
    x.fillStyle = 'rgba(255,255,255,0.08)';
    rr(x, 470, 34, 130, 152, 16);
    x.fill();
    x.fillStyle = '#ffffff';
    x.font = '800 92px Inter, system-ui, sans-serif';
    x.textAlign = 'center';
    x.textBaseline = 'middle';
    x.fillText(letra, 535, 114);
    x.textAlign = 'left';
    x.fillStyle = '#94a3b8';
    x.font = '700 22px Inter, system-ui, sans-serif';
    x.fillText('CORREDOR', 64, 68);
    x.fillStyle = '#f8fafc';
    x.font = '700 32px Inter, system-ui, sans-serif';
    x.fillText(cortar(tema || '', 22), 64, 118);
    x.fillStyle = atencao ? '#fbbf24' : '#34d399';
    x.font = '600 20px Inter, system-ui, sans-serif';
    x.fillText(atencao ? '● Precisa de reposição' : '● Tudo em ordem', 64, 164);
    return textura(c);
  }

  function texEtiqueta(sigla, nome, status) {
    const [c, x] = tela(256, 64);
    x.fillStyle = '#ffffff';
    rr(x, 4, 4, 248, 56, 10);
    x.fill();
    x.strokeStyle = '#cbd5e1';
    x.lineWidth = 3;
    x.stroke();
    x.fillStyle = CSS[status] || CSS.livre;
    rr(x, 12, 12, 68, 40, 8);
    x.fill();
    x.fillStyle = '#ffffff';
    x.font = '800 22px Inter, system-ui, sans-serif';
    x.textAlign = 'center';
    x.textBaseline = 'middle';
    x.fillText(sigla, 46, 33);
    x.fillStyle = '#1e293b';
    x.font = '600 17px Inter, system-ui, sans-serif';
    x.textAlign = 'left';
    x.fillText(cortar(nome, 15), 90, 33);
    return textura(c);
  }

  function texNivel(n) {
    const [c, x] = tela(96, 96);
    x.fillStyle = '#1e3a8a';
    rr(x, 8, 8, 80, 80, 14);
    x.fill();
    x.fillStyle = '#93c5fd';
    x.font = '700 18px Inter, system-ui, sans-serif';
    x.textAlign = 'center';
    x.fillText('NÍV', 48, 34);
    x.fillStyle = '#ffffff';
    x.font = '800 34px Inter, system-ui, sans-serif';
    x.fillText(String(n).padStart(2, '0'), 48, 70);
    return textura(c);
  }

  function texSelo(tipo) {
    const [c, x] = tela(128, 128);
    const cor = tipo === 'baixo' ? CSS.alerta : CSS.perigo;
    x.fillStyle = 'rgba(0,0,0,0.22)';
    x.beginPath();
    x.arc(64, 68, 48, 0, Math.PI * 2);
    x.fill();
    x.fillStyle = cor;
    x.beginPath();
    x.arc(64, 62, 48, 0, Math.PI * 2);
    x.fill();
    x.strokeStyle = '#ffffff';
    x.lineWidth = 7;
    x.stroke();
    x.fillStyle = '#ffffff';
    x.strokeStyle = '#ffffff';
    if (tipo === 'validade') {
      x.lineWidth = 6;
      x.beginPath();
      x.arc(64, 62, 24, 0, Math.PI * 2);
      x.stroke();
      x.beginPath();
      x.moveTo(64, 62);
      x.lineTo(64, 46);
      x.moveTo(64, 62);
      x.lineTo(76, 70);
      x.stroke();
    } else {
      x.font = '900 56px Inter, system-ui, sans-serif';
      x.textAlign = 'center';
      x.textBaseline = 'middle';
      x.fillText(tipo === 'baixo' ? '↓' : '!', 64, 64);
    }
    return textura(c);
  }

  function cortar(t, n) {
    if (t.length <= n) return t;
    const p = t.slice(0, n);
    const i = p.lastIndexOf(' ');
    return i > 6 ? p.slice(0, i) : p;
  }

  // ---------- o galpão ----------
  class Galpao {
    constructor(div, dados, aoEvento) {
      this.div = div;
      this.aoEvento = aoEvento;
      this.dados = dados;
      this.escuro = !!dados.escuro;
      this.cache = {};
      this.posicoes = {};
      this.selos = [];
      this.alvos = [];
      this.selecionada = null;
      this.sobre = null;
      this.vivo = true;

      div.style.width = '100%';
      div.style.height = '100%';
      div.style.touchAction = 'none';

      const cena = (this.cena = new THREE.Scene());
      const w = div.clientWidth || 800;
      const h = div.clientHeight || 600;
      this.camera = new THREE.PerspectiveCamera(40, w / h, 0.1, 200);
      const r = (this.renderer = new THREE.WebGLRenderer({ antialias: true, powerPreference: 'high-performance' }));
      const pequeno = Math.min(window.innerWidth, window.innerHeight) < 720;
      r.setPixelRatio(Math.min(window.devicePixelRatio, pequeno ? 1.5 : 2));
      r.setSize(w, h);
      r.shadowMap.enabled = true;
      r.shadowMap.type = THREE.PCFSoftShadowMap;
      r.toneMapping = THREE.ACESFilmicToneMapping;
      r.toneMappingExposure = 1.05;
      r.outputEncoding = THREE.sRGBEncoding;
      r.domElement.style.display = 'block';
      r.domElement.style.width = '100%';
      r.domElement.style.height = '100%';
      div.appendChild(r.domElement);

      // reflexo ambiente sintético (metais, vidro e piso epóxi)
      const pmrem = new THREE.PMREMGenerator(r);
      const ceu = new THREE.Scene();
      ceu.background = new THREE.Color(0xe2e8f0);
      const painel = new THREE.Mesh(new THREE.PlaneGeometry(40, 40), new THREE.MeshBasicMaterial({ color: 0xffffff, side: THREE.DoubleSide }));
      painel.rotation.x = Math.PI / 2;
      painel.position.y = 15;
      ceu.add(painel);
      cena.environment = pmrem.fromScene(ceu).texture;
      pmrem.dispose();

      this.raiox = !!dados.raiox;
      this.rota = dados.rota !== false;

      const ctl = (this.controles = new THREE.OrbitControls(this.camera, r.domElement));
      ctl.enableDamping = true;
      ctl.dampingFactor = 0.06;
      ctl.maxPolarAngle = Math.PI / 2 - 0.03;
      ctl.minDistance = 2.5;
      ctl.maxDistance = 48;
      ctl.screenSpacePanning = true;

      this.luzes();
      this.ambiente();
      this.montar(dados);
      this.focar('geral', true);
      this.eventos();

      this.relogio = new THREE.Clock();
      this.observador = new ResizeObserver(() => this.redimensionar());
      this.observador.observe(div);
      const loop = () => {
        if (!this.vivo) return;
        this.quadro = requestAnimationFrame(loop);
        this.animar();
      };
      loop();
    }

    // ----- luz e ambiente -----
    luzes() {
      const c = this.cena;
      this.hemi = new THREE.HemisphereLight(0xf8fafc, 0x94a3b8, 0.72);
      c.add(this.hemi);
      const sol = new THREE.DirectionalLight(0xffffff, 0.95);
      sol.position.set(14, 26, 18);
      sol.castShadow = true;
      const lado = Math.min(window.innerWidth, window.innerHeight) < 720 ? 1024 : 2048;
      sol.shadow.mapSize.set(lado, lado);
      const s = 22;
      Object.assign(sol.shadow.camera, { near: 2, far: 70, left: -s, right: s, top: s, bottom: -s });
      sol.shadow.bias = -0.0004;
      c.add(sol);
      const contorno = new THREE.DirectionalLight(0xe0f2fe, 0.4);
      contorno.position.set(-15, 14, -18);
      c.add(contorno);
      // holofote que acompanha a posição escolhida
      this.holofote = new THREE.SpotLight(0x38bdf8, 0, 18, Math.PI / 6, 0.5, 1);
      c.add(this.holofote);
      c.add(this.holofote.target);
    }

    ambiente() {
      const c = this.cena;
      this.matPiso = new THREE.MeshStandardMaterial({ map: texPiso(this.escuro), roughness: 0.42, metalness: 0.12 });
      const piso = new THREE.Mesh(new THREE.PlaneGeometry(400, 400), this.matPiso);
      piso.rotation.x = -Math.PI / 2;
      piso.receiveShadow = true;
      c.add(piso);
      this.matParede = new THREE.MeshStandardMaterial({ color: 0xd4dde8, roughness: 0.9 });
      const parede = new THREE.Mesh(new THREE.PlaneGeometry(400, 30), this.matParede);
      parede.position.set(0, 15, Z_PAREDE);
      parede.receiveShadow = true;
      c.add(parede);
      const rodape = new THREE.Mesh(new THREE.BoxGeometry(400, 1.4, 0.12), new THREE.MeshStandardMaterial({ color: 0x1e3a8a, roughness: 0.5 }));
      rodape.position.set(0, 0.7, Z_PAREDE + 0.05);
      c.add(rodape);

      // pilares com proteção amarela; os do meio têm extintor
      const pilar = new THREE.MeshStandardMaterial({ color: 0xc2cddb, roughness: 0.8 });
      const amarelo = new THREE.MeshStandardMaterial({ color: 0xf59e0b, roughness: 0.45 });
      const vermelho = new THREE.MeshStandardMaterial({ color: 0xdc2626, roughness: 0.3, metalness: 0.3 });
      [-17, -5.7, 5.7, 17].forEach((px, i) => {
        const p = new THREE.Mesh(new THREE.BoxGeometry(0.95, 20, 0.95), pilar);
        p.position.set(px, 10, Z_PAREDE + 0.6);
        p.castShadow = true;
        c.add(p);
        const g = new THREE.Mesh(new THREE.BoxGeometry(1.02, 1.25, 1.02), amarelo);
        g.position.set(px, 0.62, Z_PAREDE + 0.6);
        c.add(g);
        if (i === 1 || i === 2) {
          const ext = new THREE.Mesh(new THREE.CylinderGeometry(0.14, 0.14, 0.62, 16), vermelho);
          ext.position.set(px, 1.85, Z_PAREDE + 1.16);
          c.add(ext);
          const placa = new THREE.Mesh(new THREE.BoxGeometry(0.32, 0.32, 0.03), new THREE.MeshBasicMaterial({ color: 0xdc2626 }));
          placa.position.set(px, 2.55, Z_PAREDE + 1.1);
          c.add(placa);
        }
      });

      // duto de climatização no teto
      const duto = new THREE.Mesh(new THREE.CylinderGeometry(0.65, 0.65, 400, 20), new THREE.MeshStandardMaterial({ color: 0x94a3b8, metalness: 0.78, roughness: 0.25 }));
      duto.rotation.z = Math.PI / 2;
      duto.position.set(0, 15, Z_PAREDE / 2);
      c.add(duto);

      // mezanino com guarda-corpo e sala de controle envidraçada
      const mz = new THREE.Group();
      const zm = Z_PAREDE + 2.6;
      const piso2 = new THREE.Mesh(new THREE.BoxGeometry(16, 0.35, 4.5), new THREE.MeshStandardMaterial({ color: 0x334155, metalness: 0.5, roughness: 0.4 }));
      piso2.position.set(0, 6.2, zm);
      mz.add(piso2);
      const trilho = new THREE.MeshStandardMaterial({ color: 0xf59e0b, roughness: 0.35, metalness: 0.3 });
      for (const [y, e] of [[7.35, 0.08], [6.85, 0.06]]) {
        const t = new THREE.Mesh(new THREE.BoxGeometry(16, e, e), trilho);
        t.position.set(0, y, zm + 2.2);
        mz.add(t);
      }
      for (let rx = -7.8; rx <= 7.8; rx += 1.95) {
        const po = new THREE.Mesh(new THREE.BoxGeometry(0.07, 1.15, 0.07), trilho);
        po.position.set(rx, 6.8, zm + 2.2);
        mz.add(po);
      }
      const vidro = new THREE.Mesh(new THREE.BoxGeometry(7.2, 2.8, 3.2), new THREE.MeshPhysicalMaterial({ color: 0xbae6fd, transparent: true, opacity: 0.35, roughness: 0.1, metalness: 0.1 }));
      vidro.position.set(0, 7.75, zm - 0.3);
      mz.add(vidro);
      const tela = new THREE.Mesh(new THREE.PlaneGeometry(2.2, 0.9), new THREE.MeshBasicMaterial({ color: 0x38bdf8 }));
      tela.position.set(0, 7.6, zm + 1.2);
      mz.add(tela);
      c.add(mz);

      // poeira no ar, nos feixes de luz
      const n = 260;
      const pos = new Float32Array(n * 3);
      for (let i = 0; i < n; i++) {
        pos[i * 3] = (Math.random() - 0.5) * 34;
        pos[i * 3 + 1] = 1 + Math.random() * 11;
        pos[i * 3 + 2] = Z_PAREDE / 2 + (Math.random() - 0.5) * 26;
      }
      const gp = new THREE.BufferGeometry();
      gp.setAttribute('position', new THREE.BufferAttribute(pos, 3));
      this.poeira = new THREE.Points(gp, new THREE.PointsMaterial({ color: 0xffffff, size: 0.06, transparent: true, opacity: 0.45 }));
      c.add(this.poeira);

      // rota de separação (linha verde no piso até a estante)
      this.grupoRota = new THREE.Group();
      c.add(this.grupoRota);
      this.aplicarTema();
    }

    aplicarTema() {
      const e = this.escuro;
      const fundo = e ? 0x0b1220 : 0xdbe3ee;
      this.cena.background = new THREE.Color(fundo);
      this.cena.fog = new THREE.FogExp2(fundo, e ? 0.02 : 0.013);
      this.matParede.color.set(e ? 0x1e293b : 0xd4dde8);
      if (this.matPiso.map) this.matPiso.map.dispose();
      this.matPiso.map = texPiso(e);
      this.matPiso.needsUpdate = true;
      this.hemi.intensity = e ? 0.45 : 0.72;
    }

    // ----- materiais e geometrias guardados -----
    mat(nome, f) {
      return this.cache['m:' + nome] || (this.cache['m:' + nome] = f());
    }
    geo(nome, f) {
      return this.cache['g:' + nome] || (this.cache['g:' + nome] = f());
    }

    xCorredor(i) {
      const n = this.dados.corredores.length;
      return (i - (n - 1) / 2) * (RACK_W + CORREDOR);
    }
    yNivel(n) {
      return BASE_Y + n * NIVEL_H;
    }

    // ----- estrutura -----
    montar(dados) {
      if (this.estrutura) {
        this.cena.remove(this.estrutura);
        this.estrutura.traverse((o) => {
          if (o.material && o.material.userData && o.material.userData.propria) {
            if (o.material.map) o.material.map.dispose();
            o.material.dispose();
          }
        });
      }
      const grupo = (this.estrutura = new THREE.Group());
      this.cena.add(grupo);
      this.placas = [];
      const poste = this.mat('poste', () => new THREE.MeshStandardMaterial({ color: 0x1e3a8a, metalness: 0.58, roughness: 0.34 }));
      const laranja = this.mat('laranja', () => new THREE.MeshStandardMaterial({ color: 0xea580c, metalness: 0.35, roughness: 0.42 }));
      const travessa = this.mat('travessa', () => new THREE.MeshStandardMaterial({ color: 0x64748b, metalness: 0.55, roughness: 0.42 }));
      const viga = this.mat('viga', () => new THREE.MeshStandardMaterial({ color: 0x8b97a8, metalness: 0.5, roughness: 0.4 }));
      const deck = this.mat('deck', () => new THREE.MeshStandardMaterial({ color: 0xaab4c2, metalness: 0.45, roughness: 0.5 }));
      const sapata = this.mat('sapata', () => new THREE.MeshStandardMaterial({ color: 0xf59e0b, metalness: 0.4, roughness: 0.5 }));
      const niveis = dados.niveis;
      const altura = BASE_Y + niveis * NIVEL_H + 0.3;

      dados.corredores.forEach((cor, i) => {
        const g = new THREE.Group();
        g.position.x = this.xCorredor(i);
        for (const sx of [-RACK_W / 2, RACK_W / 2]) {
          for (const sz of [-RACK_D / 2, RACK_D / 2]) {
            const p = new THREE.Mesh(this.geo('poste' + altura, () => new THREE.BoxGeometry(0.12, altura, 0.12)), poste);
            p.position.set(sx, altura / 2, sz);
            p.castShadow = true;
            g.add(p);
            const s = new THREE.Mesh(this.geo('sapata', () => new THREE.BoxGeometry(0.24, 0.06, 0.24)), sapata);
            s.position.set(sx, 0.03, sz);
            g.add(s);
          }
          for (let n = 0; n < niveis; n++) {
            const y = this.yNivel(n) + NIVEL_H / 2;
            const hz = new THREE.Mesh(this.geo('trav', () => new THREE.BoxGeometry(0.04, 0.05, RACK_D)), travessa);
            hz.position.set(sx, y, 0);
            g.add(hz);
            const len = Math.hypot(RACK_D, NIVEL_H);
            const dg = new THREE.Mesh(this.geo('diag', () => new THREE.BoxGeometry(0.035, 0.035, len)), travessa);
            dg.position.set(sx, this.yNivel(n) + NIVEL_H / 2, 0);
            dg.rotation.x = (n % 2 ? 1 : -1) * Math.atan2(NIVEL_H, RACK_D);
            g.add(dg);
          }
        }
        for (let n = 0; n <= niveis; n++) {
          const y = this.yNivel(n);
          const d = new THREE.Mesh(this.geo('deck', () => new THREE.BoxGeometry(RACK_W - 0.1, 0.05, RACK_D - 0.04)), deck);
          d.position.set(0, y, 0);
          d.receiveShadow = true;
          d.castShadow = true;
          g.add(d);
          for (const z of [-RACK_D / 2, RACK_D / 2]) {
            const v = new THREE.Mesh(this.geo('viga', () => new THREE.BoxGeometry(RACK_W, 0.12, 0.07)), viga);
            v.position.set(0, y - 0.02, z);
            g.add(v);
          }
          if (n < niveis) {
            const tag = new THREE.Mesh(this.geo('tagniv', () => new THREE.PlaneGeometry(0.26, 0.26)), this.mat('niv' + (n + 1), () => new THREE.MeshBasicMaterial({ map: texNivel(n + 1) })));
            tag.position.set(-RACK_W / 2, y + 0.36, RACK_D / 2 + 0.07);
            g.add(tag);
          }
        }
        // placa pendurada
        const matPlaca = new THREE.MeshStandardMaterial({ map: texPlaca(cor.letra, cor.tema, false, this.escuro), roughness: 0.35, metalness: 0.2 });
        matPlaca.userData.propria = true;
        const placa = new THREE.Mesh(this.geo('placa', () => new THREE.BoxGeometry(3.0, 1.03, 0.12)), matPlaca);
        placa.position.set(0, altura + 1.0, RACK_D / 2 - 0.1);
        placa.castShadow = true;
        g.add(placa);
        for (const cx of [-1.1, 1.1]) {
          const cabo = new THREE.Mesh(this.geo('cabo', () => new THREE.CylinderGeometry(0.012, 0.012, 6)), poste);
          cabo.position.set(cx, altura + 4.5, RACK_D / 2 - 0.1);
          g.add(cabo);
        }
        // módulos de fundo: mesma estante, vigas laranja, só para profundidade
        for (let m = 1; m <= MODULOS_FUNDO; m++) {
          const zm = -m * PASSO_MODULO;
          for (const sx of [-RACK_W / 2, RACK_W / 2]) {
            for (const sz of [zm - RACK_D / 2, zm + RACK_D / 2]) {
              const p = new THREE.Mesh(this.geo('poste' + altura, () => new THREE.BoxGeometry(0.12, altura, 0.12)), poste);
              p.position.set(sx, altura / 2, sz);
              p.castShadow = true;
              g.add(p);
            }
          }
          for (let n = 0; n <= niveis; n++) {
            const y = this.yNivel(n);
            const d = new THREE.Mesh(this.geo('deck', () => new THREE.BoxGeometry(RACK_W - 0.1, 0.05, RACK_D - 0.04)), deck);
            d.position.set(0, y, zm);
            d.receiveShadow = true;
            g.add(d);
            const v = new THREE.Mesh(this.geo('viga', () => new THREE.BoxGeometry(RACK_W, 0.12, 0.07)), laranja);
            v.position.set(0, y - 0.02, zm + RACK_D / 2);
            g.add(v);
          }
        }
        // faixa amarela no piso, dos dois lados do corredor, por toda a profundidade
        const faixa = this.mat('faixa', () => new THREE.MeshBasicMaterial({ color: 0xf59e0b, transparent: true, opacity: 0.7 }));
        const comp = RACK_D / 2 + 6 - Z_PAREDE;
        for (const fx of [-RACK_W / 2 - 0.55, RACK_W / 2 + 0.55]) {
          const f = new THREE.Mesh(this.geo('faixa' + comp, () => new THREE.PlaneGeometry(0.14, comp)), faixa);
          f.rotation.x = -Math.PI / 2;
          f.position.set(fx, 0.012, (RACK_D / 2 + 6 + Z_PAREDE) / 2);
          g.add(f);
        }
        // luminárias com feixe de luz sobre o corredor
        const caixa = this.mat('luminaria', () => new THREE.MeshStandardMaterial({ color: 0x1e293b, metalness: 0.5 }));
        const brilho = this.mat('brilho', () => new THREE.MeshBasicMaterial({ color: 0xffffff }));
        const cone = this.mat('cone', () => new THREE.MeshBasicMaterial({ color: 0xffffff, transparent: true, opacity: 0.035, depthWrite: false, side: THREE.DoubleSide }));
        for (let zl = 2; zl > Z_PAREDE + 3; zl -= 6) {
          const lg = new THREE.Group();
          lg.add(new THREE.Mesh(this.geo('lumC', () => new THREE.BoxGeometry(0.5, 0.15, 2.5)), caixa));
          const dif = new THREE.Mesh(this.geo('lumD', () => new THREE.PlaneGeometry(0.42, 2.4)), brilho);
          dif.rotation.x = Math.PI / 2;
          dif.position.y = -0.08;
          lg.add(dif);
          const feixe = new THREE.Mesh(this.geo('feixe', () => new THREE.ConeGeometry(2.6, 8.5, 16, 1, true)), cone);
          feixe.position.y = -4.3;
          lg.add(feixe);
          lg.position.set(0, 12.6, zl);
          g.add(lg);
        }
        grupo.add(g);
        this.placas.push({ mat: matPlaca, cor });
      });
      this.preencher(dados);
    }

    atualizar(dados) {
      const mudouEstrutura =
        dados.niveis !== this.dados.niveis ||
        dados.corredores.length !== this.dados.corredores.length ||
        dados.corredores.some((c, i) => c.letra !== this.dados.corredores[i].letra || c.tema !== this.dados.corredores[i].tema);
      this.dados = dados;
      if (!!dados.escuro !== this.escuro) {
        this.escuro = !!dados.escuro;
        this.aplicarTema();
      }
      this.raiox = !!dados.raiox;
      this.rota = dados.rota !== false;
      if (mudouEstrutura) this.montar(dados);
      else this.preencher(dados);
    }

    // ----- o que tem em cada posição -----
    preencher(dados) {
      for (const k in this.posicoes) {
        const g = this.posicoes[k];
        this.cena.remove(g);
        g.traverse((o) => {
          if (o.material && o.material.userData && o.material.userData.propria) {
            if (o.material.map) o.material.map.dispose();
            o.material.dispose();
          }
        });
      }
      this.posicoes = {};
      this.selos = [];
      this.alvos = [];
      const atencao = {};
      for (const p of dados.posicoes) {
        if (p.status === 'alerta' || p.status === 'perigo') atencao[p.c] = true;
        this.posicao(p);
      }
      this.placas.forEach((pl, i) => {
        if (pl.mat.map) pl.mat.map.dispose();
        pl.mat.map = texPlaca(pl.cor.letra, pl.cor.tema, !!atencao[i], this.escuro);
        pl.mat.needsUpdate = true;
      });
      this.marcar();
      this.guiar();
    }

    posicao(p) {
      const g = new THREE.Group();
      g.position.set(this.xCorredor(p.c), this.yNivel(p.n), 0);
      const chave = p.c + ':' + p.n;
      g.userData.chave = chave;

      // área de clique
      const alvo = new THREE.Mesh(this.geo('alvo', () => new THREE.BoxGeometry(RACK_W - 0.14, NIVEL_H - 0.12, RACK_D)), this.mat('invisivel', () => new THREE.MeshBasicMaterial({ visible: false })));
      alvo.position.y = NIVEL_H / 2;
      alvo.userData.chave = chave;
      g.add(alvo);
      this.alvos.push(alvo);

      if (p.status !== 'livre') {
        // etiqueta na viga
        const m = new THREE.MeshBasicMaterial({ map: texEtiqueta(p.sigla, p.nome, p.status), transparent: true });
        m.userData.propria = true;
        const et = new THREE.Mesh(this.geo('etq', () => new THREE.PlaneGeometry(1.3, 0.32)), m);
        et.position.set(0, -0.02, RACK_D / 2 + 0.045);
        g.add(et);
        // luz de separação na viga quando falta
        if (p.status === 'alerta' || p.status === 'perigo') {
          const luz = new THREE.Mesh(
            this.geo('led', () => new THREE.BoxGeometry(RACK_W - 0.2, 0.025, 0.02)),
            this.mat('led' + p.status, () => new THREE.MeshStandardMaterial({ color: COR[p.status], emissive: COR[p.status], emissiveIntensity: 0.9 })),
          );
          luz.position.set(0, 0.05, RACK_D / 2 + 0.05);
          g.add(luz);
        }
        // fundo da estante sempre abastecido (profundidade); não entra na leitura
        // com muitos corredores o fundo fica só com a estrutura (desempenho)
        for (let m = 1; m <= (this.dados.corredores.length > 8 ? 0 : MODULOS_FUNDO); m++) {
          const fundo = new THREE.Group();
          fundo.position.z = -m * PASSO_MODULO;
          this.volumes(fundo, Object.assign({}, p, { volumes: 5, sigla: p.sigla + m }));
          g.add(fundo);
        }
        if (this.raiox) {
          const calor = new THREE.Mesh(
            this.geo('calor', () => new THREE.BoxGeometry(RACK_W - 0.28, NIVEL_H - 0.22, RACK_D - 0.28)),
            this.mat('calor' + p.status, () => new THREE.MeshBasicMaterial({ color: COR[p.status], transparent: true, opacity: p.status === 'ok' ? 0.16 : 0.38, depthWrite: false })),
          );
          calor.position.y = NIVEL_H / 2;
          g.add(calor);
        }
        if (p.volumes > 0) this.volumes(g, p);
        else {
          const zona = new THREE.Mesh(this.geo('zona', () => new THREE.PlaneGeometry(RACK_W - 0.5, RACK_D - 0.4)), this.mat('zona', () => new THREE.MeshBasicMaterial({ color: 0xef4444, transparent: true, opacity: 0.2 })));
          zona.rotation.x = -Math.PI / 2;
          zona.position.y = 0.03;
          g.add(zona);
        }
        if (p.selo) {
          const s = new THREE.Sprite(this.mat('selo' + p.selo, () => new THREE.SpriteMaterial({ map: texSelo(p.selo), depthTest: false })));
          s.scale.set(0.5, 0.5, 0.5);
          s.position.set(RACK_W / 2 - 0.3, NIVEL_H - 0.35, RACK_D / 2 + 0.1);
          s.renderOrder = 10;
          g.add(s);
          this.selos.push({ s, base: s.position.y, fase: p.n * 1.1 + p.c });
        }
      }
      if (this.raiox) this.transparente(g);
      this.cena.add(g);
      this.posicoes[chave] = g;
    }

    // raio-x: os volumes ficam translúcidos para ver o bloco de cor da situação
    transparente(obj) {
      obj.traverse((o) => {
        if (!o.isMesh || !o.material || o.material.visible === false || o.userData.chave) return;
        if (o.material.userData && o.material.userData.raiox) return;
        if (o.geometry === this.cache['g:calor'] || o.geometry === this.cache['g:etq']) return;
        const k = 'm:rx:' + o.material.uuid;
        if (!this.cache[k]) {
          const m = o.material.clone();
          m.transparent = true;
          m.opacity = 0.28;
          m.depthWrite = false;
          m.userData = { raiox: true };
          this.cache[k] = m;
        }
        o.material = this.cache[k];
        o.castShadow = false;
      });
    }

    // holofote e a linha verde no piso até a posição escolhida
    guiar() {
      while (this.grupoRota.children.length) {
        const o = this.grupoRota.children[0];
        this.grupoRota.remove(o);
        if (o.geometry) o.geometry.dispose();
      }
      this.anel = null;
      const ch = this.selecionada;
      if (!ch || !this.posicoes[ch]) {
        this.holofote.intensity = 0;
        return;
      }
      const [c, n] = ch.split(':').map(Number);
      const x = this.xCorredor(c);
      const y = this.yNivel(n);
      this.holofote.intensity = 1.4;
      this.holofote.position.set(x, y + 4.5, RACK_D / 2 + 5.5);
      this.holofote.target.position.set(x, y + 0.6, 0);
      if (!this.rota) return;
      const verde = this.mat('rota', () => new THREE.MeshBasicMaterial({ color: 0x10b981, transparent: true, opacity: 0.78 }));
      const frente = RACK_D / 2 + 0.7;
      const a = new THREE.Mesh(new THREE.PlaneGeometry(Math.abs(x) + 0.2, 0.18), verde);
      a.rotation.x = -Math.PI / 2;
      a.position.set(x / 2, 0.025, Z_AVENIDA);
      const b = new THREE.Mesh(new THREE.PlaneGeometry(0.18, Z_AVENIDA - frente), verde);
      b.rotation.x = -Math.PI / 2;
      b.position.set(x, 0.025, (Z_AVENIDA + frente) / 2);
      const anel = new THREE.Mesh(new THREE.RingGeometry(0.35, 0.52, 24), this.mat('anel', () => new THREE.MeshBasicMaterial({ color: 0x10b981, side: THREE.DoubleSide, transparent: true })));
      anel.rotation.x = -Math.PI / 2;
      anel.position.set(x, 0.03, frente);
      this.anel = anel;
      this.grupoRota.add(a, b, anel);
    }

    // Os volumes seguem um padrão visual (não a quantidade):
    // 5 tudo certo, 3 diminuindo, 2 atenção, 1 acabando. Com 3 ou mais, as
    // fileiras de trás também ficam cheias.
    volumes(g, p) {
      if (this.dados.corredores.length > 12) {
        const sem = new THREE.Group();
        this.volumesSemSombra(sem, p);
        g.add(sem);
        return;
      }
      this.volumesSemSombra(g, p);
    }

    volumesSemSombra(g, p) {
      const muitos = this.dados.corredores.length > 12;
      const antes = g.children.length;
      this.colocar(g, p);
      if (muitos) for (let i = antes; i < g.children.length; i++) g.children[i].traverse((o) => (o.castShadow = false));
    }

    colocar(g, p) {
      const f = FORMAS[p.forma] || FORMAS.caixa;
      const n = Math.max(1, Math.min(5, p.volumes));
      const fileiras = n >= 3 ? Math.max(1, Math.floor((RACK_D - 0.2) / f.fundo)) : 1;
      const semente = [...String(p.sigla)].reduce((a, ch) => (a * 31 + ch.charCodeAt(0)) & 0xffff, 7);
      if (p.forma === 'pneu') {
        const pilhas = n <= 3 ? [n] : [3, n - 3];
        pilhas.forEach((k, i) => {
          for (let z = 0; z < fileiras; z++) {
            for (let a = 0; a < k; a++) {
              const pn = f.criar(this, 0);
              pn.position.set((i - (pilhas.length - 1) / 2) * 1.0, 0.04 + a * 0.24 + 0.12, RACK_D / 2 - 0.5 - z * f.fundo);
              g.add(pn);
            }
          }
        });
        return;
      }
      for (let z = 0; z < fileiras; z++) {
        for (let i = 0; i < n; i++) {
          const v = f.criar(this, (semente >> (i + z)) % 3);
          const x = (i - (n - 1) / 2) * VAGA;
          v.position.set(x, 0.03, RACK_D / 2 - f.fundo / 2 - 0.08 - z * f.fundo);
          v.rotation.y = (((semente >> (i * 2 + z)) % 5) - 2) * 0.012;
          g.add(v);
        }
      }
    }

    // ----- câmera -----
    focar(alvo, imediato) {
      let pos, olhar;
      const n = this.dados.corredores.length;
      const lado = (x) => (x < 0 ? 1 : -1);
      if (alvo === 'geral') {
        const larg = n * (RACK_W + CORREDOR);
        const alt = BASE_Y + this.dados.niveis * NIVEL_H;
        pos = new THREE.Vector3(0, Math.max(7.6, alt * 0.85), Math.max(18, larg * 1.05 + 2, alt * 2.4));
        olhar = new THREE.Vector3(0, Math.max(3.8, alt * 0.5), -1.5);
        this.centro = olhar.clone();
      } else if (alvo.startsWith('corredor:')) {
        const x = this.xCorredor(+alvo.split(':')[1]);
        pos = new THREE.Vector3(x + 3.4 * lado(x), 4.4, 10.2);
        olhar = new THREE.Vector3(x, 3.6, -1.5);
      } else if (alvo.startsWith('posicao:')) {
        const [c, nv] = alvo.split(':')[1].split('_').map(Number);
        const x = this.xCorredor(c);
        const y = this.yNivel(nv) + NIVEL_H / 2;
        pos = new THREE.Vector3(x + 2.4 * lado(x), y + 0.9, RACK_D / 2 + 5.2);
        olhar = new THREE.Vector3(x, y, 0);
      } else return;
      if (imediato) {
        this.camera.position.copy(pos);
        this.controles.target.copy(olhar);
        this.controles.update();
        // entrada: começa de longe e de lado
        this.camera.position.add(new THREE.Vector3(-10, 4, 10));
      }
      this.destinoPos = pos;
      this.destinoOlhar = olhar;
    }

    selecionar(chave) {
      this.selecionada = chave;
      this.marcar();
      this.guiar();
    }

    marcar() {
      if (this.moldura) {
        this.moldura.parent && this.moldura.parent.remove(this.moldura);
        this.moldura = null;
      }
      if (this.molduraSobre) {
        this.molduraSobre.parent && this.molduraSobre.parent.remove(this.molduraSobre);
        this.molduraSobre = null;
      }
      const caixa = this.geo('moldura', () => new THREE.EdgesGeometry(new THREE.BoxGeometry(RACK_W - 0.1, NIVEL_H - 0.08, RACK_D + 0.06)));
      if (this.selecionada && this.posicoes[this.selecionada]) {
        this.moldura = new THREE.LineSegments(caixa, this.mat('linhaSel', () => new THREE.LineBasicMaterial({ color: 0x10b981 })));
        this.moldura.position.y = NIVEL_H / 2;
        this.posicoes[this.selecionada].add(this.moldura);
      }
      if (this.sobre && this.sobre !== this.selecionada && this.posicoes[this.sobre]) {
        this.molduraSobre = new THREE.LineSegments(caixa, this.mat('linhaSobre', () => new THREE.LineBasicMaterial({ color: 0xffffff, transparent: true, opacity: 0.8 })));
        this.molduraSobre.position.y = NIVEL_H / 2;
        this.posicoes[this.sobre].add(this.molduraSobre);
      }
    }

    // ----- eventos -----
    eventos() {
      const el = this.renderer.domElement;
      this.raio = new THREE.Raycaster();
      this.ponteiro = new THREE.Vector2();
      let inicio = null;
      const ponto = (e) => {
        const r = el.getBoundingClientRect();
        this.ponteiro.x = ((e.clientX - r.left) / r.width) * 2 - 1;
        this.ponteiro.y = -((e.clientY - r.top) / r.height) * 2 + 1;
        this.raio.setFromCamera(this.ponteiro, this.camera);
        const hit = this.raio.intersectObjects(this.alvos)[0];
        return hit ? hit.object.userData.chave : null;
      };
      this.aoBaixar = (e) => {
        inicio = { x: e.clientX, y: e.clientY };
        this.destinoPos = null;
      };
      this.aoSoltar = (e) => {
        if (!inicio || Math.hypot(e.clientX - inicio.x, e.clientY - inicio.y) > 6) return;
        const chave = ponto(e);
        if (chave) this.aoEvento('clique', chave);
        else this.aoEvento('fundo', '');
      };
      let pendente = false;
      this.aoMover = (e) => {
        if (pendente) return;
        pendente = true;
        requestAnimationFrame(() => {
          pendente = false;
          const chave = ponto(e);
          el.style.cursor = chave ? 'pointer' : 'grab';
          if (chave !== this.sobre) {
            this.sobre = chave;
            this.marcar();
            this.aoEvento('sobre', chave || '');
          }
        });
      };
      // andar com WASD ou setas, só com o mouse em cima da cena
      this.aoTecla = (e) => {
        if (!this.mouseDentro) return;
        const passo = 0.75;
        const k = e.key.toLowerCase();
        let dx = 0;
        let dz = 0;
        if (k === 'w' || k === 'arrowup') dz = -passo;
        else if (k === 's' || k === 'arrowdown') dz = passo;
        else if (k === 'a' || k === 'arrowleft') dx = -passo;
        else if (k === 'd' || k === 'arrowright') dx = passo;
        else return;
        e.preventDefault();
        this.destinoPos = null;
        this.camera.position.x += dx;
        this.camera.position.z += dz;
        this.controles.target.x += dx;
        this.controles.target.z += dz;
      };
      window.addEventListener('keydown', this.aoTecla);
      this.aoEntrar = () => (this.mouseDentro = true);
      el.addEventListener('pointerenter', this.aoEntrar);
      this.aoSair = () => {
        this.mouseDentro = false;
        if (this.sobre) {
          this.sobre = null;
          this.marcar();
          this.aoEvento('sobre', '');
        }
      };
      el.addEventListener('pointerdown', this.aoBaixar);
      el.addEventListener('pointerup', this.aoSoltar);
      el.addEventListener('pointermove', this.aoMover);
      el.addEventListener('pointerleave', this.aoSair);
      // tirar o zoom com a roda: a cena volta aos poucos para o centro do galpão
      this.centro = this.centro || new THREE.Vector3(0, 3.8, -1.5);
      this.recentrar = 0;
      this.aoRoda = (e) => {
        if (e.deltaY > 0) {
          this.destinoPos = null;
          this.recentrar = 14;
        }
      };
      el.addEventListener('wheel', this.aoRoda, { passive: true });
    }

    redimensionar() {
      const w = this.div.clientWidth;
      const h = this.div.clientHeight;
      if (!w || !h) return;
      this.camera.aspect = w / h;
      this.camera.updateProjectionMatrix();
      this.renderer.setSize(w, h);
    }

    animar() {
      const t = this.relogio.getElapsedTime();
      for (const b of this.selos) b.s.position.y = b.base + Math.sin(t * 3.2 + b.fase) * 0.05;
      if (this.poeira) this.poeira.position.y = Math.sin(t * 0.4) * 0.25;
      if (this.anel) {
        const s = 1 + Math.sin(t * 4) * 0.12;
        this.anel.scale.set(s, s, s);
      }
      if (this.recentrar > 0) {
        this.recentrar--;
        const ctl = this.controles;
        const passo = this.centro.clone().sub(ctl.target).multiplyScalar(0.09);
        ctl.target.add(passo);
        this.camera.position.add(passo);
        // longe o bastante: alinha a câmera de frente para o meio do galpão
        const longe = this.camera.position.distanceTo(ctl.target) > 16;
        if (longe) this.camera.position.x += (ctl.target.x - this.camera.position.x) * 0.08;
      }
      if (this.destinoPos) {
        this.camera.position.lerp(this.destinoPos, 0.07);
        this.controles.target.lerp(this.destinoOlhar, 0.07);
        if (this.camera.position.distanceTo(this.destinoPos) < 0.05) this.destinoPos = null;
      }
      this.controles.update();
      this.renderer.render(this.cena, this.camera);
    }

    destruir() {
      this.vivo = false;
      cancelAnimationFrame(this.quadro);
      this.observador.disconnect();
      const el = this.renderer.domElement;
      el.removeEventListener('pointerdown', this.aoBaixar);
      el.removeEventListener('pointerup', this.aoSoltar);
      el.removeEventListener('pointermove', this.aoMover);
      el.removeEventListener('pointerleave', this.aoSair);
      el.removeEventListener('pointerenter', this.aoEntrar);
      el.removeEventListener('wheel', this.aoRoda);
      window.removeEventListener('keydown', this.aoTecla);
      this.controles.dispose();
      this.cena.traverse((o) => {
        if (o.geometry) o.geometry.dispose();
        if (o.material) {
          if (o.material.map) o.material.map.dispose();
          o.material.dispose();
        }
      });
      this.renderer.dispose();
      el.remove();
    }
  }

  // ---------- as formas ----------
  // fundo = profundidade de cada volume (quantas fileiras cabem na estante)
  const FORMAS = {
    caixa: {
      fundo: 0.62,
      criar(gp, tom) {
        const h = 0.42 + tom * 0.06;
        const m = gp.mat('papelao', () => new THREE.MeshStandardMaterial({ map: texPapelao(), roughness: 0.65 }));
        const b = new THREE.Mesh(gp.geo('caixa' + tom, () => new THREE.BoxGeometry(0.56, h, 0.56).translate(0, h / 2, 0)), m);
        b.castShadow = true;
        b.receiveShadow = true;
        return b;
      },
    },
    urna: {
      fundo: 2.2,
      criar(gp, tom) {
        const cores = [0x8a5a2e, 0x5e3a1d, 0xece8df];
        const g = new THREE.Group();
        const forma = (w, l) => {
          const s = new THREE.Shape();
          s.moveTo(-w * 0.33, -l / 2);
          s.lineTo(w * 0.33, -l / 2);
          s.lineTo(w / 2, -l / 2 + l * 0.27);
          s.lineTo(w * 0.36, l / 2);
          s.lineTo(-w * 0.36, l / 2);
          s.lineTo(-w / 2, -l / 2 + l * 0.27);
          s.closePath();
          return s;
        };
        const madeira = gp.mat('urna' + tom, () => new THREE.MeshPhysicalMaterial({ color: cores[tom], roughness: 0.38, clearcoat: 0.8, clearcoatRoughness: 0.25 }));
        const corpo = new THREE.Mesh(gp.geo('urnaCorpo', () => new THREE.ExtrudeGeometry(forma(0.58, 2.0), { depth: 0.34, bevelEnabled: true, bevelSize: 0.015, bevelThickness: 0.015, bevelSegments: 2 }).rotateX(-Math.PI / 2)), madeira);
        corpo.castShadow = true;
        corpo.receiveShadow = true;
        g.add(corpo);
        const tampa = new THREE.Mesh(
          gp.geo('urnaTampa', () => new THREE.ExtrudeGeometry(forma(0.5, 1.88), { depth: 0.07, bevelEnabled: true, bevelSize: 0.02, bevelThickness: 0.02, bevelSegments: 3 }).rotateX(-Math.PI / 2).translate(0, 0.35, 0)),
          gp.mat('urnaTampa' + tom, () => new THREE.MeshPhysicalMaterial({ color: new THREE.Color(cores[tom]).multiplyScalar(tom === 2 ? 0.95 : 1.15), roughness: 0.3, clearcoat: 1 })),
        );
        tampa.castShadow = true;
        g.add(tampa);
        const metal = gp.mat('dourado', () => new THREE.MeshStandardMaterial({ color: 0xc9a24a, metalness: 0.85, roughness: 0.25 }));
        for (const lado of [-1, 1]) {
          const alca = new THREE.Mesh(gp.geo('alca', () => new THREE.CylinderGeometry(0.018, 0.018, 1.1, 8).rotateX(Math.PI / 2)), metal);
          alca.position.set(lado * 0.3, 0.17, 0.15);
          g.add(alca);
        }
        g.position.z = 0;
        return g;
      },
    },
    pote: {
      fundo: 0.55,
      criar(gp, tom) {
        const cores = [0x9c7b4b, 0x5f6f80, 0xe7e3db];
        const pts = [
          [0, 0], [0.13, 0], [0.12, 0.03], [0.17, 0.12], [0.2, 0.24], [0.18, 0.36], [0.11, 0.42], [0.1, 0.45],
        ].map(([r, y]) => new THREE.Vector2(r, y));
        const mat = gp.mat('pote' + tom, () => new THREE.MeshPhysicalMaterial({ color: cores[tom], metalness: tom === 0 ? 0.7 : 0.1, roughness: tom === 0 ? 0.3 : 0.25, clearcoat: 0.6 }));
        const g = new THREE.Group();
        const corpo = new THREE.Mesh(gp.geo('pote', () => new THREE.LatheGeometry(pts, 28)), mat);
        corpo.castShadow = true;
        g.add(corpo);
        const tampa = new THREE.Mesh(gp.geo('poteTampa', () => new THREE.SphereGeometry(0.11, 20, 10, 0, Math.PI * 2, 0, Math.PI / 2).translate(0, 0.45, 0)), mat);
        g.add(tampa);
        const pega = new THREE.Mesh(gp.geo('potePega', () => new THREE.SphereGeometry(0.03, 10, 8).translate(0, 0.57, 0)), mat);
        g.add(pega);
        return g;
      },
    },
    vela: {
      fundo: 0.34,
      criar(gp) {
        const g = new THREE.Group();
        const branca = gp.mat('vela', () => new THREE.MeshStandardMaterial({ color: 0xf6f2e8, roughness: 0.55 }));
        const faixa = gp.mat('velaFaixa', () => new THREE.MeshStandardMaterial({ color: 0xb63a3a, roughness: 0.5 }));
        const pavio = gp.mat('pavio', () => new THREE.MeshStandardMaterial({ color: 0x222222 }));
        for (const dx of [-0.12, 0.12]) {
          const c = new THREE.Mesh(gp.geo('velaC', () => new THREE.CylinderGeometry(0.1, 0.1, 0.44, 18).translate(0, 0.22, 0)), branca);
          c.position.x = dx;
          c.castShadow = true;
          g.add(c);
          const f = new THREE.Mesh(gp.geo('velaF', () => new THREE.CylinderGeometry(0.102, 0.102, 0.1, 18).translate(0, 0.24, 0)), faixa);
          f.position.x = dx;
          g.add(f);
          const p = new THREE.Mesh(gp.geo('velaP', () => new THREE.CylinderGeometry(0.008, 0.008, 0.05).translate(0, 0.465, 0)), pavio);
          p.position.x = dx;
          g.add(p);
        }
        return g;
      },
    },
    frasco: {
      fundo: 0.48,
      criar(gp) {
        const g = new THREE.Group();
        const vidro = gp.mat('vidro', () => new THREE.MeshPhysicalMaterial({ color: 0x92400e, roughness: 0.12, metalness: 0.05, transparent: true, opacity: 0.86, clearcoat: 1, clearcoatRoughness: 0.1 }));
        const liquido = gp.mat('liquido', () => new THREE.MeshStandardMaterial({ color: 0x451a03, roughness: 0.2 }));
        const rotulo = gp.mat('rotulo', () => new THREE.MeshStandardMaterial({ color: 0xf8fafc, roughness: 0.45 }));
        const tampa = gp.mat('tampa', () => new THREE.MeshStandardMaterial({ color: 0x0f172a, roughness: 0.35 }));
        for (const dx of [-0.13, 0.13]) {
          const l = new THREE.Mesh(gp.geo('liq', () => new THREE.CylinderGeometry(0.095, 0.1, 0.26, 12).translate(0, 0.15, 0)), liquido);
          const v = new THREE.Mesh(gp.geo('vid', () => new THREE.CylinderGeometry(0.11, 0.115, 0.36, 16).translate(0, 0.18, 0)), vidro);
          const r = new THREE.Mesh(gp.geo('rot', () => new THREE.CylinderGeometry(0.112, 0.112, 0.15, 16).translate(0, 0.17, 0)), rotulo);
          const t = new THREE.Mesh(gp.geo('tam', () => new THREE.CylinderGeometry(0.055, 0.06, 0.08, 12).translate(0, 0.4, 0)), tampa);
          for (const m of [l, v, r, t]) {
            m.position.x = dx;
            g.add(m);
          }
          v.castShadow = true;
        }
        return g;
      },
    },
    galao: {
      fundo: 0.46,
      criar(gp) {
        const g = new THREE.Group();
        const branco = gp.mat('galao', () => new THREE.MeshStandardMaterial({ color: 0xeef1f4, roughness: 0.5 }));
        const azul = gp.mat('galaoTampa', () => new THREE.MeshStandardMaterial({ color: 0x3b5b86, roughness: 0.4 }));
        const corpo = new THREE.Mesh(gp.geo('galaoC', () => new THREE.BoxGeometry(0.42, 0.44, 0.32).translate(0, 0.22, 0)), branco);
        corpo.castShadow = true;
        g.add(corpo);
        const alca = new THREE.Mesh(gp.geo('galaoA', () => new THREE.TorusGeometry(0.07, 0.018, 8, 16, Math.PI).translate(0.08, 0.44, 0)), branco);
        g.add(alca);
        const tampa = new THREE.Mesh(gp.geo('galaoT', () => new THREE.CylinderGeometry(0.04, 0.04, 0.06, 12).translate(-0.12, 0.47, 0)), azul);
        g.add(tampa);
        const rot = new THREE.Mesh(gp.geo('galaoR', () => new THREE.PlaneGeometry(0.3, 0.2).translate(0, 0.22, 0.161)), gp.mat('galaoRot', () => new THREE.MeshStandardMaterial({ color: 0xdce6f2 })));
        g.add(rot);
        return g;
      },
    },
    pacote: {
      fundo: 0.6,
      criar(gp, tom) {
        const h = 0.26 + tom * 0.05;
        const m = gp.mat('pacote', () => new THREE.MeshStandardMaterial({ map: texPacote(), roughness: 0.35 }));
        const b = new THREE.Mesh(gp.geo('pacote' + tom, () => new THREE.BoxGeometry(0.56, h, 0.5).translate(0, h / 2, 0)), m);
        b.castShadow = true;
        return b;
      },
    },
    saco: {
      fundo: 0.6,
      criar(gp) {
        const g = new THREE.Group();
        const kraft = gp.mat('saco', () => new THREE.MeshStandardMaterial({ color: 0xe6dcc4, roughness: 0.85 }));
        const s = new THREE.Mesh(gp.geo('sacoC', () => new THREE.SphereGeometry(0.3, 20, 14).scale(0.92, 0.8, 0.85).translate(0, 0.24, 0)), kraft);
        s.castShadow = true;
        g.add(s);
        const boca = new THREE.Mesh(gp.geo('sacoB', () => new THREE.CylinderGeometry(0.04, 0.1, 0.12, 12).translate(0, 0.5, 0)), kraft);
        g.add(boca);
        const amarra = new THREE.Mesh(gp.geo('sacoA', () => new THREE.TorusGeometry(0.05, 0.012, 6, 14).rotateX(Math.PI / 2).translate(0, 0.5, 0)), gp.mat('amarra', () => new THREE.MeshStandardMaterial({ color: 0x8b6a3e })));
        g.add(amarra);
        return g;
      },
    },
    pneu: {
      fundo: 0.95,
      criar(gp) {
        const g = new THREE.Group();
        const borracha = gp.mat('borracha', () => new THREE.MeshStandardMaterial({ color: 0x1f2125, roughness: 0.85 }));
        const t = new THREE.Mesh(gp.geo('pneu', () => new THREE.TorusGeometry(0.3, 0.12, 14, 28).rotateX(Math.PI / 2)), borracha);
        t.castShadow = true;
        g.add(t);
        const aro = new THREE.Mesh(gp.geo('aro', () => new THREE.CylinderGeometry(0.2, 0.2, 0.16, 24)), gp.mat('aro', () => new THREE.MeshStandardMaterial({ color: 0x9aa3ad, metalness: 0.8, roughness: 0.3 })));
        g.add(aro);
        return g;
      },
    },
    vaso: {
      fundo: 0.7,
      criar(gp) {
        const g = new THREE.Group();
        const barro = gp.mat('barro', () => new THREE.MeshStandardMaterial({ color: 0xb45309, roughness: 0.72 }));
        const vaso = new THREE.Mesh(gp.geo('vaso', () => new THREE.CylinderGeometry(0.22, 0.15, 0.3, 16).translate(0, 0.15, 0)), barro);
        vaso.castShadow = true;
        g.add(vaso);
        const borda = new THREE.Mesh(gp.geo('borda', () => new THREE.CylinderGeometry(0.24, 0.24, 0.05, 16).translate(0, 0.3, 0)), barro);
        g.add(borda);
        const folha = new THREE.Mesh(gp.geo('folha', () => new THREE.DodecahedronGeometry(0.25, 1).translate(0, 0.45, 0)), gp.mat('folha', () => new THREE.MeshStandardMaterial({ color: 0x15803d, roughness: 0.75 })));
        folha.castShadow = true;
        g.add(folha);
        const flor = gp.mat('flor', () => new THREE.MeshStandardMaterial({ color: 0xffffff, emissive: 0xfef08a, emissiveIntensity: 0.18 }));
        for (const [x, y, z] of [[-0.11, 0.62, 0.1], [0.12, 0.64, 0.06], [0, 0.7, -0.08], [-0.05, 0.58, -0.13]]) {
          const fl = new THREE.Mesh(gp.geo('florG', () => new THREE.SphereGeometry(0.06, 10, 10)), flor);
          fl.position.set(x, y, z);
          g.add(fl);
        }
        return g;
      },
    },
    rolo: {
      fundo: 0.5,
      criar(gp) {
        const g = new THREE.Group();
        const r = new THREE.Mesh(gp.geo('rolo', () => new THREE.CylinderGeometry(0.2, 0.2, 0.46, 20).translate(0, 0.23, 0)), gp.mat('rolo', () => new THREE.MeshStandardMaterial({ color: 0xf8fafc, roughness: 0.42 })));
        r.castShadow = true;
        g.add(r);
        const nucleo = new THREE.Mesh(gp.geo('roloN', () => new THREE.CylinderGeometry(0.06, 0.06, 0.47, 12).translate(0, 0.235, 0)), gp.mat('roloN', () => new THREE.MeshStandardMaterial({ color: 0x92400e, roughness: 0.8 })));
        g.add(nucleo);
        return g;
      },
    },
  };

  // ---------- API ----------
  const instancias = {};
  let seq = 0;

  function suportado() {
    try {
      const c = document.createElement('canvas');
      return !!(window.WebGLRenderingContext && (c.getContext('webgl2') || c.getContext('webgl')));
    } catch (e) {
      return false;
    }
  }

  window.Galpao3D = {
    suportado,
    criar(div, json, aoEvento) {
      const id = ++seq;
      instancias[id] = new Galpao(div, JSON.parse(json), aoEvento);
      return id;
    },
    atualizar(id, json) {
      if (instancias[id]) instancias[id].atualizar(JSON.parse(json));
    },
    focar(id, alvo) {
      if (instancias[id]) instancias[id].focar(alvo, false);
    },
    selecionar(id, chave) {
      if (instancias[id]) instancias[id].selecionar(chave || null);
    },
    destruir(id) {
      if (instancias[id]) {
        instancias[id].destruir();
        delete instancias[id];
      }
    },
  };
})();
