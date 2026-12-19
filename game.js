const state = {
  playerName: 'Viajero',
  avatar: 'boy',
  phase: 'day', // day | night | complete
  scene: 'claro_dia', // claro_dia | compuerta_dia | claro_noche
  metChipy: false,
  metArquimedes: false,
  visitedCompuerta: false,
  cabinUnlocked: false,
  visitedCabin: false,
  cabinDials: [3, 2, 0, 1], // índice inicial desordenado en ['☀️', '💧', '🌱', '🌳']
  inventory: [],
  journal: [
    'Capítulo 1: Seguiste un orbe de luz más allá del ruido de Valle Alto y cruzaste el arco de raíces hacia el Claro del Umbral.'
  ],
  circuit: {
    leverCleared: false,
    solarPlaced: false,
    wirePlaced: false,
    switchOn: false,
    solved: false
  },
  lanternEquipped: false,
  orbsCollected: new Set(),
  treePuzzle: {
    keyUsed: false,
    seedPlanted: false,
    awakened: false
  }
};

const ITEMS = {
  rama: {
    id: 'rama',
    img: 'assets/objetos/rama.png',
    name: 'Rama resistente',
    desc: 'Una rama firme de madera antigua con algo de musgo. Sirve para hacer palanca o destrabar mecanismos.'
  },
  cable: {
    id: 'cable',
    img: 'assets/objetos/cable.png',
    name: 'Cable de cobre',
    desc: 'Un cable enrollado con puntas de cobre intactas. Chipy lo guardó bien profundo dentro del tronco hueco.'
  },
  celda: {
    id: 'celda',
    img: 'assets/objetos/celda.png',
    name: 'Celda solar',
    desc: 'Pequeño panel del antiguo puesto de guardabosques. Todavía puede generar energía con la luz del sol.'
  },
  farol: {
    id: 'farol',
    img: 'assets/objetos/farol.png',
    name: 'Farol cálido',
    desc: 'Un farol de bronce y madera con llama dorada. Ilumina la noche mágica sin asustar al bosque.'
  },
  semilla: {
    id: 'semilla',
    img: 'assets/objetos/semilla.png',
    name: 'Semilla luminosa',
    desc: 'Una semilla tibia con vetas doradas que palpita suavemente. No sabés para qué sirve todavía, pero guarda una magia antigua.'
  },
  llave: {
    id: 'llave',
    img: 'assets/objetos/llave.png',
    name: 'Llave antigua de bronce',
    desc: 'Tiene grabada una hoja en el mango y pátina verde del paso de los años. No parece ser de esta compuerta... ¿qué abrirá más adelante?'
  },
  lupa: {
    id: 'lupa',
    img: 'assets/objetos/lupa.png',
    name: 'Lupa de latón',
    desc: 'Una lupa de botánico muy bien cuidada. Servirá en próximos escenarios para examinar rastros diminutos e inscripciones ocultas.'
  },
  brujula: {
    id: 'brujula',
    img: 'assets/objetos/brujula.png',
    name: 'Brújula antigua',
    desc: 'Su aguja tiembla levemente hacia el norte del bosque. Será indispensable para orientarse en zonas más profundas.'
  },
  mapa: {
    id: 'mapa',
    img: 'assets/objetos/mapa.png',
    name: 'Mapa del Guardabosques',
    desc: 'Un pergamino dibujado a mano que marca el Claro del Umbral, el arroyo y un antiguo Observatorio en lo alto de las copas.'
  }
};

let pendingInspect = null;
let typewriterTimer = null;
let activeDialogueFinish = null;
let walkTimeout = null;
let playerX = 22;

// Estado del Pergamino narrativo
let scrollPages = [];
let scrollIndex = 0;
let scrollOnComplete = null;
let lastStoryRecord = null;

const $ = (id) => document.getElementById(id);

function preloadExpressions() {
  const chars = ['boy', 'girl', 'chipy', 'buho'];
  const moods = ['alegre', 'asombro', 'enojo', 'hablando'];
  chars.forEach((c) => {
    moods.forEach((m) => {
      const img = new Image();
      img.src = `assets/expresiones/${c}_${m}.jpg`;
    });
  });
  ['alegre', 'asombro', 'enojo'].forEach((m) => {
    const img = new Image();
    img.src = `assets/expresiones/buho_${m}_open.jpg`;
  });
  const owlOpen = new Image();
  owlOpen.src = 'assets/rig/buho_head_open.png';
}

function applyPlayerRig(avatar) {
  const prefix = avatar === 'girl' ? 'girl' : 'boy';
  $('rig-player-leg-l').src = `assets/rig/${prefix}_leg_l.png?v=11`;
  $('rig-player-leg-r').src = `assets/rig/${prefix}_leg_r.png?v=11`;
  $('rig-player-torso').src = `assets/rig/${prefix}_torso.png?v=11`;
  $('rig-player-arm-upper').src = `assets/rig/${prefix}_arm_r_upper.png?v=11`;
  $('rig-player-arm-lower').src = `assets/rig/${prefix}_arm_r_lower.png?v=11`;
  $('rig-player-head').src = `assets/rig/${prefix}_head.png?v=11`;
}

function getExprPath(charKey, mood) {
  const resolvedKey = charKey === 'player' ? state.avatar : charKey;
  return `assets/expresiones/${resolvedKey}_${mood}.jpg`;
}

function getTalkingExprPath(charKey, mood) {
  if (charKey === 'buho') {
    // Usa la variante alineada pixel-a-pixel para que la cabeza del búho NO se mueva y solo abra el pico
    return `assets/expresiones/buho_${mood}_open.jpg`;
  }
  return getExprPath(charKey, 'hablando');
}

function setOwlBeakOpen(isOpen) {
  const owl = $('char-arquimedes');
  if (owl) {
    owl.classList.toggle('beak-open', isOpen);
  }
}

function clearSpeakingStates() {
  $('char-player').classList.remove('speaking');
  $('char-chipy').classList.remove('speaking');
  $('char-arquimedes').classList.remove('speaking');
  setOwlBeakOpen(false);
}

function setSpeakingChar(charKey) {
  clearSpeakingStates();
  if (charKey === 'player') $('char-player').classList.add('speaking');
  if (charKey === 'chipy') $('char-chipy').classList.add('speaking');
  if (charKey === 'buho') $('char-arquimedes').classList.add('speaking');
}

function openStoryScroll({ chapter, title, pages, finishLabel = 'Continuar', onComplete = null }) {
  scrollPages = pages;
  scrollIndex = 0;
  scrollOnComplete = onComplete;
  lastStoryRecord = { chapter, title, pages, finishLabel: 'Cerrar pergamino', onComplete: null };

  $('scroll-chapter').textContent = chapter;
  $('scroll-title').textContent = title;
  renderScrollPage(finishLabel);
  $('modal-scroll').classList.remove('hidden');
  window.NatureAudio?.playSfx('paper');
}

function renderScrollPage(finishLabel = 'Continuar') {
  const body = $('scroll-body');
  const paragraphs = scrollPages[scrollIndex];
  body.innerHTML = paragraphs.map((p) => `<p>${p}</p>`).join('');
  $('scroll-page-indicator').textContent = `Página ${scrollIndex + 1} de ${scrollPages.length}`;
  $('btn-scroll-prev').classList.toggle('hidden', scrollIndex === 0);
  $('btn-scroll-next').textContent =
    scrollIndex === scrollPages.length - 1 ? finishLabel : 'Siguiente →';
}

function setDialogue({ speaker, charKey = null, mood = 'alegre', text, choices = [] }) {
  $('dialogue-box').classList.remove('hidden');
  if (typewriterTimer) {
    clearInterval(typewriterTimer);
    typewriterTimer = null;
  }
  activeDialogueFinish = null;

  $('dialogue-speaker').textContent = speaker;
  const textEl = $('dialogue-text');
  textEl.textContent = '';

  const portraitWrap = $('dialogue-portrait-wrap');
  const portraitImg = $('dialogue-portrait');

  const closedSrc = charKey ? getExprPath(charKey, mood) : null;
  const openSrc = charKey ? getTalkingExprPath(charKey, mood) : null;

  if (closedSrc) {
    portraitImg.src = closedSrc;
    portraitWrap.classList.remove('hidden');
  } else {
    portraitWrap.classList.add('hidden');
  }

  const choicesEl = $('dialogue-choices');
  choicesEl.innerHTML = '';

  function renderChoices() {
    choicesEl.innerHTML = '';
    choices.forEach((choice) => {
      const btn = document.createElement('button');
      btn.className = 'choice-btn';
      btn.textContent = choice.label;
      btn.addEventListener('click', (e) => {
        e.stopPropagation();
        choice.onClick();
      });
      choicesEl.appendChild(btn);
    });
  }

  function finishNow() {
    if (typewriterTimer) {
      clearInterval(typewriterTimer);
      typewriterTimer = null;
    }
    textEl.textContent = text;
    if (closedSrc) portraitImg.src = closedSrc;
    clearSpeakingStates();
    renderChoices();
    activeDialogueFinish = null;
  }

  activeDialogueFinish = finishNow;
  if (charKey) setSpeakingChar(charKey);

  let idx = 0;
  let mouthOpen = false;
  let lastLipSwap = 0;
  const VOWELS = /[aeiouáéíóúüAEIOUÁÉÍÓÚÜ]/;
  const PAUSE = /[\s.,;:!?¡¿—]/;

  typewriterTimer = setInterval(() => {
    idx += 1;
    const ch = text[idx - 1] || '';
    textEl.textContent = text.slice(0, idx);

    if (charKey) {
      const now = performance.now();
      if (PAUSE.test(ch)) {
        if (mouthOpen && now - lastLipSwap > 70) {
          mouthOpen = false;
          portraitImg.src = closedSrc;
          if (charKey === 'buho') setOwlBeakOpen(false);
          lastLipSwap = now;
        }
      } else if (VOWELS.test(ch)) {
        if (!mouthOpen && now - lastLipSwap > 85) {
          mouthOpen = true;
          portraitImg.src = openSrc;
          if (charKey === 'buho') setOwlBeakOpen(true);
          lastLipSwap = now;
        }
      } else if (mouthOpen && now - lastLipSwap > 100) {
        mouthOpen = false;
        portraitImg.src = closedSrc;
        if (charKey === 'buho') setOwlBeakOpen(false);
        lastLipSwap = now;
      }
    }

    if (idx >= text.length) {
      finishNow();
    }
  }, 24);
}

function addItem(itemId) {
  if (!state.inventory.includes(itemId)) {
    state.inventory.push(itemId);
    $('backpack-count').textContent = state.inventory.length;
  }
}

function addJournal(entry) {
  if (!state.journal.includes(entry)) {
    state.journal.push(entry);
  }
}

function startPrologueScroll() {
  openStoryScroll({
    chapter: 'Prólogo · Crónica del Umbral',
    title: 'El Otro Lado de las Raíces',
    finishLabel: 'Entrar al Claro',
    pages: [
      [
        `Durante años, el pueblo de Valle Alto convivió en paz con el gran bosque del norte. Pero en los últimos meses todo empezó a cambiar demasiado rápido: calles nuevas, máquinas pesadas, muros de cemento y faroles que borran las estrellas.`,
        `Para casi todos los adultos era simplemente “progreso”. Pero ${state.playerName} notaba algo que nadie más parecía escuchar: cada mañana había menos pájaros cerca de casa, y el arroyo que bajaba del monte llegaba casi sin agua.`
      ],
      [
        `Una tarde de aire tibio, buscando un poco de silencio lejos del ruido de las obras, ${state.playerName} caminó hasta el viejo alambrado del fondo, donde terminan los patios y empiezan los robles antiguos.`,
        `Allí, flotando entre dos troncos cubiertos de musgo, apareció una pequeña esfera de luz dorada. No parecía un insecto común: se detenía en el aire como esperando, y luego avanzaba despacio hacia un arco natural formado por raíces gigantes.`
      ],
      [
        `Sin pensarlo demasiado, ${state.playerName} se agachó con su mochila al hombro y cruzó bajo el arco de raíces.`,
        `Al instante, el sonido lejano de los camiones desapareció por completo. Del otro lado se abría un claro antiguo, tibio y luminoso... aunque su arroyo estaba seco, y alguien parecía estar a punto de perder la paciencia.`
      ]
    ],
    onComplete: () => {
      state.phase = 'day';
      $('hud-objective').textContent = 'Objetivo: Caminá por el sendero y hablá con Chipy';
      setDialogue({
        speaker: state.playerName,
        charKey: 'player',
        mood: 'asombro',
        text: `¡Guau! El ruido de la ciudad desapareció por completo... pero el arroyo está seco. Allá adelante hay una ardilla bastante alterada.`
      });
    }
  });
}

function switchScene(targetScene) {
  state.scene = targetScene;
  const bg = $('stage-bg');
  const player = $('char-player');
  const chipy = $('char-chipy');
  const arquimedes = $('char-arquimedes');

  $('layer-claro-dia').classList.add('hidden');
  $('layer-compuerta-dia').classList.add('hidden');
  $('layer-cabana-interior').classList.add('hidden');
  $('layer-claro-noche').classList.add('hidden');
  $('night-veil').classList.add('hidden');
  $('orbs-layer').classList.add('hidden');

  const badge = $('hud-scene-badge');
  badge.classList.remove('night');

  // Stop any active walk
  clearTimeout(walkTimeout);
  player.classList.remove('walking');
  player.style.transitionDuration = '0s';

  if (targetScene === 'claro_dia') {
    window.NatureAudio?.setMode('day');
    bg.src = 'assets/fondos/escena_1_claro_dia.jpg';
    $('layer-claro-dia').classList.remove('hidden');
    chipy.classList.remove('hidden');
    if (state.metArquimedes) arquimedes.classList.remove('hidden');
    badge.textContent = '☀️ El Claro del Umbral · Día';
    playerX = 46;
    player.style.left = '46%';
    player.style.bottom = '20%';
    player.style.height = '36%';
  } else if (targetScene === 'compuerta_dia') {
    window.NatureAudio?.setMode('gate');
    bg.src = 'assets/fondos/escena_2_compuerta_dia.jpg';
    $('layer-compuerta-dia').classList.remove('hidden');
    chipy.classList.add('hidden');
    arquimedes.classList.add('hidden');
    badge.textContent = '☀️ Antiguo Puesto y Compuerta · Día';
    playerX = 24;
    player.style.left = '24%';
    player.style.bottom = '18%';
    player.style.height = '28%';

    if (!state.visitedCompuerta) {
      state.visitedCompuerta = true;
      openStoryScroll({
        chapter: 'Escena 2 · El Borde del Bosque',
        title: 'El Puesto Olvidado',
        finishLabel: 'Explorar el puesto',
        pages: [
          [
            `Siguiendo el cauce seco del arroyo, el sendero desemboca frente a una pequeña cabaña de madera cubierta de musgo: el antiguo puesto de guardabosques, abandonado hace años cuando el pueblo dejó de mirar hacia este lado del monte.`,
            `Cruzando el agua, una vieja compuerta de madera y hierro mantiene detenido todo el caudal. A su costado, sobre un poste inclinado, hay una caja eléctrica oxidada que seguramente controlaba su apertura.`
          ]
        ],
        onComplete: () => {
          $('hud-objective').textContent = 'Objetivo: Revisá el puesto y abrí la caja eléctrica del poste';
          setDialogue({
            speaker: state.playerName,
            charKey: 'player',
            mood: 'asombro',
            text: 'Así que esta es la compuerta que mencionaba el Maestro Arquímedes... Toda el agua está retenida detrás. Voy a mirar bien por acá y revisar la caja eléctrica del poste.'
          });
        }
      });
    } else {
      setDialogue({
        speaker: state.playerName,
        charKey: 'player',
        mood: 'alegre',
        text: 'Volví a la compuerta del arroyo. Puedo revisar la caja eléctrica en el poste de madera.'
      });
    }
  } else if (targetScene === 'cabana_interior') {
    window.NatureAudio?.setMode('cabin');
    bg.src = 'assets/fondos/escena_2b_cabana_interior.jpg';
    $('layer-cabana-interior').classList.remove('hidden');
    chipy.classList.add('hidden');
    arquimedes.classList.add('hidden');
    badge.textContent = '🏠 Interior de la Cabaña del Guardabosques';
    playerX = 28;
    player.style.left = '28%';
    player.style.bottom = '16%';
    player.style.height = '44%';

    if (!state.visitedCabin) {
      state.visitedCabin = true;
      setDialogue({
        speaker: state.playerName,
        charKey: 'player',
        mood: 'asombro',
        text: '¡Logré abrir la puerta! Está todo lleno de polvo y olor a madera vieja... pero hay un montón de instrumentos y un diario abierto sobre la mesa. Seguro encuentro cosas útiles para más adelante.'
      });
    } else {
      setDialogue({
        speaker: state.playerName,
        charKey: 'player',
        mood: 'alegre',
        text: 'Qué calma hay adentro de esta cabaña. Voy a revisar si dejé algo útil en las repisas o sobre la mesa.'
      });
    }
  } else if (targetScene === 'claro_noche') {
    window.NatureAudio?.setMode('night');
    bg.src = 'assets/fondos/escena_3_claro_noche.jpg';
    $('layer-claro-noche').classList.remove('hidden');
    $('night-veil').classList.remove('hidden');
    $('orbs-layer').classList.remove('hidden');
    chipy.classList.remove('hidden');
    arquimedes.classList.remove('hidden');
    badge.textContent = '🌙 El Claro Mágico · Noche';
    badge.classList.add('night');
    playerX = 28;
    player.style.left = '28%';
    player.style.bottom = '17%';
    player.style.height = '39%';
    // Si ya juntó la semilla de día, ocultar la de respaldo nocturna
    if (state.inventory.includes('semilla')) {
      $('hs-semilla-noche').classList.add('collected');
    }
    spawnOrbs();
  }
}

function talkToChipy() {
  if (state.phase === 'night' || state.phase === 'complete') {
    setDialogue({
      speaker: 'Chipy',
      charKey: 'chipy',
      mood: state.lanternEquipped ? 'asombro' : 'enojo',
      text: state.lanternEquipped
        ? `¡Guau, ${state.playerName}! Con esa luz cálida ya no me dan susto las sombras. ¡Mirá cómo brillan esas marcas en el árbol antiguo!`
        : 'Mmm... cayó la noche. No tengo miedo, ¿eh?, pero esas sombras se ven enormes... ¿No tenés algo para iluminar en tu mochila?'
    });
    return;
  }

  if (!state.metChipy) {
    state.metChipy = true;
    setDialogue({
      speaker: 'Chipy',
      charKey: 'chipy',
      mood: 'enojo',
      text: '¡No está! ¡Ayer había un arroyo acá y hoy hay puro barro seco! ¡Epa! ¿Y vos quién sos? ¿Venís con los de las máquinas grandes?',
      choices: [
        {
          label: '“Tranquila, solo seguí una luz hasta acá.”',
          onClick: () => afterChipyIntro()
        },
        {
          label: `“Hola, soy ${state.playerName}. ¿Por qué se secó el arroyo?”`,
          onClick: () => afterChipyIntro()
        }
      ]
    });
  } else if (!state.circuit.solved) {
    setDialogue({
      speaker: 'Chipy',
      charKey: 'chipy',
      mood: 'enojo',
      text: '¡Si no vuelve el agua, el musgo se seca y me quedo sin escondites! Yo escondí un cable brillante bien adentro del tronco hueco... y siguiendo el sendero del fondo llegás a la compuerta.'
    });
  } else {
    setDialogue({
      speaker: 'Chipy',
      charKey: 'chipy',
      mood: 'alegre',
      text: `¡Agua fresca otra vez! ¡Sos increíble, ${state.playerName}!`
    });
  }
}

function afterChipyIntro() {
  $('char-arquimedes').classList.remove('hidden');
  state.metArquimedes = true;
  $('hud-objective').textContent = 'Objetivo: Explorá el claro y seguí el sendero hacia la compuerta';
  addJournal('Ecología del Claro: Sin el arroyo, el musgo y los insectos desaparecen, alterando todo el hábitat de Chipy.');
  setDialogue({
    speaker: 'Maestro Arquímedes',
    charKey: 'buho',
    mood: 'alegre',
    text: `Respirá hondo, Chipy. Bienvenido al Claro del Umbral, ${state.playerName}. Si seguís el sendero del fondo llegarás a la vieja compuerta del puesto de guardabosques: quedó cerrada y sin energía cuando ampliaron el camino del pueblo.`,
    choices: [
      {
        label: '“¿Qué necesito para abrirla?”',
        onClick: () => {
          setDialogue({
            speaker: 'Maestro Arquímedes',
            charKey: 'buho',
            mood: 'alegre',
            text: 'Tendrás que completar un circuito eléctrico sencillo: fuente de energía, cable conductor y destrabar la palanca. Observá bien el claro y el puesto... y guardá todo lo curioso que encuentres, aunque no sirva hoy.'
          });
        }
      },
      {
        label: 'Preguntar algo filosófico',
        onClick: () => {
          addJournal('Reflexión de Arquímedes: Cuidar un lugar empieza por notar las conexiones invisibles que lo mantienen vivo.');
          setDialogue({
            speaker: 'Maestro Arquímedes',
            charKey: 'buho',
            mood: 'enojo',
            text: `Dime, ${state.playerName}: ¿crees que un bosque deja de importar solo porque la ciudad no lo mira? A veces creemos que lo lejano no nos afecta, hasta que descubrimos que todo está conectado.`
          });
        }
      }
    ]
  });
}

function talkToArquimedes() {
  if (state.phase === 'night' || state.phase === 'complete') {
    setDialogue({
      speaker: 'Maestro Arquímedes',
      charKey: 'buho',
      mood: state.lanternEquipped ? 'asombro' : 'alegre',
      text: state.lanternEquipped
        ? `Bien hecho, ${state.playerName}. Recorré la noche con tu farol para reunir los 3 orbes de memoria y luego inspeccioná las espirales luminosas en el tronco del gran árbol.`
        : 'La noche no viene a quitar nada; viene a mostrar lo que el día esconde. Abrí tu Mochila y encendé el Farol cálido.'
    });
    return;
  }

  if (!state.circuit.solved) {
    setDialogue({
      speaker: 'Maestro Arquímedes',
      charKey: 'buho',
      mood: 'alegre',
      text: 'La energía es como el agua del arroyo: si el circuito está abierto en algún punto, no puede dar la vuelta completa. Recorré el claro y seguí el sendero del fondo hacia la Compuerta.'
    });
  }
}

function inspectHotspot(hotspotId, itemId, note) {
  const item = ITEMS[itemId];
  pendingInspect = { hotspotId, itemId, note };
  $('inspect-title').textContent = item.name;
  $('inspect-img').src = item.img;
  $('inspect-desc').textContent = `${item.desc} ${note}`;
  $('modal-inspect').classList.remove('hidden');
  window.NatureAudio?.playSfx('chime');
}

function confirmStorePendingItem() {
  if (!pendingInspect) return;
  const { hotspotId, itemId } = pendingInspect;
  $(hotspotId).classList.add('collected');
  addItem(itemId);
  $('modal-inspect').classList.add('hidden');

  if (itemId === 'semilla') {
    $('hs-semilla').classList.add('collected');
    $('hs-semilla-noche').classList.add('collected');
  }

  if (itemId === 'llave') {
    addJournal('Misterio: Encontraste una llave antigua de bronce con una hoja grabada. Podría abrir un sello oculto en el bosque.');
  } else if (itemId === 'semilla') {
    addJournal('Misterio: Encontraste una semilla luminosa tibia al tacto. Parece contener memoria viva del bosque.');
  }

  setDialogue({
    speaker: state.playerName,
    charKey: 'player',
    mood: itemId === 'llave' || itemId === 'semilla' ? 'asombro' : 'alegre',
    text:
      itemId === 'llave' || itemId === 'semilla'
        ? `¡Qué curioso! Guardé "${ITEMS[itemId].name}" en mi mochila. Seguro servirá más adelante en la historia.`
        : `¡Bien! Guardé "${ITEMS[itemId].name}" en mi mochila.`
  });
  pendingInspect = null;
}

function renderBackpack() {
  const container = $('backpack-items');
  container.innerHTML = '';

  if (state.inventory.length === 0) {
    container.innerHTML = '<p>Tu mochila está vacía por ahora. Explorá bien los rincones del claro y del puesto.</p>';
    return;
  }

  state.inventory.forEach((itemId) => {
    const item = ITEMS[itemId];
    const card = document.createElement('div');
    card.className = 'item-card';

    let actionBtn = '';
    if (itemId === 'farol' && state.phase === 'night') {
      actionBtn = `<button class="btn-small" data-equip="farol">${state.lanternEquipped ? 'Equipado ✓' : 'Encender Farol'}</button>`;
    }

    card.innerHTML = `
      <img class="item-card-img" src="${item.img}" alt="${item.name}" />
      <h4>${item.name}</h4>
      <p>${item.desc}</p>
      ${actionBtn}
    `;
    container.appendChild(card);
  });

  container.querySelectorAll('[data-equip="farol"]').forEach((btn) => {
    btn.addEventListener('click', () => {
      state.lanternEquipped = true;
      $('night-veil').classList.add('lantern-on');
      $('modal-backpack').classList.add('hidden');
      $('hud-objective').textContent = `Objetivo: Buscá los 3 orbes con la luz del farol (${state.orbsCollected.size}/3) e inspeccioná el árbol antiguo`;
      talkToChipy();
    });
  });
}

function renderJournal() {
  const list = $('journal-entries');
  list.innerHTML = state.journal
    .map((entry) => `<div class="journal-entry">${entry}</div>`)
    .join('');
}

function updateCircuitUI() {
  const c = state.circuit;
  $('node-lever').classList.toggle('ok', c.leverCleared);
  $('status-lever').textContent = c.leverCleared ? 'Despejada ✓' : 'Atascada con hojas';

  $('node-solar').classList.toggle('ok', c.solarPlaced);
  $('status-solar').textContent = c.solarPlaced ? 'Conectada (3V) ✓' : 'Falta fuente de energía';

  $('node-wire').classList.toggle('ok', c.wirePlaced);
  $('status-wire').textContent = c.wirePlaced ? 'Cable unido ✓' : 'Circuito abierto';

  $('node-switch').classList.toggle('ok', c.switchOn);
  $('status-switch').textContent = c.switchOn ? 'Cerrado (ON) ✓' : 'Apagado';
}

function trySolveCircuit() {
  const c = state.circuit;
  if (c.leverCleared && c.solarPlaced && c.wirePlaced && c.switchOn && !c.solved) {
    c.solved = true;
    window.NatureAudio?.playSfx('chime');
    $('circuit-feedback').textContent = '¡Circuito cerrado! El motor zumba suavemente y la compuerta se levanta dejando pasar el agua.';
    addJournal('Electricidad simple: Un circuito necesita fuente de energía, conductor y estar cerrado para que la corriente trabaje.');
    setTimeout(() => {
      $('modal-circuit').classList.add('hidden');
      enterNightPhase();
    }, 1150);
  }
}

function enterNightPhase() {
  state.phase = 'night';
  switchScene('claro_noche');

  openStoryScroll({
    chapter: 'Escena 3 · El Primer Anochecer',
    title: 'Cuando el Bosque Enciende sus Luces',
    finishLabel: 'Volver al claro nocturno',
    pages: [
      [
        `Con un crujido antiguo, la compuerta se elevó y el arroyo volvió a correr por las piedras secas. Al regresar al Claro del Umbral, el agua fresca ya reflejaba el cielo.`,
        `Mientras caía el sol, el bosque no se volvió temible sino sereno: un azul profundo envolvió los árboles y pequeñas luces doradas empezaron a flotar sobre el arroyo.`
      ]
    ],
    onComplete: () => {
      $('hud-objective').textContent = 'Objetivo: Abrí la Mochila y encendé tu Farol cálido';
      setDialogue({
        speaker: 'Maestro Arquímedes',
        charKey: 'buho',
        mood: 'asombro',
        text: `El agua volvió a correr y cayó una noche serena, ${state.playerName}. Abrí tu Mochila y encendé el Farol cálido: la oscuridad no es un enemigo, sino un lienzo donde aparecen las luces del bosque.`
      });
    }
  });
}

function spawnOrbs() {
  const orbsLayer = $('orbs-layer');
  orbsLayer.innerHTML = '';
  const coords = [
    [14, 72], [28, 56], [43, 62], [52, 48], [76, 68], [86, 55], [34, 42]
  ];
  coords.forEach(([x, y], idx) => {
    const orb = document.createElement('div');
    orb.className = 'magic-orb';
    orb.style.left = `${x}%`;
    orb.style.top = `${y}%`;
    orb.style.animationDelay = `${idx * 0.45}s`;
    orbsLayer.appendChild(orb);
  });
}

function setupNightLanternTracking() {
  const stage = $('stage');
  stage.addEventListener('mousemove', (e) => {
    if (state.scene !== 'claro_noche' || !state.lanternEquipped) return;
    const rect = stage.getBoundingClientRect();
    const px = ((e.clientX - rect.left) / rect.width) * 100;
    const py = ((e.clientY - rect.top) / rect.height) * 100;
    $('night-veil').style.setProperty('--mx', `${px}%`);
    $('night-veil').style.setProperty('--my', `${py}%`);

    document.querySelectorAll('.night-orb-target, .tree-altar-target').forEach((target) => {
      const rx = parseFloat(target.style.left);
      const ry = parseFloat(target.style.top);
      const dist = Math.hypot(px - rx, py - ry);
      if (dist < 17) {
        target.classList.add('revealed');
      }
    });
  });
}

function collectNightOrb(orbId, btnId, lore) {
  if (!state.lanternEquipped) {
    setDialogue({
      speaker: state.playerName,
      charKey: 'player',
      mood: 'enojo',
      text: 'Casi no distingo esa luz en la oscuridad. Primero tengo que encender el Farol desde la Mochila.'
    });
    return;
  }
  state.orbsCollected.add(orbId);
  $(btnId).classList.add('collected');
  window.NatureAudio?.playSfx('orb');
  addJournal(`Orbe de Memoria (${state.orbsCollected.size}/3): ${lore}`);
  $('hud-objective').textContent =
    state.orbsCollected.size === 3
      ? 'Objetivo: Reuniste los 3 orbes. Inspeccioná las espirales luminosas del gran árbol'
      : `Objetivo: Buscá los 3 orbes con la luz del farol (${state.orbsCollected.size}/3)`;

  setDialogue({
    speaker: state.playerName,
    charKey: 'player',
    mood: 'asombro',
    text: `${lore} (${state.orbsCollected.size} de 3 orbes reunidos en mi farol).`
  });
}

function updateTreePuzzleUI() {
  const tp = state.treePuzzle;
  $('tree-step-key').classList.toggle('ok', tp.keyUsed);
  $('status-tree-key').textContent = tp.keyUsed ? 'Sello abierto ✓' : 'Cerrado con llave antigua';

  $('tree-step-seed').classList.toggle('ok', tp.seedPlanted);
  $('status-tree-seed').textContent = tp.seedPlanted ? 'Semilla plantada ✓' : 'Esperando una semilla';

  const orbCount = state.orbsCollected.size;
  $('tree-step-orbs').classList.toggle('ok', tp.awakened);
  $('status-tree-orbs').textContent = tp.awakened ? 'Árbol despierto ✓' : `${orbCount} / 3 reunidos`;
}

function openTreeAltar() {
  if (!state.lanternEquipped) {
    setDialogue({
      speaker: state.playerName,
      charKey: 'player',
      mood: 'enojo',
      text: 'Siento algo tallado en el tronco antiguo, pero necesito encender mi Farol desde la Mochila para verlo bien.'
    });
    return;
  }
  updateTreePuzzleUI();
  $('modal-tree-puzzle').classList.remove('hidden');
}

function finishChapterOne() {
  state.phase = 'complete';
  $('modal-tree-puzzle').classList.add('hidden');
  addJournal('Fin del Capítulo 1: Despertaste el Árbol del Umbral uniendo la llave antigua, la semilla luminosa y los tres orbes de memoria.');
  openStoryScroll({
    chapter: 'Epílogo · Capítulo 1 Completado',
    title: 'El Despertar del Umbral',
    finishLabel: 'Continuar explorando',
    pages: [
      [
        `Al liberar los tres orbes sobre la semilla recién plantada, un haz tibio subió por la corteza del árbol antiguo como si el bosque volviera a respirar profundo después de muchos años.`,
        `Las espirales talladas en la madera dibujaron en el aire un sendero de luciérnagas hacia lo alto de la montaña, donde se recorta la silueta de un viejo observatorio entre las copas.`
      ],
      [
        `—¿Ves, ${state.playerName}? —murmuró el Maestro Arquímedes mientras el agua cantaba detrás—. No hiciste magia de la nada: escuchaste, entendiste cómo funciona un circuito, guardaste lo que parecía olvidado y te animaste a mirar en la oscuridad.`,
        `El Capítulo 1 ha terminado... pero el sendero hacia el Observatorio de las Copas (Capítulo 2) acaba de abrirse.`
      ]
    ],
    onComplete: () => {
      $('hud-objective').textContent = '✨ Capítulo 1 completado — Camino al Capítulo 2 desbloqueado';
      setDialogue({
        speaker: 'Maestro Arquímedes',
        charKey: 'buho',
        mood: 'alegre',
        text: `¡Magnífico trabajo, ${state.playerName}! El Árbol del Umbral ha despertado. Cuando estés listo, podremos construir juntos el Capítulo 2: El Observatorio de las Copas.`
      });
    }
  });
}

function clampToWalkablePath(clickX, clickBottom) {
  if (state.scene === 'cabana_interior') {
    const x = Math.max(20, Math.min(54, clickX));
    const bottom = Math.max(12, Math.min(25, clickBottom));
    return { x, bottom };
  }

  if (state.scene === 'compuerta_dia') {
    // Sendero de tierra de Escena 2 (desde abajo-izquierda hacia la cabaña y el poste eléctrico)
    const x = Math.max(18, Math.min(42, clickX));
    const t = (x - 18) / (42 - 18);
    const minB = 16 + t * 14; // 16 -> 30
    const maxB = 26 + t * 14; // 26 -> 40
    const bottom = Math.max(minB, Math.min(maxB, clickBottom));
    return { x, bottom };
  }

  // Escena 1 / 3: Sendero del Claro del Umbral (delante del arroyo)
  const x = Math.max(16, Math.min(82, clickX));
  let minB, maxB;
  if (x < 34) {
    const t = (x - 16) / (34 - 16);
    minB = 22 - t * 6; // 22 -> 16
    maxB = 28 - t * 6; // 28 -> 22
  } else {
    minB = 15;
    maxB = 22;
  }
  const bottom = Math.max(minB, Math.min(maxB, clickBottom));
  return { x, bottom };
}

function walkPlayerTo(targetX, targetBottom, onArrive = null) {
  const stage = $('stage');
  const player = $('char-player');

  const currentLeft = parseFloat(player.style.left) || playerX;
  const currentBottom = parseFloat(player.style.bottom) || 18;
  const dist = Math.hypot(targetX - currentLeft, targetBottom - currentBottom);

  // Velocidad más serena y proporcional a la distancia (~14% ancho por segundo)
  const durationSec = Math.max(0.75, Math.min(2.8, dist / 14));
  const durationMs = Math.round(durationSec * 1000);

  if (targetX < currentLeft) {
    player.classList.add('facing-left');
  } else {
    player.classList.remove('facing-left');
  }
  playerX = targetX;

  let targetHeight;
  if (state.scene === 'cabana_interior') {
    const depthT = Math.max(0, Math.min(1, (targetBottom - 12) / 13));
    targetHeight = 46 - depthT * 7;
  } else if (state.scene === 'compuerta_dia') {
    // Perspectiva proporcional a la cabaña y al poste (primer plano 29% -> cerca de la puerta/poste 16.5%)
    const depthT = Math.max(0, Math.min(1, (targetBottom - 16) / 24));
    targetHeight = 29 - depthT * 12.5;
  } else {
    const depthScale = 1 - ((targetBottom - 15) / 26) * 0.22;
    targetHeight = 39 * depthScale;
  }
  player.style.transitionDuration = `${durationSec.toFixed(2)}s`;
  player.style.height = `${targetHeight.toFixed(1)}%`;

  player.classList.add('walking');
  player.style.left = `${targetX}%`;
  player.style.bottom = `${targetBottom}%`;

  const ripple = document.createElement('div');
  ripple.className = 'walk-ripple';
  ripple.style.left = `${targetX}%`;
  ripple.style.bottom = `${targetBottom}%`;
  stage.appendChild(ripple);
  setTimeout(() => ripple.remove(), 650);

  clearTimeout(walkTimeout);
  walkTimeout = setTimeout(() => {
    player.classList.remove('walking');
    if (onArrive) onArrive();
  }, durationMs);
}

function setupClickToWalk() {
  const stage = $('stage');

  stage.addEventListener('click', (e) => {
    // Ignorar clics sobre UI flotante, personajes, objetos o portales
    if (
      e.target.closest('.hud-top') ||
      e.target.closest('.dialogue-box') ||
      e.target.closest('.hotspot') ||
      e.target.closest('.scene-object') ||
      e.target.closest('.path-portal') ||
      e.target.closest('.path-hidden-zone') ||
      e.target.closest('.gate-hit-area') ||
      e.target.closest('.night-orb-target') ||
      e.target.closest('.tree-altar-target') ||
      e.target.closest('.stage-char')
    ) {
      return;
    }

    const rect = stage.getBoundingClientRect();
    const clickX = ((e.clientX - rect.left) / rect.width) * 100;
    const clickYFromBottom = ((rect.bottom - e.clientY) / rect.height) * 100;

    const { x: targetX, bottom: targetBottom } = clampToWalkablePath(clickX, clickYFromBottom);
    walkPlayerTo(targetX, targetBottom);
  });
}

function init() {
  preloadExpressions();

  // Click en caja de diálogo acelera el texto si está escribiendo
  $('dialogue-box').addEventListener('click', (e) => {
    if (e.target.closest('#btn-hide-dialogue')) return;
    if (activeDialogueFinish) activeDialogueFinish();
  });

  $('btn-hide-dialogue').addEventListener('click', (e) => {
    e.stopPropagation();
    if (activeDialogueFinish) activeDialogueFinish();
    $('dialogue-box').classList.add('hidden');
  });

  // Botón de sonido ambiental (silenciar / activar)
  $('btn-audio').addEventListener('click', () => {
    window.NatureAudio?.init();
    const isMuted = window.NatureAudio?.toggleMute();
    $('icon-audio').src = isMuted
      ? 'assets/ui/icono_volumen_mute.png'
      : 'assets/ui/icono_volumen.png';
  });

  // Pantalla completa real
  $('btn-fullscreen').addEventListener('click', () => {
    if (!document.fullscreenElement) {
      document.documentElement.requestFullscreen?.().catch(() => {});
    } else {
      document.exitFullscreen?.().catch(() => {});
    }
  });

  // Navegación del Pergamino
  $('btn-scroll-prev').addEventListener('click', () => {
    if (scrollIndex > 0) {
      scrollIndex -= 1;
      window.NatureAudio?.playSfx('paper');
      renderScrollPage($('btn-scroll-next').textContent);
    }
  });

  $('btn-scroll-next').addEventListener('click', () => {
    if (scrollIndex < scrollPages.length - 1) {
      scrollIndex += 1;
      window.NatureAudio?.playSfx('paper');
      renderScrollPage(scrollOnComplete ? 'Continuar' : 'Cerrar pergamino');
    } else {
      $('modal-scroll').classList.add('hidden');
      if (scrollOnComplete) {
        const cb = scrollOnComplete;
        scrollOnComplete = null;
        cb();
      }
    }
  });

  $('btn-story').addEventListener('click', () => {
    if (lastStoryRecord) {
      openStoryScroll(lastStoryRecord);
    }
  });

  // Selección de avatar
  document.querySelectorAll('.avatar-option').forEach((btn) => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('.avatar-option').forEach((b) => b.classList.remove('selected'));
      btn.classList.add('selected');
      state.avatar = btn.dataset.avatar;
    });
  });

  // Inicio del juego (clic o Enter en el nombre)
  function startAdventure() {
    window.NatureAudio?.init();
    window.NatureAudio?.setMode('day');
    const rawName = $('player-name-input').value.trim();
    state.playerName = rawName || (state.avatar === 'girl' ? 'Viajera' : 'Viajero');
    applyPlayerRig(state.avatar);
    $('player-tag').textContent = state.playerName;
    $('screen-start').classList.remove('active');
    $('screen-game').classList.add('active');
    startPrologueScroll();
  }

  $('btn-start-game').addEventListener('click', startAdventure);
  $('player-name-input').addEventListener('keydown', (e) => {
    if (e.key === 'Enter') startAdventure();
  });

  // Personajes
  $('char-chipy').addEventListener('click', talkToChipy);
  $('char-arquimedes').addEventListener('click', talkToArquimedes);

  // Portales de sendero entre escenas
  $('exit-to-compuerta').addEventListener('click', () => {
    walkPlayerTo(48, 22, () => switchScene('compuerta_dia'));
  });
  $('exit-to-claro').addEventListener('click', () => {
    const dest = state.phase === 'night' || state.phase === 'complete' ? 'claro_noche' : 'claro_dia';
    walkPlayerTo(20, 18, () => switchScene(dest));
  });
  $('exit-night-to-compuerta').addEventListener('click', () => {
    walkPlayerTo(20, 18, () => switchScene('compuerta_dia'));
  });
  $('exit-cabin-to-compuerta').addEventListener('click', () => {
    walkPlayerTo(24, 20, () => switchScene('compuerta_dia'));
  });

  // Puerta trabada de la cabaña + Puzle de 4 discos del ciclo natural
  const DIAL_SYMBOLS = ['☀️', '💧', '🌱', '🌳'];
  function renderCabinDials() {
    state.cabinDials.forEach((symIdx, i) => {
      const btn = $(`dial-${i}`);
      btn.textContent = DIAL_SYMBOLS[symIdx];
      btn.classList.toggle('solved', state.cabinUnlocked);
    });
  }

  $('hs-cabin-door').addEventListener('click', () => {
    walkPlayerTo(34, 38, () => {
      if (state.cabinUnlocked) {
        switchScene('cabana_interior');
      } else {
        renderCabinDials();
        $('modal-cabin-door').classList.remove('hidden');
      }
    });
  });

  document.querySelectorAll('.dial-btn').forEach((btn) => {
    btn.addEventListener('click', () => {
      if (state.cabinUnlocked) return;
      const idx = parseInt(btn.dataset.dial, 10);
      state.cabinDials[idx] = (state.cabinDials[idx] + 1) % DIAL_SYMBOLS.length;
      window.NatureAudio?.playSfx('click');
      renderCabinDials();

      // Orden correcto: ☀️ (0) -> 💧 (1) -> 🌱 (2) -> 🌳 (3)
      if (
        state.cabinDials[0] === 0 &&
        state.cabinDials[1] === 1 &&
        state.cabinDials[2] === 2 &&
        state.cabinDials[3] === 3
      ) {
        state.cabinUnlocked = true;
        window.NatureAudio?.playSfx('chime');
        renderCabinDials();
        $('cabin-door-feedback').textContent = '¡Clac! El pasador de madera se destrabó. Entrando a la cabaña...';
        addJournal('Cabaña del Guardabosques: Destrabaste la puerta ordenando el ciclo de vida del bosque (Sol → Agua → Brote → Árbol).');
        setTimeout(() => {
          $('modal-cabin-door').classList.add('hidden');
          switchScene('cabana_interior');
        }, 900);
      } else {
        $('cabin-door-feedback').textContent = 'El pasador todavía no cede. Pensá en el orden natural: luz → agua → brote → árbol.';
      }
    });
  });

  // Objetos escondidos dentro de la cabaña (para futuros escenarios)
  $('hs-lupa').addEventListener('click', () =>
    inspectHotspot('hs-lupa', 'lupa', 'Te va a servir para descubrir detalles invisibles a simple vista en los próximos escenarios.')
  );
  $('hs-brujula').addEventListener('click', () =>
    inspectHotspot('hs-brujula', 'brujula', 'Te ayudará a orientarte cuando entres más profundo en el bosque.')
  );
  $('hs-mapa').addEventListener('click', () =>
    inspectHotspot('hs-mapa', 'mapa', 'Muestra el camino hacia el Observatorio de las Copas (Capítulo 2).')
  );

  // Diario del último guardabosques sobre la mesa
  $('hs-ranger-diary').addEventListener('click', () => {
    addJournal('Diario del Guardabosques: El viejo guardabosques dejó herramientas en la cabaña esperando que alguien volviera a cuidar el bosque.');
    openStoryScroll({
      chapter: 'Nota Encontrada · Cabaña del Guardabosques',
      title: 'Última Entrada del Diario',
      finishLabel: 'Cerrar diario',
      pages: [
        [
          `“14 de octubre — Hoy cerraron el presupuesto del puesto. Dicen que la ciudad necesita extender la ruta y que este bosque ya no hace falta vigilarlo.”`,
          `“Dejo aquí mi lupa, mi brújula y el mapa del Observatorio de las Copas. Si alguna vez alguien cruza el Umbral con ojos curiosos y ganas de escuchar, estas herramientas le pertenecerán.”`
        ]
      ]
    });
  });

  // Objetos camuflados Escena 1
  $('hs-rama').addEventListener('click', () =>
    inspectHotspot('hs-rama', 'rama', 'Parece ideal para destrabar una palanca.')
  );
  $('hs-cable').addEventListener('click', () =>
    inspectHotspot('hs-cable', 'cable', 'Un conductor perfecto para cerrar un circuito.')
  );
  $('hs-farol').addEventListener('click', () =>
    inspectHotspot('hs-farol', 'farol', 'Guardalo para cuando caiga la noche.')
  );
  $('hs-semilla').addEventListener('click', () =>
    inspectHotspot('hs-semilla', 'semilla', 'Quizás algún árbol antiguo la reconozca más adelante.')
  );

  // Objetos camuflados Escena 2
  $('hs-celda').addEventListener('click', () =>
    inspectHotspot('hs-celda', 'celda', 'Estaba escondida junto a la madera de la cabaña.')
  );
  $('hs-llave').addEventListener('click', () =>
    inspectHotspot('hs-llave', 'llave', 'No sirve para la compuerta, pero podría abrir un secreto en el próximo capítulo.')
  );

  $('btn-store-item').addEventListener('click', confirmStorePendingItem);
  $('btn-close-inspect').addEventListener('click', confirmStorePendingItem);

  $('hs-compuerta').addEventListener('click', () => {
    if (state.circuit.solved) return;
    walkPlayerTo(38, 34, () => {
      updateCircuitUI();
      $('modal-circuit').classList.remove('hidden');
    });
  });

  // Circuito
  $('btn-fix-lever').addEventListener('click', () => {
    if (!state.inventory.includes('rama')) {
      $('circuit-feedback').textContent = 'Necesitás una rama resistente de tu mochila para sacar las hojas trabadas.';
      return;
    }
    state.circuit.leverCleared = true;
    $('circuit-feedback').textContent = 'Despejaste la palanca con la rama.';
    updateCircuitUI();
    trySolveCircuit();
  });

  $('btn-place-solar').addEventListener('click', () => {
    if (!state.inventory.includes('celda')) {
      $('circuit-feedback').textContent = 'Todavía no encontraste la celda solar. Buscá bien alrededor de la cabaña del guardabosques.';
      return;
    }
    state.circuit.solarPlaced = true;
    $('circuit-feedback').textContent = 'Celda solar colocada. ¡Ya hay fuente de energía!';
    updateCircuitUI();
    trySolveCircuit();
  });

  $('btn-place-wire').addEventListener('click', () => {
    if (!state.inventory.includes('cable')) {
      $('circuit-feedback').textContent = 'Falta el cable de cobre para unir el circuito (Chipy mencionó que lo escondió en el tronco hueco del Claro).';
      return;
    }
    state.circuit.wirePlaced = true;
    $('circuit-feedback').textContent = 'Cable conectado.';
    updateCircuitUI();
    trySolveCircuit();
  });

  $('btn-toggle-switch').addEventListener('click', () => {
    if (!state.circuit.leverCleared || !state.circuit.solarPlaced || !state.circuit.wirePlaced) {
      $('circuit-feedback').textContent = 'Maestro Arquímedes: “Antes de cerrar el interruptor, asegurá que la palanca esté libre y el camino completo.”';
      return;
    }
    state.circuit.switchOn = true;
    updateCircuitUI();
    trySolveCircuit();
  });

  // Semilla de respaldo en escena nocturna
  $('hs-semilla-noche').addEventListener('click', () =>
    inspectHotspot('hs-semilla-noche', 'semilla', 'Brillaba suavemente junto al arroyo recién restaurado.')
  );

  // Orbes visuales y Altar del Árbol en Escena Nocturna (sin textos)
  $('hs-orb-1').addEventListener('click', () =>
    collectNightOrb('o1', 'hs-orb-1', 'Este orbe guarda el recuerdo del musgo húmedo despertando junto a las raíces.')
  );
  $('hs-orb-2').addEventListener('click', () =>
    collectNightOrb('o2', 'hs-orb-2', 'El agua recién liberada reflejó este orbe: cada arroyo conecta todo el bosque.')
  );
  $('hs-orb-3').addEventListener('click', () =>
    collectNightOrb('o3', 'hs-orb-3', 'Un orbe tibio que flota en silencio, lejos del resplandor de la ciudad.')
  );

  $('hs-tree-altar').addEventListener('click', openTreeAltar);

  // Pasos del Puzle del Árbol Antiguo
  $('btn-use-key').addEventListener('click', () => {
    if (!state.inventory.includes('llave')) {
      $('tree-puzzle-feedback').textContent = 'Necesitás la Llave antigua de bronce (podés volver al Puesto del Guardabosques y buscar entre las raíces del árbol izquierdo).';
      return;
    }
    state.treePuzzle.keyUsed = true;
    $('tree-puzzle-feedback').textContent = '¡Clic! La llave de bronce encajó perfecto y destrabó el sello de hojas.';
    updateTreePuzzleUI();
  });

  $('btn-use-seed').addEventListener('click', () => {
    if (!state.treePuzzle.keyUsed) {
      $('tree-puzzle-feedback').textContent = 'Primero tenés que abrir el sello de bronce con la llave antigua.';
      return;
    }
    if (!state.inventory.includes('semilla')) {
      $('tree-puzzle-feedback').textContent = 'Falta la Semilla luminosa (buscala cerca del arroyo o entre los hongos del claro).';
      return;
    }
    state.treePuzzle.seedPlanted = true;
    $('tree-puzzle-feedback').textContent = 'Plantaste la Semilla luminosa en el corazón del árbol. Ahora solo falta canalizar los 3 Orbes de Memoria.';
    updateTreePuzzleUI();
  });

  $('btn-channel-orbs').addEventListener('click', () => {
    if (!state.treePuzzle.keyUsed || !state.treePuzzle.seedPlanted) {
      $('tree-puzzle-feedback').textContent = 'Primero abrí el sello con la llave y plantá la semilla luminosa.';
      return;
    }
    if (state.orbsCollected.size < 3) {
      $('tree-puzzle-feedback').textContent = `Todavía te faltan orbes por reunir con tu farol (${state.orbsCollected.size}/3). Recorré el claro nocturno buscando sus destellos.`;
      return;
    }
    state.treePuzzle.awakened = true;
    $('tree-puzzle-feedback').textContent = '¡Los tres orbes despiertan la semilla y el árbol entero se ilumina!';
    updateTreePuzzleUI();
    setTimeout(finishChapterOne, 1000);
  });

  // Modales
  $('btn-backpack').addEventListener('click', () => {
    renderBackpack();
    $('modal-backpack').classList.remove('hidden');
  });
  $('btn-journal').addEventListener('click', () => {
    renderJournal();
    $('modal-journal').classList.remove('hidden');
  });
  document.querySelectorAll('.btn-close').forEach((btn) => {
    btn.addEventListener('click', () => {
      if (btn.id === 'btn-close-inspect') return;
      $(btn.dataset.close).classList.add('hidden');
    });
  });

  setupNightLanternTracking();
  setupClickToWalk();
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', init);
} else {
  init();
}
