// Med Tracker – Figma UI Prototype Plugin
// Создаёт layers приложения и prototype-переходы между экранами.

figma.showUI(__html__, { width: 260, height: 100 });

type C = RGB;
const COL = {
  bg: { r: 0.97, g: 0.98, b: 0.98 } as C,
  white: { r: 1, g: 1, b: 1 } as C,
  teal: { r: 0.0, g: 0.55, b: 0.55 } as C,
  tealLight: { r: 0.85, g: 0.95, b: 0.95 } as C,
  dark: { r: 0.12, g: 0.14, b: 0.16 } as C,
  gray: { r: 0.45, g: 0.48, b: 0.5 } as C,
  grayLight: { r: 0.9, g: 0.92, b: 0.92 } as C,
  green: { r: 0.2, g: 0.7, b: 0.35 } as C,
  red: { r: 0.85, g: 0.25, b: 0.25 } as C,
  orange: { r: 0.95, g: 0.6, b: 0.15 } as C,
};

const paint = (c: C): SolidPaint => ({ type: 'SOLID', color: c });

async function loadFonts() {
  await figma.loadFontAsync({ family: 'Inter', style: 'Regular' });
  await figma.loadFontAsync({ family: 'Inter', style: 'Bold' });
}

function createText(
  parent: BaseNode & ChildrenMixin,
  name: string,
  chars: string,
  x: number,
  y: number,
  size: number,
  color: C,
  bold = false
): TextNode {
  const t = figma.createText();
  t.name = name;
  t.fontName = { family: 'Inter', style: bold ? 'Bold' : 'Regular' };
  t.characters = chars;
  t.fontSize = size;
  t.fills = [paint(color)];
  t.x = x;
  t.y = y;
  parent.appendChild(t);
  return t;
}

function createFrame(
  parent: BaseNode & ChildrenMixin,
  name: string,
  x: number,
  y: number,
  w: number,
  h: number,
  fill: C,
  radius = 0
): FrameNode {
  const f = figma.createFrame();
  f.name = name;
  f.x = x;
  f.y = y;
  f.resize(w, h);
  f.fills = [paint(fill)];
  f.cornerRadius = radius;
  f.clipsContent = true;
  parent.appendChild(f);
  return f;
}

function createRect(
  parent: BaseNode & ChildrenMixin,
  name: string,
  x: number,
  y: number,
  w: number,
  h: number,
  fill: C,
  radius = 8
): RectangleNode {
  const r = figma.createRectangle();
  r.name = name;
  r.x = x;
  r.y = y;
  r.resize(w, h);
  r.fills = [paint(fill)];
  r.cornerRadius = radius;
  parent.appendChild(r);
  return r;
}

function createCard(
  parent: BaseNode & ChildrenMixin,
  name: string,
  x: number,
  y: number,
  w: number,
  h: number,
  title: string,
  subtitle: string,
  accent: C
): FrameNode {
  const card = createFrame(parent, name, x, y, w, h, COL.white, 16);
  createRect(card, 'Accent', 0, 0, 6, h, accent, 3);
  createText(card, 'Title', title, 16, 12, 16, COL.dark, true);
  createText(card, 'Subtitle', subtitle, 16, 40, 12, COL.gray);
  return card;
}

async function main() {
  await loadFonts();

  const page = figma.currentPage;
  page.name = 'Med Tracker UI';

  const W = 360;
  const H = 760;

  // ===== ЭКРАН 1: СЕГОДНЯ =====
  const today = createFrame(page, 'Screen / Today', 0, 0, W, H, COL.bg, 28);

  const tHeader = createFrame(today, 'Header', 0, 0, W, 90, COL.teal);
  createText(tHeader, 'Date', '24 декабря, среда', 16, 16, 12, COL.white);
  createText(tHeader, 'Title', 'Сегодня', 16, 38, 22, COL.white, true);
  createText(tHeader, 'Progress', 'Принято 1 из 2', 16, 68, 12, COL.white);

  const tProgressBg = createRect(today, 'ProgressBg', 16, 104, W - 32, 8, COL.grayLight, 4);
  createRect(today, 'ProgressFill', 16, 104, (W - 32) / 2, 8, COL.green, 4);

  const c1 = createCard(
    today,
    'Card / Vitamin D3',
    16,
    128,
    W - 32,
    92,
    'Витамин D3',
    '1000 МЕ · Капсулы · 08:00\nпосле еды',
    COL.green
  );
  const badge1 = createFrame(c1, 'Badge', W - 120, 12, 90, 26, COL.tealLight, 13);
  createText(badge1, 'Label', 'Принято', 12, 5, 11, COL.green, true);

  const c2 = createCard(
    today,
    'Card / Ibuprofen',
    16,
    236,
    W - 32,
    92,
    'Ибупрофен',
    '400 мг · Таблетки · 20:00',
    COL.orange
  );

  const btnMiss = createFrame(c2, 'Button / Missed', W - 130, 50, 36, 36, COL.red, 18);
  createText(btnMiss, 'Icon', '✕', 10, 6, 16, COL.white, true);
  const btnTake = createFrame(c2, 'Button / Taken', W - 84, 50, 36, 36, COL.green, 18);
  createText(btnTake, 'Icon', '✓', 10, 6, 16, COL.white, true);

  // Нижняя навигация
  const tNav = createFrame(today, 'BottomNav', 0, H - 72, W, 72, COL.white);
  const navToday = createFrame(tNav, 'Tab / Today', 0, 0, W / 3, 72, COL.tealLight);
  createText(navToday, 'Label', 'Сегодня', 34, 26, 12, COL.teal, true);
  const navMeds = createFrame(tNav, 'Tab / Meds', W / 3, 0, W / 3, 72, COL.white);
  createText(navMeds, 'Label', 'Лекарства', 24, 26, 12, COL.gray);
  const navStats = createFrame(tNav, 'Tab / Stats', (W / 3) * 2, 0, W / 3, 72, COL.white);
  createText(navStats, 'Label', 'Статистика', 22, 26, 12, COL.gray);

  // ===== ЭКРАН 2: ЛЕКАРСТВА =====
  const meds = createFrame(page, 'Screen / Meds', 420, 0, W, H, COL.bg, 28);

  const mHeader = createFrame(meds, 'Header', 0, 0, W, 70, COL.teal);
  createText(mHeader, 'Title', 'Мои лекарства', 16, 34, 22, COL.white, true);

  const search = createFrame(meds, 'Search', 16, 86, W - 32, 44, COL.white, 12);
  createText(search, 'Placeholder', 'Поиск по названию...', 16, 14, 13, COL.gray);

  createCard(meds, 'Card / Vitamin D3', 16, 144, W - 32, 96, 'Витамин D3', '1000 МЕ · Капсулы\n08:00 · после еды', COL.teal);
  createCard(meds, 'Card / Ibuprofen', 16, 252, W - 32, 96, 'Ибупрофен', '400 мг · Таблетки\n20:00', COL.teal);

  const fab = createFrame(meds, 'Button / AddMed', W - 130, H - 136, 114, 48, COL.teal, 24);
  createText(fab, 'Label', '+ Добавить', 22, 15, 13, COL.white, true);

  const mNav = createFrame(meds, 'BottomNav', 0, H - 72, W, 72, COL.white);
  const mNavToday = createFrame(mNav, 'Tab / Today', 0, 0, W / 3, 72, COL.white);
  createText(mNavToday, 'Label', 'Сегодня', 34, 26, 12, COL.gray);
  const mNavMeds = createFrame(mNav, 'Tab / Meds', W / 3, 0, W / 3, 72, COL.tealLight);
  createText(mNavMeds, 'Label', 'Лекарства', 24, 26, 12, COL.teal, true);
  const mNavStats = createFrame(mNav, 'Tab / Stats', (W / 3) * 2, 0, W / 3, 72, COL.white);
  createText(mNavStats, 'Label', 'Статистика', 22, 26, 12, COL.gray);

  // ===== ЭКРАН 3: СТАТИСТИКА =====
  const stats = createFrame(page, 'Screen / Stats', 840, 0, W, H, COL.bg, 28);

  const sHeader = createFrame(stats, 'Header', 0, 0, W, 70, COL.teal);
  createText(sHeader, 'Title', 'Статистика', 16, 34, 22, COL.white, true);

  const hero = createFrame(stats, 'Card / Adherence', 16, 86, W - 32, 180, COL.tealLight, 20);
  createText(hero, 'Caption', 'Приверженность лечению', 20, 18, 13, COL.dark);
  createText(hero, 'Percent', '87%', 20, 44, 44, COL.teal, true);
  createText(hero, 'Sub', 'из 12 отмеченных приёмов', 20, 108, 12, COL.gray);

  createCard(stats, 'Card / Taken', 16, 284, (W - 44) / 2, 96, '10', 'Принято', COL.green);
  createCard(stats, 'Card / Missed', 16 + (W - 44) / 2 + 12, 284, (W - 44) / 2, 96, '2', 'Пропущено', COL.red);
  createCard(stats, 'Card / Pending', 16, 396, (W - 44) / 2, 96, '1', 'Ожидает', COL.orange);
  createCard(stats, 'Card / Total', 16 + (W - 44) / 2 + 12, 396, (W - 44) / 2, 96, '13', 'Всего', COL.teal);

  const sNav = createFrame(stats, 'BottomNav', 0, H - 72, W, 72, COL.white);
  const sNavToday = createFrame(sNav, 'Tab / Today', 0, 0, W / 3, 72, COL.white);
  createText(sNavToday, 'Label', 'Сегодня', 34, 26, 12, COL.gray);
  const sNavMeds = createFrame(sNav, 'Tab / Meds', W / 3, 0, W / 3, 72, COL.white);
  createText(sNavMeds, 'Label', 'Лекарства', 24, 26, 12, COL.gray);
  const sNavStats = createFrame(sNav, 'Tab / Stats', (W / 3) * 2, 0, W / 3, 72, COL.tealLight);
  createText(sNavStats, 'Label', 'Статистика', 22, 26, 12, COL.teal, true);

  // ===== ЭКРАН 4: НОВОЕ ЛЕКАРСТВО =====
  const add = createFrame(page, 'Screen / AddMed', 420, 820, W, H, COL.bg, 28);

  const aHeader = createFrame(add, 'Header', 0, 0, W, 70, COL.orange);
  createText(aHeader, 'Title', '← Новое лекарство', 16, 34, 20, COL.white, true);

  const makeField = (name: string, label: string, hint: string, y: number) => {
    const f = createFrame(add, name, 16, y, W - 32, 68, COL.white, 12);
    createText(f, 'Label', label, 14, 8, 11, COL.gray);
    createText(f, 'Value', hint, 14, 32, 14, COL.dark);
    return f;
  };

  makeField('Field / Name', 'Название', 'Например, Витамин D3', 86);
  makeField('Field / Dosage', 'Дозировка', '500 мг / 1 таблетка', 166);
  makeField('Field / Form', 'Форма выпуска', 'Таблетки ▼', 246);
  makeField('Field / Note', 'Заметка', 'после еды', 326);
  makeField('Field / Time', 'Время приёма', '08:00', 406);

  const save = createFrame(add, 'Button / Save', 16, H - 100, W - 32, 52, COL.teal, 16);
  createText(save, 'Label', 'Сохранить', 128, 16, 15, COL.white, true);

  // ===== PROTOTYPE СВЯЗИ =====
  function link(from: FrameNode, to: FrameNode) {
    from.reactions = [
      {
        trigger: { type: 'ON_CLICK' },
        action: {
          type: 'NODE',
          destinationId: to.id,
          navigation: 'NAVIGATE',
          transition: { type: 'SMART_ANIMATE', easing: 'EASE_IN_AND_OUT', duration: 0.3 },
        },
      },
    ];
  }

  // Нижняя навигация: Сегодня -> Лекарства, Статистика
  link(navMeds, meds);
  link(navStats, stats);

  // На экране Лекарства
  link(mNavToday, today);
  link(mNavStats, stats);
  link(fab, add);

  // На экране Статистика
  link(sNavToday, today);
  link(sNavMeds, meds);

  // На экране Добавления
  link(aHeader, meds); // стрелка назад в хедере
  link(save, meds);    // сохранить -> назад к списку

  // Кнопки на "Сегодня" (для наглядности)
  link(c1, meds);
  link(c2, meds);

  figma.viewport.scrollAndZoomIntoView([today, meds, stats, add]);
  figma.notify('Готово: слои и prototype-связи созданы');
}

main().catch((e) => {
  figma.notify('Ошибка: ' + e.message, { error: true });
  console.error(e);
});

figma.ui.onmessage = (m) => {
  if (m.type === 'close') figma.closePlugin();
};