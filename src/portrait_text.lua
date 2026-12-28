--The names of the portrait settings an unsure player looks for, in the languages of the
--game, and in Bulgarian for the mod that adds it. The others are in English for all.

local TEXT = {
  ['en-us'] = {accessibility = 'Accessibility', menus = 'Menus', texts = 'Descriptions', buttons = 'Buttons', table = 'Score Panel, Shop and Blinds',
    readable = 'Readabletro (smooth font and cards)', actions = 'Buy, Use and Sell', both = 'Buttons and Dragging', only_buttons = 'Buttons', dragging = 'Dragging',
    run_info = 'Run Info/Options Button Position'},
  de = {accessibility = 'Lesbarkeit', menus = 'Menüs', texts = 'Beschreibungen', buttons = 'Tasten', table = 'Punkte, Shop und Blinds',
    readable = 'Readabletro (glatte Schrift und Karten)', actions = 'Kaufen, Verwenden, Verkaufen', both = 'Tasten und Ziehen', only_buttons = 'Tasten', dragging = 'Ziehen'},
  es_419 = {accessibility = 'Accesibilidad', menus = 'Menús', texts = 'Descripciones', buttons = 'Botones', table = 'Puntos, tienda y ciegas',
    readable = 'Readabletro (letra y cartas suaves)', actions = 'Comprar, usar y vender', both = 'Botones y arrastrar', only_buttons = 'Botones', dragging = 'Arrastrar'},
  es_ES = {accessibility = 'Accesibilidad', menus = 'Menús', texts = 'Descripciones', buttons = 'Botones', table = 'Puntos, tienda y ciegas',
    readable = 'Readabletro (letra y cartas suaves)', actions = 'Comprar, usar y vender', both = 'Botones y arrastrar', only_buttons = 'Botones', dragging = 'Arrastrar'},
  fr = {accessibility = 'Accessibilité', menus = 'Menus', texts = 'Descriptions', buttons = 'Boutons', table = 'Score, magasin et Blindes',
    readable = 'Readabletro (police et cartes lissées)', actions = 'Acheter, utiliser et vendre', both = 'Boutons et glisser', only_buttons = 'Boutons', dragging = 'Glisser'},
  id = {accessibility = 'Aksesibilitas', menus = 'Menu', texts = 'Deskripsi', buttons = 'Tombol', table = 'Skor, Toko, dan Blind',
    readable = 'Readabletro (huruf dan kartu halus)', actions = 'Beli, Pakai, dan Jual', both = 'Tombol dan Seret', only_buttons = 'Tombol', dragging = 'Seret'},
  it = {accessibility = 'Accessibilità', menus = 'Menu', texts = 'Descrizioni', buttons = 'Pulsanti', table = 'Punti, negozio e bui',
    readable = 'Readabletro (testo e carte levigati)', actions = 'Compra, usa e vendi', both = 'Pulsanti e trascinamento', only_buttons = 'Pulsanti', dragging = 'Trascinamento'},
  ja = {accessibility = 'アクセシビリティ', menus = 'メニュー', texts = '説明', buttons = 'ボタン', table = 'スコア・ショップ・ブラインド',
    readable = 'Readabletro（滑らかな文字とカード）', actions = '購入・使用・売却', both = 'ボタンとドラッグ', only_buttons = 'ボタン', dragging = 'ドラッグ'},
  ko = {accessibility = '접근성', menus = '메뉴', texts = '설명', buttons = '버튼', table = '점수판, 상점, 블라인드',
    readable = 'Readabletro (부드러운 글꼴과 카드)', actions = '구매, 사용, 판매', both = '버튼과 드래그', only_buttons = '버튼', dragging = '드래그'},
  nl = {accessibility = 'Leesbaarheid', menus = "Menu's", texts = 'Beschrijvingen', buttons = 'Knoppen', table = 'Score, winkel en blinds',
    readable = 'Readabletro (gladde letters en kaarten)', actions = 'Kopen, gebruiken en verkopen', both = 'Knoppen en slepen', only_buttons = 'Knoppen', dragging = 'Slepen'},
  pl = {accessibility = 'Dostępność', menus = 'Menu', texts = 'Opisy', buttons = 'Przyciski', table = 'Wynik, sklep i przeszkadzajki',
    readable = 'Readabletro (gładka czcionka i karty)', actions = 'Kupowanie, użycie i sprzedaż', both = 'Przyciski i przeciąganie', only_buttons = 'Przyciski', dragging = 'Przeciąganie'},
  pt_BR = {accessibility = 'Acessibilidade', menus = 'Menus', texts = 'Descrições', buttons = 'Botões', table = 'Pontos, loja e blinds',
    readable = 'Readabletro (letra e cartas suaves)', actions = 'Comprar, usar e vender', both = 'Botões e arrastar', only_buttons = 'Botões', dragging = 'Arrastar'},
  ru = {accessibility = 'Доступность', menus = 'Меню', texts = 'Описания', buttons = 'Кнопки', table = 'Счёт, магазин и блайнды',
    readable = 'Readabletro (гладкие шрифт и карты)', actions = 'Покупка, применение, продажа', both = 'Кнопки и перетаскивание', only_buttons = 'Кнопки', dragging = 'Перетаскивание'},
  zh_CN = {accessibility = '辅助功能', menus = '菜单', texts = '说明', buttons = '按钮', table = '计分板、商店和盲注',
    readable = 'Readabletro（平滑字体和卡牌）', actions = '购买、使用和售出', both = '按钮和拖动', only_buttons = '按钮', dragging = '拖动'},
  zh_TW = {accessibility = '輔助功能', menus = '選單', texts = '說明', buttons = '按鈕', table = '計分板、商店和盲注',
    readable = 'Readabletro（平滑字體和卡牌）', actions = '購買、使用和賣出', both = '按鈕和拖曳', only_buttons = '按鈕', dragging = '拖曳'},
  bg = {accessibility = 'Достъпност', menus = 'Менюта', texts = 'Описания', buttons = 'Бутони', table = 'Точки, магазин и блайндове',
    readable = 'Readabletro (гладки букви и карти)', actions = 'Купуване, ползване и продажба', both = 'Бутони и влачене', only_buttons = 'Бутони', dragging = 'Влачене',
    run_info = 'Място на Партия Инфо/Опции'},
}

function portrait_text(name)
  return (TEXT[G.SETTINGS.language] or TEXT['en-us'])[name] or TEXT['en-us'][name]
end
