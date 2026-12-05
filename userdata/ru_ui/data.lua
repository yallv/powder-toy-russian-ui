-- Complete Russian database & runtime catalog builder for The Powder Toy v100.1
local utf8 = require("ru_ui.utf8_util")
local icons = require("ru_ui.icons")

local M = {}

-- 12 intuitive Russian categories
M.CATEGORIES = {
	{ id = "popular",    name = "Главные",        short = "Топ",    icon = "cat_popular",    color = {250, 204,  21} },
	{ id = "powders",    name = "Сыпучие",        short = "Сып.",   icon = "cat_powders",    color = {210, 170, 109} },
	{ id = "liquids",    name = "Жидкости",       short = "Жидк.",  icon = "cat_liquids",    color = { 56, 189, 248} },
	{ id = "gases",      name = "Газы и Огонь",   short = "Газы",   icon = "cat_gases",      color = {249, 115,  22} },
	{ id = "solids",     name = "Твёрдые",        short = "Твёрд.", icon = "cat_solids",     color = {148, 163, 184} },
	{ id = "explosives", name = "Взрывчатка",     short = "Взрыв",  icon = "cat_explosives", color = {239,  68,  68} },
	{ id = "elec",       name = "Электричество",  short = "Ток",    icon = "cat_elec",       color = {234, 179,   8} },
	{ id = "nuclear",    name = "Ядерное",        short = "Ядро",   icon = "cat_nuclear",    color = {132, 204,  22} },
	{ id = "special",    name = "Особые и Живые", short = "Живое",  icon = "cat_special",    color = {192, 132, 252} },
	{ id = "walls",      name = "Стены",          short = "Стены",  icon = "cat_walls",      color = {185,  90,  90} },
	{ id = "tools",      name = "Инструменты",    short = "Инстр.", icon = "cat_tools",      color = { 45, 212, 191} },
	{ id = "deco",       name = "Краски и Декор", short = "Декор",  icon = "cat_deco",       color = {236,  72, 153} },
}

-- Curated starter / most-loved items for the "Главные" (Top) tab
M.POPULAR_ORDER = {
	"DEFAULT_PT_WATR",
	"DEFAULT_PT_FIRE",
	"DEFAULT_PT_SAND",
	"DEFAULT_PT_WOOD",
	"DEFAULT_PT_STNE",
	"DEFAULT_PT_GUNP",
	"DEFAULT_PT_BANG",
	"DEFAULT_PT_PLEX",
	"DEFAULT_PT_BOMB",
	"DEFAULT_PT_LAVA",
	"DEFAULT_PT_ICEI",
	"DEFAULT_PT_ACID",
	"DEFAULT_PT_BASE",
	"DEFAULT_PT_SEED",
	"DEFAULT_PT_METL",
	"DEFAULT_PT_BTRY",
	"DEFAULT_PT_SPRK",
	"DEFAULT_PT_STKM",
	"DEFAULT_PT_CLNE",
	"DEFAULT_PT_PRTI",
	"DEFAULT_PT_PRTO",
	"DEFAULT_TOOL_HEAT",
	"DEFAULT_TOOL_COOL",
	"DEFAULT_PT_NONE",
}

-- Complete dictionary of Russian names, descriptions, categories, and picture keys
M.ENTRIES = {
	-- === СЫПУЧИЕ (POWDERS) ===
	DEFAULT_PT_DUST = { ru = "Пыль",       cat = "powders", icon = "dust",       desc = "Лёгкая горючая пыль. Быстро вспыхивает от огня или искры." },
	DEFAULT_PT_SAND = { ru = "Песок",      cat = "powders", icon = "sand",       desc = "Обычный тяжёлый песок. При сильном нагреве плавится в стекло." },
	DEFAULT_PT_SALT = { ru = "Соль",       cat = "powders", icon = "salt",       desc = "Кристаллы соли. Растворяются в воде, превращая её в солёную." },
	DEFAULT_PT_SNOW = { ru = "Снег",       cat = "powders", icon = "snow",       desc = "Лёгкий снег. Быстро тает в воду и охлаждает тёплые объекты." },
	DEFAULT_PT_COAL = { ru = "Уголь",      cat = "powders", icon = "coal",       desc = "Твёрдый уголь. Горит медленно и долго, сильно нагреваясь и краснея." },
	DEFAULT_PT_BCOL = { ru = "Уголь крош.",cat = "powders", icon = "coal",       desc = "Дроблёный уголь. Сыпучие угли, образующиеся при разрушении угля." },
	DEFAULT_PT_SAWD = { ru = "Опилки",     cat = "powders", icon = "tpl_powder", desc = "Древесные опилки. Плавают на поверхности воды и легко горят." },
	DEFAULT_PT_PQRT = { ru = "Кварц пыль", cat = "powders", icon = "tpl_powder", desc = "Измельчённый кварц. При нагреве плавится в стекло." },
	DEFAULT_PT_BGLA = { ru = "Осколки",    cat = "powders", icon = "tpl_powder", desc = "Битое стекло. Образуется при разрушении стекла давлением." },
	DEFAULT_PT_BRMT = { ru = "Металл пыль",cat = "powders", icon = "tpl_powder", desc = "Порошок металла. Образуется при разрушении ломающегося металла." },
	DEFAULT_PT_CLST = { ru = "Глина",      cat = "powders", icon = "tpl_powder", desc = "Глиняная пыль. При смешивании с водой образует густую пасту." },
	DEFAULT_PT_YEST = { ru = "Дрожжи",     cat = "powders", icon = "tpl_powder", desc = "Живые дрожжи. Размножаются в тепле (~37°C), погибают от жара." },
	DEFAULT_PT_DYST = { ru = "Сух. дрожжи",cat = "powders", icon = "tpl_powder", desc = "Погибшие дрожжи. Превращаются в пепел или горят при нагреве." },
	DEFAULT_PT_FRZZ = { ru = "Крио-пыль",  cat = "powders", icon = "snow",       desc = "Морозный порошок. При таянии создаёт лёд, который всё замораживает." },
	DEFAULT_PT_GRAV = { ru = "Грав. пыль",  cat = "powders", icon = "tpl_powder", desc = "Сверхлёгкая пыль. Меняет цвет в зависимости от скорости полёта." },
	DEFAULT_PT_ANAR = { ru = "Анти-пыль",  cat = "powders", icon = "tpl_powder", desc = "Антигравитационная пыль. Летит вверх и горит холодным пламенем." },
	DEFAULT_PT_SEED = { ru = "Семена",     cat = "powders", icon = "seed",       desc = "Семена растений. Посадите на песок и полейте водой - вырастет дерево!" },
	DEFAULT_PT_FSEP = { ru = "Предохр.",   cat = "powders", icon = "tpl_powder", desc = "Порошок-предохранитель. Горит без взрыва при нагреве." },
	DEFAULT_PT_CRMC = { ru = "Керамика",   cat = "powders", icon = "tpl_solid",  desc = "Огнеупорная керамика. Не плавится даже при высоких температурах." },
	DEFAULT_PT_STNE = { ru = "Камень",     cat = "powders", icon = "stone",      desc = "Тяжёлые каменные частицы. При сильном нагреве плавятся в лаву." },
	DEFAULT_PT_BVBR = { ru = "Крош.вибран.",cat = "powders", icon = "tpl_powder", desc = "Разрушенный вибраниум. Сыпучие частицы, хранящие энергию." },

	-- === ЖИДКОСТИ (LIQUIDS) ===
	DEFAULT_PT_WATR = { ru = "Вода",       cat = "liquids", icon = "water",      desc = "Обычная вода. Проводит электричество, тушит огонь, испаряется в пар." },
	DEFAULT_PT_DSTW = { ru = "Дист. вода", cat = "liquids", icon = "water",      desc = "Чистая дистиллированная вода. Не проводит электрический ток." },
	DEFAULT_PT_SLTW = { ru = "Солёная в.", cat = "liquids", icon = "water",      desc = "Солёная вода. Отлично проводит ток и замерзает хуже обычной воды." },
	DEFAULT_PT_CBNW = { ru = "Газировка",  cat = "liquids", icon = "soap",       desc = "Газированная вода. Выделяет пузырьки углекислого газа (CO2)." },
	DEFAULT_PT_OIL  = { ru = "Нефть",      cat = "liquids", icon = "oil",        desc = "Горючее масло. Плавает на воде, при нагреве образует горючий газ." },
	DEFAULT_PT_DESL = { ru = "Дизель",     cat = "liquids", icon = "oil",        desc = "Дизельное топливо. Взрывается при высоком давлении и температуре." },
	DEFAULT_PT_LAVA = { ru = "Лава",       cat = "liquids", icon = "lava",       desc = "Раскалённый расплав. Поджигает всё вокруг и застывает при охлаждении." },
	DEFAULT_PT_ACID = { ru = "Кислота",    cat = "liquids", icon = "acid",       desc = "Едкая кислота. Растворяет почти все материалы, кроме стекла и угля." },
	DEFAULT_PT_BASE = { ru = "Щёлочь",     cat = "liquids", icon = "base",       desc = "Едкая щёлочь. Разрушает металлы и нейтрализует кислоту в солёную воду." },
	DEFAULT_PT_MERC = { ru = "Ртуть",      cat = "liquids", icon = "mercury",    desc = "Жидкий металл. Расширяется от тепла, хорошо проводит электричество." },
	DEFAULT_PT_SOAP = { ru = "Мыло",       cat = "liquids", icon = "soap",       desc = "Мыльный раствор. Создаёт пузыри, смывает краску и лечит вирус." },
	DEFAULT_PT_MWAX = { ru = "Жидк. воск", cat = "liquids", icon = "wax",        desc = "Расплавленный воск. Застывает обратно в твёрдый воск при +45°C." },
	DEFAULT_PT_LNTG = { ru = "Жидк. азот", cat = "liquids", icon = "ice",        desc = "Сверххолодный жидкий азот (-196°C). Мгновенно замораживает всё." },
	DEFAULT_PT_LO2  = { ru = "Жидк. кисл.",cat = "liquids", icon = "water",      desc = "Жидкий кислород. Очень холодный, бурно вспыхивает от огня." },
	DEFAULT_PT_FRZW = { ru = "Мороз-вода", cat = "liquids", icon = "ice",        desc = "Переохлаждённая жидкость из крио-пыли. Легко превращается в крио-лёд." },
	DEFAULT_PT_RFRG = { ru = "Хладагент",  cat = "liquids", icon = "tpl_gas",    desc = "Газ-хладагент. Охлаждается при расширении и нагревается при сжатии." },
	DEFAULT_PT_RFGL = { ru = "Жид. хлад.", cat = "liquids", icon = "tpl_liquid", desc = "Жидкий хладагент под давлением. Используется в тепловых насосах." },
	DEFAULT_PT_PSTE = { ru = "Паста",      cat = "liquids", icon = "tpl_liquid", desc = "Вязкая паста из глины и воды. Затвердевает под давлением." },
	DEFAULT_PT_GEL  = { ru = "Гель",       cat = "liquids", icon = "tpl_liquid", desc = "Липкий гель. Замедляет и удерживает частицы внутри себя." },
	DEFAULT_PT_GOO  = { ru = "Слизь",      cat = "liquids", icon = "tpl_liquid", desc = "Деформирующаяся вязкая субстанция. Реагирует на давление." },
	DEFAULT_PT_GLOW = { ru = "Светяшка",   cat = "liquids", icon = "tpl_liquid", desc = "Люминофор. Светится ярче при повышении температуры и давления." },
	DEFAULT_PT_BIZR = { ru = "Бизарр",     cat = "liquids", icon = "tpl_liquid", desc = "Странная жидкость. Меняет цвет от температуры, реагирует с электронами." },

	-- === ГАЗЫ И ОГОНЬ (GASES) ===
	DEFAULT_PT_FIRE = { ru = "Огонь",      cat = "gases",   icon = "fire",       desc = "Горячее пламя. Поджигает горючие материалы и нагревает воздух." },
	DEFAULT_PT_PLSM = { ru = "Плазма",     cat = "gases",   icon = "plasma",     desc = "Сверхгорячая ионизированная плазма. Плавит почти всё на пути." },
	DEFAULT_PT_HFLM = { ru = "Холод. ог.", cat = "gases",   icon = "tpl_gas",    desc = "Субнулевое пламя. Горит холодом и замораживает, а не нагревает." },
	DEFAULT_PT_SMKE = { ru = "Дым",        cat = "gases",   icon = "smoke",      desc = "Дым от горения. Поднимается вверх с потоками тёплого воздуха." },
	DEFAULT_PT_WTRV = { ru = "Пар",        cat = "gases",   icon = "steam",      desc = "Водяной пар. Поднимается вверх и конденсируется обратно в воду." },
	DEFAULT_PT_FOG  = { ru = "Туман",      cat = "gases",   icon = "steam",      desc = "Холодный туман. Может впитывать газы и конденсироваться на стенах." },
	DEFAULT_PT_GAS  = { ru = "Газ",        cat = "gases",   icon = "tpl_gas",    desc = "Горючий природный газ. Взрывается от искры и пламени." },
	DEFAULT_PT_H2   = { ru = "Водород",    cat = "gases",   icon = "tpl_gas",    desc = "Лёгкий взрывоопасный газ. Горит ярче вместе с кислородом." },
	DEFAULT_PT_O2   = { ru = "Кислород",   cat = "gases",   icon = "tpl_gas",    desc = "Кислород. Поддерживает горение и усиливает пламя и взрывы." },
	DEFAULT_PT_CO2  = { ru = "Углек. газ", cat = "gases",   icon = "smoke",      desc = "Тяжёлый углекислый газ. Гасит пламя; при охлаждении даёт сухой лёд." },
	DEFAULT_PT_NBLE = { ru = "Инерт. газ", cat = "gases",   icon = "plasma",     desc = "Благородный газ. Светится ярким неоном, когда через него идёт ток." },
	DEFAULT_PT_BOYL = { ru = "Газ Бойля",  cat = "gases",   icon = "tpl_gas",    desc = "Термогаз. Сильно расширяется при нагреве и сжимается на холоде." },
	DEFAULT_PT_CAUS = { ru = "Едкий газ",  cat = "gases",   icon = "acid",       desc = "Газообразная кислота. Разъедает материалы прямо в воздухе." },
	DEFAULT_PT_BIZRG= { ru = "Бизарр-газ", cat = "gases",   icon = "tpl_gas",    desc = "Газообразная форма вещества Бизарр." },

	-- === ТВЁРДЫЕ (SOLIDS) ===
	DEFAULT_PT_WOOD = { ru = "Дерево",     cat = "solids",  icon = "wood",       desc = "Обычная древесина. Не падает, горит и превращается в угли." },
	DEFAULT_PT_BRCK = { ru = "Кирпич",     cat = "solids",  icon = "wall_brick", desc = "Прочный кирпич. Ломается от сильного взрыва или высокого давления." },
	DEFAULT_PT_ROCK = { ru = "Порода",     cat = "solids",  icon = "stone",      desc = "Твёрдая горная порода. Плавится в различные минералы и лаву." },
	DEFAULT_PT_CNCT = { ru = "Бетон",      cat = "solids",  icon = "stone",      desc = "Бетонная пыль/порошок. Тяжёлый, не горит, сыпучий строительный блок." },
	DEFAULT_PT_DMND = { ru = "Алмаз",      cat = "solids",  icon = "diamond",    desc = "Неразрушимый алмаз. Не плавится, не горит, не ломается ничем." },
	DEFAULT_PT_GLAS = { ru = "Стекло",     cat = "solids",  icon = "glass",      desc = "Прозрачное стекло. Пропускает лазеры и свет, бьётся от взрывов." },
	DEFAULT_PT_QRTZ = { ru = "Кварц",      cat = "solids",  icon = "crystal",    desc = "Прочный кристалл кварца. Бьётся от резкого перепада температур." },
	DEFAULT_PT_ICEI = { ru = "Лёд",        cat = "solids",  icon = "ice",        desc = "Твёрдый лёд. Охлаждает воздух, тает в воду, крошится под давлением." },
	DEFAULT_PT_DRIC = { ru = "Сухой лёд",  cat = "solids",  icon = "ice",        desc = "Замёрзший CO2. Сильно охлаждает и испаряется сразу в газ." },
	DEFAULT_PT_NICE = { ru = "Твёрд. азот",cat = "solids",  icon = "ice",        desc = "Замороженный азот. Очень холодный, плавится в жидкий азот." },
	DEFAULT_PT_RIME = { ru = "Иней",       cat = "solids",  icon = "snow",       desc = "Кристаллы инея. Образуются из тумана на холоде и впитывают газы." },
	DEFAULT_PT_WAX  = { ru = "Воск",       cat = "solids",  icon = "wax",        desc = "Горючий твёрдый воск. Легко плавится при умеренном нагреве." },
	DEFAULT_PT_PLNT = { ru = "Растение",   cat = "solids",  icon = "plant",      desc = "Живое растение. Пьёт воду и быстро разрастается вверх." },
	DEFAULT_PT_VINE = { ru = "Лиана",      cat = "solids",  icon = "plant",      desc = "Вьющаяся лиана. Растёт вдоль деревянных блоков." },
	DEFAULT_PT_SPNG = { ru = "Губка",      cat = "solids",  icon = "sponge",     desc = "Пористая губка. Впитывает воду и отдаёт её при нагреве или сжатии." },
	DEFAULT_PT_TTAN = { ru = "Титан",      cat = "solids",  icon = "metal",      desc = "Сверхпрочный металл. Выдерживает огромные взрывы, блокирует давление." },
	DEFAULT_PT_IRON = { ru = "Железо",     cat = "solids",  icon = "metal",      desc = "Прочное железо. Проводит ток и ржавеет от воды, соли или щёлочи." },
	DEFAULT_PT_BMTL = { ru = "Лом. металл",cat = "solids",  icon = "metal",      desc = "Хрупкий металл. Проводит ток, но разрушается от давления и ржавеет." },
	DEFAULT_PT_GOLD = { ru = "Золото",     cat = "solids",  icon = "gold",       desc = "Благородный металл. Отлично проводит ток, не ржавеет и не растворяется." },
	DEFAULT_PT_TUNG = { ru = "Вольфрам",   cat = "solids",  icon = "metal",      desc = "Тугоплавкий металл. Светится от сильного тока и жара (нить накала)." },
	DEFAULT_PT_PTNM = { ru = "Платина",    cat = "solids",  icon = "metal",      desc = "Катализатор. Ускоряет химические и термоядерные реакции, не ржавеет." },
	DEFAULT_PT_SLCN = { ru = "Кремний",    cat = "solids",  icon = "tpl_solid",  desc = "Полупроводник. Используется для создания стекла и электроники." },
	DEFAULT_PT_INSL = { ru = "Изолятор",   cat = "solids",  icon = "tpl_solid",  desc = "Тепло- и электроизолятор. Блокирует тепло, ток и радиацию." },
	DEFAULT_PT_PSTS = { ru = "Твёрд.паста",cat = "solids",  icon = "tpl_solid",  desc = "Затвердевшая глиняная паста." },
	DEFAULT_PT_SHLD1= { ru = "Щит",        cat = "solids",  icon = "tpl_solid",  desc = "Энергетический щит. Разрастается вокруг искры, разрушается давлением." },
	DEFAULT_PT_HEAC = { ru = "Теплопровод",cat = "solids",  icon = "heat",       desc = "Сверхбыстрый проводник тепла. Мгновенно передаёт температуру." },
	DEFAULT_PT_BIZRS= { ru = "Бизарр-тв.", cat = "solids",  icon = "tpl_solid",  desc = "Твёрдая форма вещества Бизарр." },

	-- === ВЗРЫВЧАТКА (EXPLOSIVES) ===
	DEFAULT_PT_GUNP = { ru = "Порох",      cat = "explosives", icon = "gunpowder", desc = "Сыпучий порох. Мгновенно взрывается от огня или электрической искры." },
	DEFAULT_PT_BANG = { ru = "Динамит",    cat = "explosives", icon = "tnt",       desc = "Тротил (TNT). Детонирует мощным взрывом весь объём сразу." },
	DEFAULT_PT_PLEX = { ru = "С-4",        cat = "explosives", icon = "c4",        desc = "Пластичная взрывчатка. Детонирует от давления, жара или искры." },
	DEFAULT_PT_BOMB = { ru = "Бомба",      cat = "explosives", icon = "bomb",      desc = "Падающая бомба. Взрывается при столкновении с любым материалом." },
	DEFAULT_PT_DEST = { ru = "Супер-бомба",cat = "explosives", icon = "bomb",      desc = "Разрушительная бомба. Пробивает и сносит почти любые преграды." },
	DEFAULT_PT_NITR = { ru = "Нитроглиц.", cat = "explosives", icon = "nitro",     desc = "Жидкая взрывчатка. Взрывается от удара, огня или высокого давления." },
	DEFAULT_PT_THRM = { ru = "Термит",     cat = "explosives", icon = "thermite",  desc = "Термитная смесь. Горит с огромной температурой и прожигает металлы." },
	DEFAULT_PT_FWRK = { ru = "Фейерверк",  cat = "explosives", icon = "firework",  desc = "Классическая ракета. Запускается теплом и рассыпает яркие искры." },
	DEFAULT_PT_FIRW = { ru = "Салют",      cat = "explosives", icon = "firework",  desc = "Разноцветный салют! Взлетает при поджигании и красиво взрывается." },
	DEFAULT_PT_FUSE = { ru = "Фитиль",     cat = "explosives", icon = "fuse",      desc = "Горючий шнур. Медленно передаёт огонь к заряду взрывчатки." },
	DEFAULT_PT_IGNT = { ru = "Шнур-поджиг",cat = "explosives", icon = "fuse",      desc = "Искрящий шнур. Медленно горит, разбрасывая огонь и искры." },
	DEFAULT_PT_LITH = { ru = "Литий",      cat = "explosives", icon = "lithium",   desc = "Щелочной металл. Горит, а при контакте с водой бурно взрывается!" },
	DEFAULT_PT_RBDM = { ru = "Рубидий",    cat = "explosives", icon = "lithium",   desc = "Реактивный металл. Взрывается при контакте с водой и нагреве." },
	DEFAULT_PT_LRBD = { ru = "Жид. рубид.",cat = "explosives", icon = "tpl_liquid",desc = "Жидкий рубидий. Крайне активен с водой и огнём." },
	DEFAULT_PT_C5   = { ru = "С-5 (мороз)",cat = "explosives", icon = "ice",       desc = "Холодная взрывчатка. Детонирует от сильного холода и замораживает." },
	DEFAULT_PT_GBMB = { ru = "Грав. бомба",cat = "explosives", icon = "grav",      desc = "Прилипает к объекту и создаёт мощную гравитационную ударную волну." },
	DEFAULT_PT_LIGH = { ru = "Молния",     cat = "explosives", icon = "lightning", desc = "Мощный разряд молнии. Бьёт вниз, поджигает и создаёт электричество." },
	DEFAULT_PT_THDR = { ru = "Гроза",      cat = "explosives", icon = "lightning", desc = "Электрический заряд грозы. Взрывается и бьёт током при контакте." },

	-- === ЭЛЕКТРИЧЕСТВО (ELEC) ===
	DEFAULT_PT_METL = { ru = "Металл",     cat = "elec", icon = "metal",    desc = "Базовый проводник тока. Проводит электричество, плавится при нагреве." },
	DEFAULT_PT_SPRK = { ru = "Искра (Ток)",cat = "elec", icon = "spark",    desc = "Электрический импульс. Бежит по проводникам (ставьте на металл!)." },
	DEFAULT_PT_BTRY = { ru = "Батарейка",  cat = "elec", icon = "battery",  desc = "Вечный источник тока. Непрерывно подаёт искру соседним проводникам." },
	DEFAULT_PT_PSCN = { ru = "P-Кремний",  cat = "elec", icon = "tpl_elec", desc = "P-полупроводник. Включает активные детали (поршни, лампы, клон)." },
	DEFAULT_PT_NSCN = { ru = "N-Кремний",  cat = "elec", icon = "tpl_elec", desc = "N-полупроводник. Выключает детали и не пускает ток обратно в P-кремний." },
	DEFAULT_PT_SWCH = { ru = "Переключат.",cat = "elec", icon = "switch",   desc = "Управляемый контакт. PSCN включает проводимость, NSCN выключает." },
	DEFAULT_PT_INWR = { ru = "Провод в из.",cat = "elec",icon = "wire",     desc = "Изолированный провод. Передаёт ток только через PSCN, NSCN, WIFI и SWCH." },
	DEFAULT_PT_INST = { ru = "Мгнов.пров.",cat = "elec", icon = "wire",     desc = "Мгновенный проводник. Передаёт импульс по всей длине за 1 кадр." },
	DEFAULT_PT_WIRE = { ru = "Провод Мир", cat = "elec", icon = "wire",     desc = "Логический провод WireWorld. Для создания схем и компьютеров." },
	DEFAULT_PT_PTCT = { ru = "P-термистор",cat = "elec", icon = "tpl_elec", desc = "Проводит ток только когда температура выше 100°C." },
	DEFAULT_PT_NTCT = { ru = "N-термистор",cat = "elec", icon = "tpl_elec", desc = "Проводит ток только когда температура выше 100°C (инверс. тепло)." },
	DEFAULT_PT_ETRD = { ru = "Электрод",   cat = "elec", icon = "spark",    desc = "Разрядник. При подаче тока пробивает воздушную дугу к другому электроду." },
	DEFAULT_PT_TESC = { ru = "Катуш.Теслы",cat = "elec", icon = "lightning",desc = "Катушка Теслы. Генерирует настоящие молнии при подаче искры." },
	DEFAULT_PT_LCRY = { ru = "ЖК-лампа",   cat = "elec", icon = "tpl_elec", desc = "Светодиодный кристалл. Включается и светится от PSCN, гаснет от NSCN." },
	DEFAULT_PT_WIFI = { ru = "Wi-Fi",      cat = "elec", icon = "wifi",     desc = "Беспроводной передатчик. Передаёт ток другому Wi-Fi той же температуры." },
	DEFAULT_PT_ARAY = { ru = "Луч (ARAY)", cat = "elec", icon = "laser",    desc = "Излучатель лучей. При подаче тока выпускает луч, передающий сигнал." },
	DEFAULT_PT_CRAY = { ru = "Создат. луч",cat = "elec", icon = "laser",    desc = "Создающий луч. При активации рисует линию из частиц типа ctype." },
	DEFAULT_PT_DRAY = { ru = "Копир. луч", cat = "elec", icon = "laser",    desc = "Дублирующий луч. Копирует ряд частиц перед собой при подаче тока." },
	DEFAULT_PT_FRAY = { ru = "Силовой луч",cat = "elec", icon = "laser",    desc = "Толкающий луч. При подаче тока толкает или притягивает частицы." },
	DEFAULT_PT_LDTC = { ru = "Лазер-датч.",cat = "elec", icon = "detector", desc = "Линейный детектор. Сканирует частицы на расстоянии и даёт искру." },
	DEFAULT_PT_DTEC = { ru = "Датчик тип.",cat = "elec", icon = "detector", desc = "Детектор. Даёт искру, если рядом появляется элемент его типа (ctype)." },
	DEFAULT_PT_TSNS = { ru = "Датчик темп",cat = "elec", icon = "detector", desc = "Термодатчик. Подаёт ток, если температура рядом превышает заданную." },
	DEFAULT_PT_PSNS = { ru = "Датчик давл",cat = "elec", icon = "detector", desc = "Датчик давления. Срабатывает, если давление рядом выше порога." },
	DEFAULT_PT_LSNS = { ru = "Датчик жизн",cat = "elec", icon = "detector", desc = "Датчик параметра life. Считывает свойство life у соседней частицы." },
	DEFAULT_PT_VSNS = { ru = "Датчик скор",cat = "elec", icon = "detector", desc = "Датчик скорости. Подаёт искру, если соседняя частица движется быстро." },
	DEFAULT_PT_DLAY = { ru = "Задержка",   cat = "elec", icon = "tpl_elec", desc = "Таймер задержки. Передаёт искру с паузой, зависящей от температуры." },
	DEFAULT_PT_HSWC = { ru = "Тепло-ключ", cat = "elec", icon = "switch",   desc = "Тепловой выключатель. Пропускает тепло только когда включён." },
	DEFAULT_PT_PUMP = { ru = "Насос давл.",cat = "elec", icon = "fan",      desc = "Пневмонасос. При включении задаёт давление, равное своей температуре." },
	DEFAULT_PT_GPMP = { ru = "Грав. насос",cat = "elec", icon = "grav",     desc = "Гравитационный насос. При включении меняет местную гравитацию." },
	DEFAULT_PT_PSTN = { ru = "Поршень",    cat = "elec", icon = "piston",   desc = "Механический поршень. Выдвигается от PSCN и задвигается от NSCN." },
	DEFAULT_PT_FRME = { ru = "Рама поршня",cat = "elec", icon = "tpl_solid",desc = "Каркас для поршня. Позволяет поршню толкать целые конструкции." },
	DEFAULT_PT_FILT = { ru = "Светофильтр",cat = "elec", icon = "filter",   desc = "Оптический фильтр для фотонов и лучей. Меняет цвет и свойства." },
	DEFAULT_PT_STOR = { ru = "Накопитель", cat = "elec", icon = "tpl_elec", desc = "Хранилище частиц. Захватывает 1 частицу и выпускает её при сигнале." },
	DEFAULT_PT_CONV = { ru = "Конвертер",  cat = "elec", icon = "mix",      desc = "Преобразователь. Превращает любые частицы в первую, которой коснулся." },
	DEFAULT_PT_EMP  = { ru = "ЭМИ (EMP)",  cat = "elec", icon = "spark",    desc = "Электромагнитный импульс. Выжигает всю электронику на экране по искре." },
	DEFAULT_PT_ACEL = { ru = "Ускоритель", cat = "elec", icon = "wind",     desc = "Разгоняет пролетающие рядом частицы (в 1.1 раза на тик)." },
	DEFAULT_PT_DCEL = { ru = "Замедлитель",cat = "elec", icon = "tpl_elec", desc = "Тормозит пролетающие рядом частицы." },
	DEFAULT_PT_RPEL = { ru = "Отталкив.",  cat = "elec", icon = "tpl_elec", desc = "Отталкивает частицы вокруг себя." },
	DEFAULT_PT_INVIS= { ru = "Клапан",     cat = "elec", icon = "tpl_elec", desc = "Невидимый барьер. Пропускает частицы при высоком давлении." },
	DEFAULT_PT_PCLN = { ru = "Упр. клон",  cat = "elec", icon = "clone",    desc = "Управляемый клон. Дублирует частицы только когда включён (PSCN)." },
	DEFAULT_PT_PBCN = { ru = "Лом.упр.кл.",cat = "elec", icon = "clone",    desc = "Управляемый клон, который можно разрушить взрывом." },
	DEFAULT_PT_PVOD = { ru = "Упр. пустота",cat= "elec", icon = "void",     desc = "Управляемая пустота. Уничтожает входящие частицы только во включ. виде." },
	DEFAULT_PT_PPIP = { ru = "Упр. труба", cat = "elec", icon = "pipe",     desc = "Управляемая труба. Включается и выключается через PSCN/NSCN." },
	DEFAULT_PT_PBRL = { ru = "Лом. труба", cat = "elec", icon = "pipe",     desc = "Вспомогательный элемент трубы." },
	DEFAULT_PT_BREC = { ru = "Лом. электрон.",cat="elec",icon = "tpl_elec", desc = "Хрупкая электроника. Разрушается от давления." },

	-- === ЯДЕРНОЕ И ЛУЧИ (NUCLEAR) ===
	DEFAULT_PT_URAN = { ru = "Уран",       cat = "nuclear", icon = "nuke",       desc = "Ядерное топливо. Сильно нагревается при высоком давлении." },
	DEFAULT_PT_PLUT = { ru = "Плутоний",   cat = "nuclear", icon = "nuke",       desc = "Радиоактивный элемент. При давлении делится, испуская нейтроны." },
	DEFAULT_PT_DEUT = { ru = "Дейтерий",   cat = "nuclear", icon = "nuke",       desc = "Тяжёлая вода. На холоде сжимается и взрывается от нейтронов/протонов." },
	DEFAULT_PT_POLO = { ru = "Полоний",    cat = "nuclear", icon = "nuke",       desc = "Крайне радиоактивен. Постоянно распадается с выделением нейтронов и жара." },
	DEFAULT_PT_NEUT = { ru = "Нейтроны",   cat = "nuclear", icon = "tpl_nuclear",desc = "Проникающие частицы. Вызывают ядерные реакции и странные превращения." },
	DEFAULT_PT_PROT = { ru = "Протоны",    cat = "nuclear", icon = "tpl_nuclear",desc = "Заряженные частицы. Передают тепло материалам и снимают искры." },
	DEFAULT_PT_ELEC = { ru = "Электроны",  cat = "nuclear", icon = "spark",      desc = "Быстрые электроны. Заряжают проводники, реагируют с водой и нейтронами." },
	DEFAULT_PT_PHOT = { ru = "Фотоны",    cat = "nuclear", icon = "photon",     desc = "Частицы света. Отражаются от зеркал и проходят сквозь стекло и фильтры." },
	DEFAULT_PT_GRVT = { ru = "Гравитоны",  cat = "nuclear", icon = "grav",       desc = "Кванты гравитации. При пролёте создают волну притяжения." },
	DEFAULT_PT_AMTR = { ru = "Антиматерия",cat = "nuclear", icon = "antimatter", desc = "Антивещество! Аннигилирует почти любые частицы при столкновении." },
	DEFAULT_PT_SING = { ru = "Сингулярн.", cat = "nuclear", icon = "blackhole",  desc = "Создаёт чудовищное отрицательное давление и затягивает всё вокруг." },
	DEFAULT_PT_WARP = { ru = "Варп",       cat = "nuclear", icon = "portal_in",  desc = "Хаотично телепортирует и перемешивает соседние частицы." },
	DEFAULT_PT_EXOT = { ru = "Экзотика",   cat = "nuclear", icon = "plasma",     desc = "Экзотическая материя. Взрывается от электронов, меняет свойства." },
	DEFAULT_PT_VIBR = { ru = "Вибраниум",  cat = "nuclear", icon = "tpl_nuclear",desc = "Копит получаемую энергию и тепло, а затем мощно взрывается." },
	DEFAULT_PT_ISOZ = { ru = "Изо-жидк.",  cat = "nuclear", icon = "tpl_liquid", desc = "Радиоактивная жидкость, испускающая фотоны." },
	DEFAULT_PT_ISZS = { ru = "Изо-твёрд.", cat = "nuclear", icon = "tpl_solid",  desc = "Твёрдая форма изотопа, испускающая фотоны." },
	DEFAULT_PT_HYGN = { ru = "Водород-2",  cat = "nuclear", icon = "tpl_gas",    desc = "Реактивный водород (устар. идентификатор)." },

	-- === ОСОБЫЕ И ЖИВЫЕ (SPECIAL) ===
	DEFAULT_PT_STKM = { ru = "Человечек",  cat = "special", icon = "stickman",   desc = "Живой человечек! Управляйте им стрелками клавиатуры. Берегите его!" },
	DEFAULT_PT_STKM2= { ru = "Человечек 2",cat = "special", icon = "stickman",   desc = "Второй человечек для игры вдвоём! Управляется клавишами W, A, S, D." },
	DEFAULT_PT_FIGH = { ru = "Боец",       cat = "special", icon = "fighter",    desc = "Враждебный боец. Поглощает элемент, чтобы атаковать им человечка." },
	DEFAULT_PT_CLNE = { ru = "Клон",       cat = "special", icon = "clone",      desc = "Волшебный клон. Бесконечно копирует первый материал, которого коснётся." },
	DEFAULT_PT_BCLN = { ru = "Лом. клон",  cat = "special", icon = "clone",      desc = "Хрупкий клон. Копирует частицы, но может разрушиться от взрыва." },
	DEFAULT_PT_VOID = { ru = "Пустота",    cat = "special", icon = "void",       desc = "Бесследно уничтожает любые касающиеся частицы." },
	DEFAULT_PT_BHOL = { ru = "Чёрная дыра",cat = "special", icon = "blackhole",  desc = "Вакуум-дыра. Засасывает частицы внутрь с помощью притяжения и нагревается." },
	DEFAULT_PT_WHOL = { ru = "Белая дыра", cat = "special", icon = "whitehole",  desc = "Вентиль. Выпускает обратно частицы, поглощённые Чёрной дырой." },
	DEFAULT_PT_PRTI = { ru = "Портал ВХОД",cat = "special", icon = "portal_in",  desc = "Входной портал. Телепортирует частицы в Портал ВЫХОД (канал по темп.)." },
	DEFAULT_PT_PRTO = { ru = "Портал ВЫХ.",cat = "special", icon = "portal_out", desc = "Выходной портал. Выбрасывает частицы из Портала ВХОД." },
	DEFAULT_PT_PIPE = { ru = "Труба",      cat = "special", icon = "pipe",       desc = "Трубопровод. Проведите линию и подождите: частицы потекут по трубе!" },
	DEFAULT_PT_VIRS = { ru = "Вирус",      cat = "special", icon = "virus",      desc = "Жидкий вирус. Заражает и превращает в вирус всё, чего касается." },
	DEFAULT_PT_VRSS = { ru = "Вирус твёрд.",cat= "special", icon = "virus",      desc = "Твёрдый вирус. Неподвижно заражает окружающие материалы." },
	DEFAULT_PT_VRSG = { ru = "Вирус газ",  cat = "special", icon = "virus",      desc = "Летучий вирус. Распространяется по воздуху и заражает объекты." },
	DEFAULT_PT_LIFE = { ru = "Жизнь (GOL)",cat = "special", icon = "life_cell",  desc = "Клеточный автомат «Жизнь». Живые клетки делятся и строят узоры." },
	DEFAULT_PT_LOVE = { ru = "Любовь",     cat = "special", icon = "tpl_special",desc = "Особый декоративный элемент с эффектом сердечек." },
	DEFAULT_PT_LOLZ = { ru = "Лолз",       cat = "special", icon = "tpl_special",desc = "Забавный декоративно-физический элемент." },
	DEFAULT_PT_MORT = { ru = "Паровоз",    cat = "special", icon = "tpl_special",desc = "Миниатюрный паровозик, выпускающий пар и угли." },
	DEFAULT_PT_DMG  = { ru = "Ударная вол.",cat= "special", icon = "bomb",       desc = "Создаёт разрушительное давление и ломает всё, во что врезается." },
	DEFAULT_PT_REPL = { ru = "Репликатор", cat = "special", icon = "clone",      desc = "Саморазмножающаяся частица, дублирующая себя в заданном направлении." },
	DEFAULT_PT_TRON = { ru = "Трон",       cat = "special", icon = "tpl_elec",   desc = "Светящиеся циклы, бегающие по экрану и оставляющие след." },

	-- === ЖИЗНЬ (Game of Life варианты) ===
	DEFAULT_PT_LIFE_GOL  = { ru = "Жизнь Конвея",cat = "special", icon = "life_cell", desc = "Классическая игра «Жизнь» (B3/S23)." },
	DEFAULT_PT_LIFE_HLIF = { ru = "Высокая жизнь",cat= "special", icon = "life_cell", desc = "Клеточный автомат HighLife (B36/S23)." },
	DEFAULT_PT_LIFE_ASIM = { ru = "Ассимиляция",  cat= "special", icon = "life_cell", desc = "Автомат Assimilation (B345/S4567)." },
	DEFAULT_PT_LIFE_SEED = { ru = "Семена жизни", cat= "special", icon = "life_cell", desc = "Взрывной клеточный рост (B2/S)." },
	DEFAULT_PT_LIFE_MAZE = { ru = "Лабиринт",     cat= "special", icon = "life_cell", desc = "Клетки строят сложные лабиринты (B3/S12345)." },
	DEFAULT_PT_LIFE_REPL = { ru = "Клетка-копия", cat= "special", icon = "life_cell", desc = "Репликатор в игре «Жизнь» (B1357/S1357)." },
	DEFAULT_PT_LIFE_STAR = { ru = "Звёзд. войны", cat= "special", icon = "life_cell", desc = "Красивые волны в стиле Star Wars (B278/S3456/6)." },
	DEFAULT_PT_LIFE_BRAN = { ru = "Мозг Брайана", cat= "special", icon = "life_cell", desc = "Автомат Brian's Brain (B246/S6/3)." },

	-- === СТЕНЫ (WALLS - все 19) ===
	DEFAULT_WL_WALL   = { ru = "Глухая стена", cat = "walls", icon = "wall_brick", desc = "Обычная стена. Блокирует любые частицы и потоки воздуха." },
	DEFAULT_WL_EWALL  = { ru = "Электро-ст.",  cat = "walls", icon = "tpl_wall",   desc = "Электрическая стена. Становится прозрачной при подаче тока." },
	DEFAULT_WL_DTECT  = { ru = "Стена-датчик", cat = "walls", icon = "detector",   desc = "Вырабатывает электричество, когда сквозь неё проходит частица." },
	DEFAULT_WL_FAN    = { ru = "Вентилятор",   cat = "walls", icon = "fan",        desc = "Разгоняет воздух в сторону движения курсора при рисовании." },
	DEFAULT_WL_ABSRB  = { ru = "Поглотитель",  cat = "walls", icon = "void",       desc = "Поглощает частицы, но свободно пропускает потоки воздуха." },
	DEFAULT_WL_AIR    = { ru = "Только воздух",cat = "walls", icon = "air",        desc = "Пропускает воздух, но полностью блокирует все частицы." },
	DEFAULT_WL_POWDR  = { ru = "Для сыпучих",  cat = "walls", icon = "sand",       desc = "Пропускает только сыпучие порошки, блокируя жидкости и газы." },
	DEFAULT_WL_LIQD   = { ru = "Для жидкост.", cat = "walls", icon = "water",      desc = "Пропускает только жидкости и блокирует остальные частицы." },
	DEFAULT_WL_GAS    = { ru = "Для газов",    cat = "walls", icon = "steam",      desc = "Пропускает только газы и блокирует порошки с жидкостями." },
	DEFAULT_WL_ENRGY  = { ru = "Для энергии",  cat = "walls", icon = "photon",     desc = "Пропускает фотоны, нейтроны и энергию, блокирует материю." },
	DEFAULT_WL_NOAIR  = { ru = "Блок воздуха", cat = "walls", icon = "tpl_wall",   desc = "Пропускает все частицы, но полностью задерживает воздух и давление." },
	DEFAULT_WL_CNDTR  = { ru = "Стена-пров.",  cat = "walls", icon = "metal",      desc = "Блокирует всё и при этом проводит электричество." },
	DEFAULT_WL_CNDTW  = { ru = "Проводн. возд.",cat= "walls", icon = "wire",       desc = "Пропускает воздух, блокирует частицы и проводит ток." },
	DEFAULT_WL_EHOLE  = { ru = "E-дыра",       cat = "walls", icon = "portal_in",  desc = "Поглощает частицы и выпускает их обратно при подаче электричества." },
	DEFAULT_WL_GRVTY  = { ru = "Анти-грав ст.",cat = "walls", icon = "grav",       desc = "Защищает область внутри замкнутой стены от ньютоновской гравитации." },
	DEFAULT_WL_STASIS = { ru = "Стазис-стена", cat = "walls", icon = "ice",        desc = "Замораживает частицы внутри себя на месте, пока не подан ток." },
	DEFAULT_WL_STRM   = { ru = "Линия тока",   cat = "walls", icon = "wind",       desc = "Рисует красивую линию, визуализирующую направление потоков воздуха." },
	DEFAULT_WL_ERASE  = { ru = "Стереть стену",cat = "walls", icon = "eraser",     desc = "Удаляет только стены, не затрагивая частицы." },
	DEFAULT_WL_ERASEA = { ru = "Стереть всё",  cat = "walls", icon = "eraser",     desc = "Стирает одновременно стены, частицы и таблички в области кисти." },

	-- === ИНСТРУМЕНТЫ (TOOLS & UI) ===
	DEFAULT_PT_NONE     = { ru = "Ластик",      cat = "tools", icon = "eraser",       desc = "Стирает частицы под курсором (также всегда работает на ПКМ по умолчанию)." },
	DEFAULT_TOOL_HEAT   = { ru = "Нагрев",      cat = "tools", icon = "heat",         desc = "Нагревает частицы и воздух под кистью. Плавит, кипятит и поджигает." },
	DEFAULT_TOOL_COOL   = { ru = "Охлаждение",  cat = "tools", icon = "cool",         desc = "Охлаждает частицы и воздух под кистью. Замораживает воду и газы." },
	DEFAULT_TOOL_AIR    = { ru = "Давление +",  cat = "tools", icon = "air",          desc = "Нагнетает высокое давление и создаёт поток воздуха." },
	DEFAULT_TOOL_VAC    = { ru = "Вакуум -",    cat = "tools", icon = "vac",          desc = "Создаёт разрежение (вакуум) и затягивает воздух с частицами." },
	DEFAULT_TOOL_PGRV   = { ru = "Притяжение",  cat = "tools", icon = "grav",         desc = "Создаёт временный центр притяжения (нужна ньютон. гравитация)." },
	DEFAULT_TOOL_NGRV   = { ru = "Отталкив.",   cat = "tools", icon = "grav",         desc = "Создаёт временную зону отталкивания (отрицательную гравитацию)." },
	DEFAULT_TOOL_MIX    = { ru = "Перемешать",  cat = "tools", icon = "mix",          desc = "Перемешивает соседние частицы между собой." },
	DEFAULT_TOOL_CYCL   = { ru = "Вихрь",       cat = "tools", icon = "wind",         desc = "Закручивает мощный воздушный вихрь вокруг кисти." },
	DEFAULT_TOOL_WIND   = { ru = "Ветер",       cat = "tools", icon = "wind",         desc = "Создаёт направленный ветер туда, куда вы ведёте мышкой." },
	DEFAULT_TOOL_AMBP   = { ru = "Жар фона +",  cat = "tools", icon = "ambient_plus", desc = "Повышает фоновую температуру воздуха (при вкл. тепле воздуха)." },
	DEFAULT_TOOL_AMBM   = { ru = "Холод фона -",cat = "tools", icon = "ambient_minus",desc = "Понижает фоновую температуру воздуха (при вкл. тепле воздуха)." },
	DEFAULT_UI_SAMPLE   = { ru = "Пипетка",     cat = "tools", icon = "pipette",      desc = "Выбирает с экрана элемент, на который вы нажали (или средняя кнопка мыши)." },
	DEFAULT_UI_SIGN     = { ru = "Табличка",    cat = "tools", icon = "sign",         desc = "Ставит текстовую табличку с подписью прямо на экран симуляции." },
	DEFAULT_UI_PROPERTY = { ru = "Свойства",    cat = "tools", icon = "prop",         desc = "Меняет температуру, тип, жизнь или скорость частиц вручную." },
	DEFAULT_UI_ADDLIFE  = { ru = "Своя Жизнь",  cat = "tools", icon = "life_cell",    desc = "Создаёт пользовательский режим игры «Жизнь» со своими правилами." },

	-- === КРАСКИ И ДЕКОР (DECO) ===
	DEFAULT_DECOR_SET   = { ru = "Кисть краски",cat = "deco", icon = "brush_paint", desc = "Красит частицы выбранным декоративным цветом без наложения." },
	DEFAULT_DECOR_CLR   = { ru = "Смыть краску",cat = "deco", icon = "eraser",      desc = "Удаляет декоративную окраску с частиц, возвращая исходный цвет." },
	DEFAULT_DECOR_ADD   = { ru = "Осветлить +", cat = "deco", icon = "tpl_deco",    desc = "Смешение краски: сложение (делает цвет ярче)." },
	DEFAULT_DECOR_SUB   = { ru = "Затемнить -", cat = "deco", icon = "tpl_deco",    desc = "Смешение краски: вычитание (делает цвет темнее)." },
	DEFAULT_DECOR_MUL   = { ru = "Умножить *",  cat = "deco", icon = "tpl_deco",    desc = "Смешение краски: умножение цветов." },
	DEFAULT_DECOR_DIV   = { ru = "Разделить /", cat = "deco", icon = "tpl_deco",    desc = "Смешение краски: деление (осветляющий контрастный эффект)." },
	DEFAULT_DECOR_SMDG  = { ru = "Размыть",     cat = "deco", icon = "tpl_deco",    desc = "Растушёвка: плавно смешивает цвета соседних частиц." },
}

-- Extra wall names & hidden internal elements for Russian HUD hover display
M.EXTRA_HUD_NAMES = {
	DEFAULT_PT_EMBR = { ru = "Искры взрыва", icon = "spark" },
	DEFAULT_PT_BRAY = { ru = "Точка луча",   icon = "laser" },
	DEFAULT_PT_SHLD2= { ru = "Щит ур. 2",    icon = "tpl_solid" },
	DEFAULT_PT_SHLD3= { ru = "Щит ур. 3",    icon = "tpl_solid" },
	DEFAULT_PT_SHLD4= { ru = "Щит ур. 4",    icon = "tpl_solid" },
	DEFAULT_PT_SPAWN= { ru = "Точка спавна", icon = "stickman" },
	DEFAULT_PT_SPAWN2={ ru = "Спавн Игр. 2", icon = "stickman" },
}

local function buildMenuSecMap()
	local m = {}
	if elem.SC_WALL then m[elem.SC_WALL] = "walls" end
	if elem.SC_ELEC then m[elem.SC_ELEC] = "elec" end
	if elem.SC_POWERED then m[elem.SC_POWERED] = "elec" end
	if elem.SC_SENSOR then m[elem.SC_SENSOR] = "elec" end
	if elem.SC_FORCE then m[elem.SC_FORCE] = "elec" end
	if elem.SC_EXPLOSIVE then m[elem.SC_EXPLOSIVE] = "explosives" end
	if elem.SC_GAS then m[elem.SC_GAS] = "gases" end
	if elem.SC_LIQUID then m[elem.SC_LIQUID] = "liquids" end
	if elem.SC_POWDERS then m[elem.SC_POWDERS] = "powders" end
	if elem.SC_SOLIDS then m[elem.SC_SOLIDS] = "solids" end
	if elem.SC_NUCLEAR then m[elem.SC_NUCLEAR] = "nuclear" end
	if elem.SC_SPECIAL then m[elem.SC_SPECIAL] = "special" end
	if elem.SC_LIFE then m[elem.SC_LIFE] = "special" end
	if elem.SC_TOOL then m[elem.SC_TOOL] = "tools" end
	if elem.SC_DECO then m[elem.SC_DECO] = "deco" end
	return m
end

local CAT_TO_TPL = {
	powders    = "tpl_powder",
	liquids    = "tpl_liquid",
	gases      = "tpl_gas",
	solids     = "tpl_solid",
	explosives = "tpl_explosive",
	elec       = "tpl_elec",
	nuclear    = "tpl_nuclear",
	special    = "tpl_special",
	walls      = "tpl_wall",
	tools      = "tpl_deco",
	deco       = "tpl_deco",
}

local DEFAULT_COLORS = {
	walls = 0x808080,
	tools = 0x2DD4BF,
	deco  = 0xEC4899,
}

M.allItems = {}
M.byIdent = {}
M.byCat = {}
M.byElemId = {}
M.wallByNum = {}

function M.buildCatalog()
	M.allItems = {}
	M.byIdent = {}
	M.byCat = {}
	M.byElemId = {}
	M.wallByNum = {}

	for _, c in ipairs(M.CATEGORIES) do
		M.byCat[c.id] = {}
	end

	local secToCat = buildMenuSecMap()
	local maxPt = (sim and sim.PT_NUM) or 256
	local seenIdent = {}

	local function registerItem(ident, elemId, code, ru, desc, cat, icon, color)
		if seenIdent[ident] then return end
		seenIdent[ident] = true
		if not icon or not icons.exists(icon) then
			icon = CAT_TO_TPL[cat] or "tpl_powder"
		end
		local item = {
			ident = ident,
			elemId = elemId,
			code = code or ident,
			ru = ru,
			desc = desc or "",
			cat = cat,
			icon = icon,
			color = color or DEFAULT_COLORS[cat] or 0x94A3B8,
			searchKey = utf8.utf8Lower((ru or "") .. " " .. (code or "") .. " " .. (ident or "") .. " " .. (desc or "")),
		}
		M.allItems[#M.allItems + 1] = item
		M.byIdent[ident] = item
		if elemId ~= nil then
			M.byElemId[elemId] = item
		end
		if M.byCat[cat] then
			M.byCat[cat][#M.byCat[cat] + 1] = item
		end
	end

	-- 1. Scan all runtime elements in TPT (including id 0 = NONE / Eraser)
	for id = 0, maxPt - 1 do
		local okExists, exists = pcall(elem.exists, id)
		if okExists and exists then
			local okId, ident = pcall(elem.property, id, "Identifier")
			local okName, name = pcall(elem.property, id, "Name")
			local okCol, col = pcall(elem.property, id, "Colour")
			local okVis, vis = pcall(elem.property, id, "MenuVisible")
			local okSec, sec = pcall(elem.property, id, "MenuSection")
			local okDesc, origDesc = pcall(elem.property, id, "Description")

			if okId and type(ident) == "string" and ident ~= "" then
				local entry = M.ENTRIES[ident]
				if entry then
					-- Translate native TPT tooltip into Russian as well
					pcall(elem.property, id, "Description", entry.desc)
					registerItem(ident, id, okName and name or ident, entry.ru, entry.desc, entry.cat, entry.icon, okCol and col or 0xCCCCCC)
				else
					local hudExtra = M.EXTRA_HUD_NAMES[ident]
					if hudExtra then
						M.byElemId[id] = {
							ident = ident,
							elemId = id,
							code = okName and name or ident,
							ru = hudExtra.ru,
							desc = okDesc and origDesc or "",
							cat = "special",
							icon = hudExtra.icon,
							color = okCol and col or 0xCCCCCC,
						}
					elseif okVis and vis == 1 and sec ~= elem.SC_LIFE then
						-- Unlisted visible / custom mod element: include automatically with color-tinted picture
						local fallbackCat = (okSec and secToCat[sec]) or "special"
						local dispName = (okName and name ~= "" and name) or ident
						registerItem(ident, id, dispName, dispName, (okDesc and origDesc) or "Пользовательский элемент", fallbackCat, nil, okCol and col or 0xCCCCCC)
					end
				end
			end
		end
	end

	-- 2. Register Walls, Tools, Deco Tools, and UI Tools (plus GOL variants if supported)
	local nonElemOrder = {
		-- Walls
		"DEFAULT_WL_WALL", "DEFAULT_WL_EWALL", "DEFAULT_WL_DTECT", "DEFAULT_WL_FAN",
		"DEFAULT_WL_ABSRB", "DEFAULT_WL_AIR", "DEFAULT_WL_POWDR", "DEFAULT_WL_LIQD",
		"DEFAULT_WL_GAS", "DEFAULT_WL_ENRGY", "DEFAULT_WL_NOAIR", "DEFAULT_WL_CNDTR",
		"DEFAULT_WL_CNDTW", "DEFAULT_WL_EHOLE", "DEFAULT_WL_GRVTY", "DEFAULT_WL_STASIS",
		"DEFAULT_WL_STRM", "DEFAULT_WL_ERASE", "DEFAULT_WL_ERASEA",
		-- Tools
		"DEFAULT_PT_NONE",
		"DEFAULT_TOOL_HEAT", "DEFAULT_TOOL_COOL", "DEFAULT_TOOL_AIR", "DEFAULT_TOOL_VAC",
		"DEFAULT_TOOL_PGRV", "DEFAULT_TOOL_NGRV", "DEFAULT_TOOL_MIX", "DEFAULT_TOOL_CYCL",
		"DEFAULT_TOOL_WIND", "DEFAULT_TOOL_AMBP", "DEFAULT_TOOL_AMBM",
		"DEFAULT_UI_SAMPLE", "DEFAULT_UI_SIGN", "DEFAULT_UI_PROPERTY", "DEFAULT_UI_ADDLIFE",
		-- Deco
		"DEFAULT_DECOR_SET", "DEFAULT_DECOR_CLR", "DEFAULT_DECOR_ADD", "DEFAULT_DECOR_SUB",
		"DEFAULT_DECOR_MUL", "DEFAULT_DECOR_DIV", "DEFAULT_DECOR_SMDG",
		-- GOL variants
		"DEFAULT_PT_LIFE_GOL", "DEFAULT_PT_LIFE_HLIF", "DEFAULT_PT_LIFE_ASIM",
		"DEFAULT_PT_LIFE_SEED", "DEFAULT_PT_LIFE_MAZE", "DEFAULT_PT_LIFE_REPL",
		"DEFAULT_PT_LIFE_STAR", "DEFAULT_PT_LIFE_BRAN",
	}

	local nonElemColors = {
		DEFAULT_WL_WALL = 0x808080, DEFAULT_WL_EWALL = 0x808080, DEFAULT_WL_DTECT = 0xFF8080,
		DEFAULT_WL_FAN = 0x8080FF, DEFAULT_WL_ABSRB = 0x505050, DEFAULT_WL_AIR = 0x3C3C3C,
		DEFAULT_WL_POWDR = 0xFFFFAA, DEFAULT_WL_LIQD = 0x4080FF, DEFAULT_WL_GAS = 0x579D57,
		DEFAULT_WL_ENRGY = 0xFFAA00, DEFAULT_WL_NOAIR = 0x805030, DEFAULT_WL_CNDTR = 0xA0A0A0,
		DEFAULT_WL_CNDTW = 0x9090B0, DEFAULT_WL_EHOLE = 0x242424, DEFAULT_WL_GRVTY = 0xFFEE00,
		DEFAULT_WL_STASIS = 0x608090, DEFAULT_WL_STRM = 0x7090FF, DEFAULT_WL_ERASE = 0xFFFFFF,
		DEFAULT_WL_ERASEA = 0xFF4040,
		DEFAULT_TOOL_HEAT = 0xFF3333, DEFAULT_TOOL_COOL = 0x38BDF8, DEFAULT_TOOL_AIR = 0x60A5FA,
		DEFAULT_TOOL_VAC = 0xA855F7, DEFAULT_TOOL_PGRV = 0xFACC15, DEFAULT_TOOL_NGRV = 0x818CF8,
		DEFAULT_TOOL_MIX = 0x2DD4BF, DEFAULT_TOOL_CYCL = 0x67E8F9, DEFAULT_TOOL_WIND = 0x93C5FD,
		DEFAULT_TOOL_AMBP = 0xEF4444, DEFAULT_TOOL_AMBM = 0x0EA5E9,
		DEFAULT_UI_SAMPLE = 0xCBD5E1, DEFAULT_UI_SIGN = 0xD97706, DEFAULT_UI_PROPERTY = 0x38BDF8,
		DEFAULT_UI_ADDLIFE = 0x22C55E,
		DEFAULT_DECOR_SET = 0xEC4899, DEFAULT_DECOR_CLR = 0xCBD5E1, DEFAULT_DECOR_ADD = 0xF472B6,
		DEFAULT_DECOR_SUB = 0xA855F7, DEFAULT_DECOR_MUL = 0xF59E0B, DEFAULT_DECOR_DIV = 0x38BDF8,
		DEFAULT_DECOR_SMDG = 0x34D399,
		DEFAULT_PT_LIFE_GOL = 0x22C55E, DEFAULT_PT_LIFE_HLIF = 0x4ADE80, DEFAULT_PT_LIFE_ASIM = 0x34D399,
		DEFAULT_PT_LIFE_SEED = 0xA3E635, DEFAULT_PT_LIFE_MAZE = 0x10B981, DEFAULT_PT_LIFE_REPL = 0x2DD4BF,
		DEFAULT_PT_LIFE_STAR = 0x38BDF8, DEFAULT_PT_LIFE_BRAN = 0xFACC15,
	}

	for _, ident in ipairs(nonElemOrder) do
		local entry = M.ENTRIES[ident]
		if entry then
			local shortCode = ident:gsub("^DEFAULT_WL_", ""):gsub("^DEFAULT_TOOL_", ""):gsub("^DEFAULT_DECOR_", ""):gsub("^DEFAULT_UI_", ""):gsub("^DEFAULT_PT_LIFE_", "")
			registerItem(ident, nil, shortCode, entry.ru, entry.desc, entry.cat, entry.icon, nonElemColors[ident])
		end
	end

	-- 3. Populate "popular" (Главные) preserving curated order
	for _, ident in ipairs(M.POPULAR_ORDER) do
		local item = M.byIdent[ident]
		if item then
			M.byCat.popular[#M.byCat.popular + 1] = item
		end
	end

	-- 4. Map wall numeric IDs for HUD hover lookup
	local wallTables = { sim and sim.walls, _G.walls }
	for _, wt in ipairs(wallTables) do
		if type(wt) == "table" then
			for k, v in pairs(wt) do
				if type(k) == "string" and type(v) == "number" then
					local ident = k
					if not ident:match("^DEFAULT_WL_") then
						ident = "DEFAULT_WL_" .. k:gsub("^WL_", "")
					end
					local item = M.byIdent[ident]
					if item then
						M.wallByNum[v] = item
					end
				end
			end
		end
	end
end

function M.getItemByTool(ident)
	if not ident then return nil end
	return M.byIdent[ident]
end

function M.getItemByPartType(ptId)
	if ptId == nil then return nil end
	return M.byElemId[ptId]
end

function M.getWallById(wlId)
	if wlId == nil then return nil end
	return M.wallByNum[wlId]
end

return M
