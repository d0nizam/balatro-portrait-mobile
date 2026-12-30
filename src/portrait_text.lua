--The names of the portrait settings an unsure player looks for, in the languages of the
--game, and in Bulgarian for the mod that adds it.

local TEXT = {
  ['en-us'] = {picker = 'Card Buttons', put_back = 'PUT BACK', move = 'MOVE', moved = 'DONE',
    accessibility = 'Accessibility', menus = 'Menus', texts = 'Descriptions', popups = 'Messages over Cards', buttons = 'Buttons', table = 'Score Panel, Shop and Blinds',
    readable = 'Readabletro (smooth font and cards)', actions = 'Buy, Use and Sell', both = 'Buttons and Dragging', only_buttons = 'Buttons', dragging = 'Dragging',
    hand_actions = 'Play and Discard', buttons_swiping = 'Buttons and Swiping', swiping = 'Swiping',
    run_info = 'Run Info/Options Button Position'},
  de = {picker = 'Tasten für Karten', put_back = 'ZURÜCKLEGEN', move = 'SCHIEBEN', moved = 'FERTIG',
    accessibility = 'Lesbarkeit', menus = 'Menüs', texts = 'Beschreibungen', popups = 'Meldungen über Karten', buttons = 'Tasten', table = 'Punkte, Shop und Blinds',
    readable = 'Readabletro (glatte Schrift und Karten)', actions = 'Kaufen, Verwenden, Verkaufen', both = 'Tasten und Ziehen', only_buttons = 'Tasten', dragging = 'Ziehen',
    hand_actions = 'Spielen und Abwerfen', buttons_swiping = 'Tasten und Wischen', swiping = 'Wischen'},
  es_419 = {picker = 'Botones para las cartas', put_back = 'DEVOLVER', move = 'MOVER', moved = 'LISTO',
    accessibility = 'Accesibilidad', menus = 'Menús', texts = 'Descripciones', popups = 'Mensajes sobre las cartas', buttons = 'Botones', table = 'Puntos, tienda y ciegas',
    readable = 'Readabletro (letra y cartas suaves)', actions = 'Comprar, usar y vender', both = 'Botones y arrastrar', only_buttons = 'Botones', dragging = 'Arrastrar',
    hand_actions = 'Jugar y descartar', buttons_swiping = 'Botones y deslizar', swiping = 'Deslizar'},
  es_ES = {picker = 'Botones para las cartas', put_back = 'DEVOLVER', move = 'MOVER', moved = 'LISTO',
    accessibility = 'Accesibilidad', menus = 'Menús', texts = 'Descripciones', popups = 'Mensajes sobre las cartas', buttons = 'Botones', table = 'Puntos, tienda y ciegas',
    readable = 'Readabletro (letra y cartas suaves)', actions = 'Comprar, usar y vender', both = 'Botones y arrastrar', only_buttons = 'Botones', dragging = 'Arrastrar',
    hand_actions = 'Jugar y descartar', buttons_swiping = 'Botones y deslizar', swiping = 'Deslizar'},
  fr = {picker = 'Boutons pour les cartes', put_back = 'REPOSER', move = 'DÉPLACER', moved = 'TERMINÉ',
    accessibility = 'Accessibilité', menus = 'Menus', texts = 'Descriptions', popups = 'Messages sur les cartes', buttons = 'Boutons', table = 'Score, magasin et Blindes',
    readable = 'Readabletro (police et cartes lissées)', actions = 'Acheter, utiliser et vendre', both = 'Boutons et glisser', only_buttons = 'Boutons', dragging = 'Glisser',
    hand_actions = 'Jouer et défausser', buttons_swiping = 'Boutons et balayage', swiping = 'Balayage'},
  id = {picker = 'Tombol untuk kartu', put_back = 'KEMBALIKAN', move = 'PINDAH', moved = 'SELESAI',
    accessibility = 'Aksesibilitas', menus = 'Menu', texts = 'Deskripsi', popups = 'Pesan di atas Kartu', buttons = 'Tombol', table = 'Skor, Toko, dan Blind',
    readable = 'Readabletro (huruf dan kartu halus)', actions = 'Beli, Pakai, dan Jual', both = 'Tombol dan Seret', only_buttons = 'Tombol', dragging = 'Seret',
    hand_actions = 'Mainkan dan Buang', buttons_swiping = 'Tombol dan Usap', swiping = 'Usap'},
  it = {picker = 'Pulsanti per le carte', put_back = 'RIMETTI', move = 'SPOSTA', moved = 'FATTO',
    accessibility = 'Accessibilità', menus = 'Menu', texts = 'Descrizioni', popups = 'Messaggi sulle carte', buttons = 'Pulsanti', table = 'Punti, negozio e bui',
    readable = 'Readabletro (testo e carte levigati)', actions = 'Compra, usa e vendi', both = 'Pulsanti e trascinamento', only_buttons = 'Pulsanti', dragging = 'Trascinamento',
    hand_actions = 'Gioca e scarta', buttons_swiping = 'Pulsanti e scorrimento', swiping = 'Scorrimento'},
  ja = {picker = 'カード操作ボタン', put_back = '戻す', move = '移動', moved = '完了',
    accessibility = 'アクセシビリティ', menus = 'メニュー', texts = '説明', popups = 'カード上のメッセージ', buttons = 'ボタン', table = 'スコア・ショップ・ブラインド',
    readable = 'Readabletro（滑らかな文字とカード）', actions = '購入・使用・売却', both = 'ボタンとドラッグ', only_buttons = 'ボタン', dragging = 'ドラッグ',
    hand_actions = 'プレイ・ディスカード', buttons_swiping = 'ボタンとスワイプ', swiping = 'スワイプ'},
  ko = {picker = '카드 조작 버튼', put_back = '되돌리기', move = '이동', moved = '완료',
    accessibility = '접근성', menus = '메뉴', texts = '설명', popups = '카드 위 메시지', buttons = '버튼', table = '점수판, 상점, 블라인드',
    readable = 'Readabletro (부드러운 글꼴과 카드)', actions = '구매, 사용, 판매', both = '버튼과 드래그', only_buttons = '버튼', dragging = '드래그',
    hand_actions = '플레이와 버리기', buttons_swiping = '버튼과 스와이프', swiping = '스와이프'},
  nl = {picker = 'Knoppen voor kaarten', put_back = 'TERUGLEGGEN', move = 'SCHUIVEN', moved = 'KLAAR',
    accessibility = 'Leesbaarheid', menus = "Menu's", texts = 'Beschrijvingen', popups = 'Meldingen boven kaarten', buttons = 'Knoppen', table = 'Score, winkel en blinds',
    readable = 'Readabletro (gladde letters en kaarten)', actions = 'Kopen, gebruiken en verkopen', both = 'Knoppen en slepen', only_buttons = 'Knoppen', dragging = 'Slepen',
    hand_actions = 'Spelen en weggooien', buttons_swiping = 'Knoppen en vegen', swiping = 'Vegen'},
  pl = {picker = 'Przyciski do kart', put_back = 'ODŁÓŻ', move = 'PRZESUŃ', moved = 'GOTOWE',
    accessibility = 'Dostępność', menus = 'Menu', texts = 'Opisy', popups = 'Komunikaty nad kartami', buttons = 'Przyciski', table = 'Wynik, sklep i przeszkadzajki',
    readable = 'Readabletro (gładka czcionka i karty)', actions = 'Kupowanie, użycie i sprzedaż', both = 'Przyciski i przeciąganie', only_buttons = 'Przyciski', dragging = 'Przeciąganie',
    hand_actions = 'Zagrywanie i odrzucanie', buttons_swiping = 'Przyciski i przesuwanie', swiping = 'Przesuwanie'},
  pt_BR = {picker = 'Botões para as cartas', put_back = 'DEVOLVER', move = 'MOVER', moved = 'PRONTO',
    accessibility = 'Acessibilidade', menus = 'Menus', texts = 'Descrições', popups = 'Mensagens sobre as cartas', buttons = 'Botões', table = 'Pontos, loja e blinds',
    readable = 'Readabletro (letra e cartas suaves)', actions = 'Comprar, usar e vender', both = 'Botões e arrastar', only_buttons = 'Botões', dragging = 'Arrastar',
    hand_actions = 'Jogar e descartar', buttons_swiping = 'Botões e deslizar', swiping = 'Deslizar'},
  ru = {picker = 'Кнопки для карт', put_back = 'ВЕРНУТЬ', move = 'СДВИНУТЬ', moved = 'ГОТОВО',
    accessibility = 'Доступность', menus = 'Меню', texts = 'Описания', popups = 'Надписи над картами', buttons = 'Кнопки', table = 'Счёт, магазин и блайнды',
    readable = 'Readabletro (гладкие шрифт и карты)', actions = 'Покупка, применение, продажа', both = 'Кнопки и перетаскивание', only_buttons = 'Кнопки', dragging = 'Перетаскивание',
    hand_actions = 'Игра и сброс', buttons_swiping = 'Кнопки и свайпы', swiping = 'Свайпы'},
  zh_CN = {picker = '卡牌操作按钮', put_back = '放回', move = '移动', moved = '完成',
    accessibility = '辅助功能', menus = '菜单', texts = '说明', popups = '卡牌上的提示', buttons = '按钮', table = '计分板、商店和盲注',
    readable = 'Readabletro（平滑字体和卡牌）', actions = '购买、使用和售出', both = '按钮和拖动', only_buttons = '按钮', dragging = '拖动',
    hand_actions = '出牌和弃牌', buttons_swiping = '按钮和滑动', swiping = '滑动'},
  zh_TW = {picker = '卡牌操作按鈕', put_back = '放回', move = '移動', moved = '完成',
    accessibility = '輔助功能', menus = '選單', texts = '說明', popups = '卡牌上的提示', buttons = '按鈕', table = '計分板、商店和盲注',
    readable = 'Readabletro（平滑字體和卡牌）', actions = '購買、使用和賣出', both = '按鈕和拖曳', only_buttons = '按鈕', dragging = '拖曳',
    hand_actions = '出牌和棄牌', buttons_swiping = '按鈕和滑動', swiping = '滑動'},
  bg = {picker = 'Бутони за картите', put_back = 'ВЪРНИ', move = 'ПРЕМЕСТИ', moved = 'ГОТОВО',
    accessibility = 'Достъпност', menus = 'Менюта', texts = 'Описания', popups = 'Надписи над картите', buttons = 'Бутони', table = 'Точки, магазин и блайндове',
    readable = 'Readabletro (гладки букви и карти)', actions = 'Купуване, ползване и продажба', both = 'Бутони и влачене', only_buttons = 'Бутони', dragging = 'Влачене',
    hand_actions = 'Изиграване и изхвърляне', buttons_swiping = 'Бутони и плъзгане', swiping = 'Плъзгане',
    run_info = 'Място на Партия Инфо/Опции'},
}

function portrait_text(name)
  return (TEXT[G.SETTINGS.language] or TEXT['en-us'])[name] or TEXT['en-us'][name]
end

--The other settings, by what they are called in English. A language without them says that.
local WORDS = {
  bg = {
    ['Layout'] = 'Подредба', ['Classic'] = 'Класическа', ['One-Thumb'] = 'С един палец', ['Focus'] = 'Фокус',
    ['Left or Right Hand'] = 'Водеща ръка', ['Left Hand'] = 'Лява', ['Right Hand'] = 'Дясна',
    ['Run Info/Options (middle)'] = 'Партия Инфо/Опции (в средата)', ['Options/Run Info (middle)'] = 'Опции/Партия Инфо (в средата)',
    ['Run Info/Options (left)'] = 'Партия Инфо/Опции (вляво)', ['Options/Run Info (left)'] = 'Опции/Партия Инфо (вляво)',
    ['Run Info/Options (right)'] = 'Партия Инфо/Опции (вдясно)', ['Options/Run Info (right)'] = 'Опции/Партия Инфо (вдясно)',
    ['Haptic Feedback'] = 'Вибрация', ['Off'] = 'Изкл.', ['Light'] = 'Слаба', ['Medium'] = 'Средна', ['Strong'] = 'Силна',
    ['Orientation'] = 'Ориентация', ['Portrait'] = 'Портретна', ['Landscape'] = 'Пейзажна',
    ['Frame Rate'] = 'Кадри в секунда', ['Screen'] = 'Като екрана',
  },
}

--One of them, or a list's options.
function portrait_say(words)
  local own = WORDS[G.SETTINGS.language] or {}
  if type(words) ~= 'table' then return own[words] or words end
  local said = {}
  for k, word in ipairs(words) do said[k] = own[word] or word end
  return said
end
