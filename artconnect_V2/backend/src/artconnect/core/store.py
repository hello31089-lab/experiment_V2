TOGETHER_PAYLOAD = {
    "candidates": [
        {
            "id": "anna",
            "name": "Анна",
            "age": 27,
            "city": "Москва",
            "bio": "Ищу компанию на мастер-класс по керамике",
            "imageUrl": "https://images.unsplash.com/photo-1524504388940-b1c1722653e1"
            "?auto=format&fit=crop&w=1200&q=80",
            "eventTitle": "Мастер-класс по керамике",
            "tags": ["керамика", "роспись"],
            "statusLabel": "Онлайн сейчас",
            "highlightColor": "#DDF6DA",
            "isOnline": True,
        },
        {
            "id": "sonya",
            "name": "Соня",
            "age": 25,
            "city": "Москва",
            "bio": "Люблю камерные выставки и мастерские в старых районах.",
            "imageUrl": "https://images.unsplash.com/photo-1488426862026-3ee34a7d66df"
            "?auto=format&fit=crop&w=1200&q=80",
            "eventTitle": "Ярмарка мастеров",
            "tags": ["ткачество", "маркет"],
            "statusLabel": "Есть общие интересы",
            "highlightColor": "#FFF1C9",
            "isOnline": False,
        },
        {
            "id": "max",
            "name": "Макс",
            "age": 30,
            "city": "Москва",
            "bio": "Обычно иду на лекции, но иногда выбираюсь и на прикладные практики.",
            "imageUrl": "https://images.unsplash.com/photo-1500648767791-00dcc994a43e"
            "?auto=format&fit=crop&w=1200&q=80",
            "eventTitle": "Лаковая миниатюра",
            "tags": ["лакировка", "дизайн"],
            "statusLabel": "Новый участник",
            "highlightColor": "#DDEBFF",
            "isOnline": True,
        },
    ],
    "likes": [
        {
            "id": "maria-like",
            "name": "Мария",
            "age": 29,
            "city": "Москва",
            "bio": "Собираю маленькие группы на ремесленные встречи.",
            "imageUrl": "https://images.unsplash.com/photo-1544005313-94ddf0286df2"
            "?auto=format&fit=crop&w=1200&q=80",
            "eventTitle": "Мастерская Марии",
            "tags": ["керамика", "ремесло"],
            "statusLabel": "Лайкнула вас",
            "highlightColor": "#FFD9D2",
            "isOnline": True,
        },
        {
            "id": "elena-like",
            "name": "Елена",
            "age": 33,
            "city": "Коломна",
            "bio": "Еду из области ради ярмарки и общения с мастерами.",
            "imageUrl": "https://images.unsplash.com/photo-1494790108377-be9c29b29330"
            "?auto=format&fit=crop&w=1200&q=80",
            "eventTitle": "Ярмарка ремесел",
            "tags": ["ярмарка", "текстиль"],
            "statusLabel": "Хочет познакомиться",
            "highlightColor": "#E7E0FF",
            "isOnline": False,
        },
    ],
    "going": [
        {
            "id": "ceramics",
            "title": "Мастер-класс по керамике",
            "dateLabel": "20 апреля, вс 12:00",
            "location": "Студия Глина, Москва",
            "imageUrl": "https://images.unsplash.com/photo-1513519245088-0e12902e5a38"
            "?auto=format&fit=crop&w=900&q=80",
            "chipLabel": "Ищу компанию",
            "chipColor": "#FFE7A8",
            "primaryActionLabel": "Смотреть анкеты",
            "secondaryActionLabel": "Больше не ищу компанию",
            "lookingForCompany": True,
        },
        {
            "id": "miniature",
            "title": "Мастер-класс по лаковой миниатюре",
            "dateLabel": "26 апреля, сб 14:00",
            "location": "Мастерская Федоскино",
            "imageUrl": "https://images.unsplash.com/photo-1460661419201-fd4cecdf8a8b"
            "?auto=format&fit=crop&w=900&q=80",
            "chipLabel": "Билет уже есть",
            "chipColor": "#DDEBFF",
            "primaryActionLabel": "Смотреть анкеты",
            "secondaryActionLabel": "Больше не ищу компанию",
            "lookingForCompany": False,
        },
        {
            "id": "market",
            "title": "Ярмарка мастеров",
            "dateLabel": "27 апреля, вс 11:00",
            "location": "Парк Сокольники, Москва",
            "imageUrl": "https://images.unsplash.com/photo-1510414696678-2415ad8474aa"
            "?auto=format&fit=crop&w=900&q=80",
            "chipLabel": "Есть взаимный интерес",
            "chipColor": "#DDF6DA",
            "primaryActionLabel": "Смотреть анкеты",
            "secondaryActionLabel": "Больше не ищу компанию",
            "lookingForCompany": True,
        },
    ],
    "favorites": [
        {
            "id": "textile",
            "title": "Фестиваль текстиля",
            "dateLabel": "4 мая, вс 13:00",
            "location": "Центр ремесел, Москва",
            "imageUrl": "https://images.unsplash.com/photo-1512436991641-6745cdb1723f"
            "?auto=format&fit=crop&w=900&q=80",
            "chipLabel": "Сохранено",
            "chipColor": "#E7E0FF",
            "primaryActionLabel": "Открыть событие",
            "secondaryActionLabel": "Искать компанию",
            "lookingForCompany": False,
        },
        {
            "id": "wood",
            "title": "Практика по резьбе по дереву",
            "dateLabel": "11 мая, вс 15:30",
            "location": "Дом ремесел, Москва",
            "imageUrl": "https://images.unsplash.com/photo-1502082553048-f009c37129b9"
            "?auto=format&fit=crop&w=900&q=80",
            "chipLabel": "Хочу пойти",
            "chipColor": "#FFD9D2",
            "primaryActionLabel": "Открыть событие",
            "secondaryActionLabel": "Искать компанию",
            "lookingForCompany": True,
        },
    ],
}

PROFILE_PAYLOAD = {
    "name": "Мария",
    "tagline": "Люблю народные промыслы и современное ремесло.",
    "about": "Провожу камерные встречи, собираю подборки по мастерским и общаюсь с теми, "
    "кто делает руками.",
    "avatarUrl": "https://images.unsplash.com/photo-1544005313-94ddf0286df2"
    "?auto=format&fit=crop&w=800&q=80",
    "interests": ["керамика", "роспись", "ткачество", "гончарное дело", "дерево"],
    "contacts": [
        {"label": "Telegram", "url": "https://t.me/username", "icon": "telegram"},
        {"label": "VK", "url": "https://vk.com", "icon": "vk"},
    ],
    "settings": [
        {"title": "Настройки аккаунта", "subtitle": "Уведомления и безопасность"},
        {"title": "Стать мастером", "subtitle": "Подтвердить мастерскую и расписание"},
        {"title": "Мои контакты", "subtitle": "Telegram, VK и способы связи"},
        {"title": "Интересы", "subtitle": "Подборки, ремесла и форматы встреч"},
    ],
    "studio": {
        "title": "Мастерская Марии",
        "subtitle": "Керамика и роспись",
        "ctaLabel": "Создать мероприятие",
        "imageUrls": [
            "https://images.unsplash.com/photo-1513519245088-0e12902e5a38"
            "?auto=format&fit=crop&w=600&q=80",
            "https://images.unsplash.com/photo-1493106641515-6b5631de4bb9"
            "?auto=format&fit=crop&w=600&q=80",
            "https://images.unsplash.com/photo-1460661419201-fd4cecdf8a8b"
            "?auto=format&fit=crop&w=600&q=80",
            "https://images.unsplash.com/photo-1545239351-1141bd82e8a6"
            "?auto=format&fit=crop&w=600&q=80",
        ],
    },
}

GALLERY_PAYLOAD = {
    "images": [
        "https://images.unsplash.com/photo-1513519245088-0e12902e5a38"
        "?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1460661419201-fd4cecdf8a8b"
        "?auto=format&fit=crop&w=1200&q=80",
        "https://images.unsplash.com/photo-1545239351-1141bd82e8a6"
        "?auto=format&fit=crop&w=1200&q=80",
    ],
}

CITIES: list[dict[str, object]] = [
    {"id": "city_moscow", "name": "Москва", "region": "Москва", "isDefault": True},
    {
        "id": "city_saint_petersburg",
        "name": "Санкт-Петербург",
        "region": "Санкт-Петербург",
        "isDefault": False,
    },
    {"id": "city_kazan", "name": "Казань", "region": "Татарстан", "isDefault": False},
]

INTERESTS: list[dict[str, object]] = [
    {"id": "int_ceramics", "name": "Керамика", "slug": "ceramics"},
    {"id": "int_textile", "name": "Текстиль", "slug": "textile"},
    {"id": "int_wood", "name": "Дерево", "slug": "wood"},
    {"id": "int_painting", "name": "Роспись", "slug": "painting"},
    {"id": "int_lecture", "name": "Лекции", "slug": "lecture"},
    {"id": "int_market", "name": "Ярмарки", "slug": "market"},
]

EVENT_CATEGORIES: dict[str, dict[str, object]] = {
    "workshop": {"id": "cat_workshop", "name": "Мастер-класс", "slug": "workshop"},
    "festival": {"id": "cat_festival", "name": "Фестиваль", "slug": "festival"},
    "lecture": {"id": "cat_lecture", "name": "Лекция", "slug": "lecture"},
}

EVENTS: list[dict[str, object]] = [
    {
        "id": "evt_ceramics",
        "title": "Мастер-класс по керамике",
        "category": EVENT_CATEGORIES["workshop"],
        "city": CITIES[0],
        "startAt": "2026-06-01T12:00:00+03:00",
        "imageUrl": "https://images.unsplash.com/photo-1513519245088-0e12902e5a38"
        "?auto=format&fit=crop&w=1200&q=80",
        "images": [
            "https://images.unsplash.com/photo-1513519245088-0e12902e5a38"
            "?auto=format&fit=crop&w=1200&q=80",
            "https://images.unsplash.com/photo-1493106641515-6b5631de4bb9"
            "?auto=format&fit=crop&w=1200&q=80",
        ],
        "price": {"type": "paid", "amountFrom": 2400, "currency": "RUB"},
        "tags": [INTERESTS[0], INTERESTS[3]],
        "companionsCount": 12,
        "address": "Студия Глина, Большая Никитская, 18",
        "description": "Практическая встреча: лепка, фактуры и роспись готового изделия.",
        "ticketUrl": "https://artconnect.example/events/evt_ceramics",
        "isOnline": False,
        "isPushkinCard": True,
    },
    {
        "id": "evt_textile",
        "title": "Фестиваль текстиля",
        "category": EVENT_CATEGORIES["festival"],
        "city": CITIES[0],
        "startAt": "2026-06-04T13:00:00+03:00",
        "imageUrl": "https://images.unsplash.com/photo-1512436991641-6745cdb1723f"
        "?auto=format&fit=crop&w=1200&q=80",
        "images": [
            "https://images.unsplash.com/photo-1512436991641-6745cdb1723f"
            "?auto=format&fit=crop&w=1200&q=80",
        ],
        "price": {"type": "free", "currency": "RUB"},
        "tags": [INTERESTS[1], INTERESTS[5]],
        "companionsCount": 8,
        "address": "Центр ремесел, Москва",
        "description": "Маркет, открытые мастерские и встречи с локальными авторами.",
        "ticketUrl": "https://artconnect.example/events/evt_textile",
        "isOnline": False,
        "isPushkinCard": False,
    },
    {
        "id": "evt_wood",
        "title": "Практика по резьбе по дереву",
        "category": EVENT_CATEGORIES["workshop"],
        "city": CITIES[0],
        "startAt": "2026-06-11T15:30:00+03:00",
        "imageUrl": "https://images.unsplash.com/photo-1502082553048-f009c37129b9"
        "?auto=format&fit=crop&w=1200&q=80",
        "images": [
            "https://images.unsplash.com/photo-1502082553048-f009c37129b9"
            "?auto=format&fit=crop&w=1200&q=80",
        ],
        "price": {"type": "paid", "amountFrom": 1800, "currency": "RUB"},
        "tags": [INTERESTS[2]],
        "companionsCount": 5,
        "address": "Дом ремесел, Москва",
        "description": "Базовые приемы резьбы, инструменты и небольшая готовая работа.",
        "ticketUrl": "https://artconnect.example/events/evt_wood",
        "isOnline": False,
        "isPushkinCard": True,
    },
    {
        "id": "evt_lecture",
        "title": "Лекция о современных ремеслах",
        "category": EVENT_CATEGORIES["lecture"],
        "city": CITIES[1],
        "startAt": "2026-06-15T19:00:00+03:00",
        "imageUrl": "https://images.unsplash.com/photo-1460661419201-fd4cecdf8a8b"
        "?auto=format&fit=crop&w=1200&q=80",
        "images": [
            "https://images.unsplash.com/photo-1460661419201-fd4cecdf8a8b"
            "?auto=format&fit=crop&w=1200&q=80",
        ],
        "price": {"type": "free", "currency": "RUB"},
        "tags": [INTERESTS[4]],
        "companionsCount": 3,
        "address": "Открытая мастерская, Санкт-Петербург",
        "description": "Разговор о том, как традиционные техники живут в городских проектах.",
        "ticketUrl": "https://artconnect.example/events/evt_lecture",
        "isOnline": True,
        "isPushkinCard": False,
    },
]

HOME_BANNERS: list[dict[str, object]] = [
    {
        "id": "banner_weekend",
        "title": "Выходные в мастерских",
        "subtitle": "Подборка событий, где можно делать руками и знакомиться",
        "imageUrl": "https://images.unsplash.com/photo-1493106641515-6b5631de4bb9"
        "?auto=format&fit=crop&w=1200&q=80",
        "articlePath": "/api/v1/articles/banner_weekend",
    },
    {
        "id": "banner_markets",
        "title": "Ярмарки и фестивали",
        "subtitle": "Локальные авторы, текстиль, керамика и дерево",
        "imageUrl": "https://images.unsplash.com/photo-1510414696678-2415ad8474aa"
        "?auto=format&fit=crop&w=1200&q=80",
        "articlePath": "/api/v1/articles/banner_markets",
    },
]

BANNER_EVENT_IDS: dict[str, str] = {
    "banner_weekend": "evt_ceramics",
    "banner_markets": "evt_textile",
}

TOGETHER_CARDS: list[dict[str, object]] = [
    {
        "cardId": "card_anna",
        "user": {
            "id": "usr_anna",
            "name": "Анна",
            "age": 27,
            "about": "Ищу компанию на мастер-класс по керамике.",
            "photoUrl": "https://images.unsplash.com/photo-1524504388940-b1c1722653e1"
            "?auto=format&fit=crop&w=1200&q=80",
            "city": CITIES[0],
            "interests": [INTERESTS[0], INTERESTS[3]],
        },
        "event": {"id": "evt_ceramics", "title": "Мастер-класс по керамике"},
        "viewerState": {"hasLiked": False, "hasMutualInterest": False},
    },
    {
        "cardId": "card_sonya",
        "user": {
            "id": "usr_sonya",
            "name": "Соня",
            "age": 25,
            "about": "Люблю камерные выставки и мастерские в старых районах.",
            "photoUrl": "https://images.unsplash.com/photo-1488426862026-3ee34a7d66df"
            "?auto=format&fit=crop&w=1200&q=80",
            "city": CITIES[0],
            "interests": [INTERESTS[1], INTERESTS[5]],
        },
        "event": {"id": "evt_textile", "title": "Фестиваль текстиля"},
        "viewerState": {"hasLiked": False, "hasMutualInterest": True},
    },
]

TOGETHER_LIKES: list[dict[str, object]] = [
    {
        "likeId": "like_maria",
        "user": {
            "id": "usr_maria_like",
            "name": "Мария",
            "age": 29,
            "about": "Собираю небольшие группы на ремесленные встречи.",
            "photoUrl": "https://images.unsplash.com/photo-1544005313-94ddf0286df2"
            "?auto=format&fit=crop&w=1200&q=80",
            "city": CITIES[0],
            "interests": [INTERESTS[0], INTERESTS[2]],
        },
        "event": {"id": "evt_wood", "title": "Практика по резьбе по дереву"},
        "viewerState": {"hasLiked": False, "hasMutualInterest": False},
    }
]

DEFAULT_USER_EMAIL = "user@example.com"
DEFAULT_USER_PASSWORD = "Password123!"
ADMIN_TOKEN = "admin_secret_mvp"
CONTACT_TYPES = {"telegram", "vk", "whatsapp", "phone", "website"}
MEDIA_PURPOSES = {"avatar", "event_image", "profile_gallery", "user_photo"}
IMAGE_CONTENT_TYPES = {"image/jpeg", "image/png", "image/webp"}
IMAGE_EXTENSIONS = {
    "image/jpeg": ".jpg",
    "image/png": ".png",
    "image/webp": ".webp",
}
MAX_MEDIA_BYTES = 10 * 1024 * 1024

USERS: dict[str, dict[str, object]] = {
    DEFAULT_USER_EMAIL: {
        "id": "usr_demo",
        "email": DEFAULT_USER_EMAIL,
        "password": DEFAULT_USER_PASSWORD,
        "name": "Мария",
        "age": 28,
        "role": "user",
        "status": "active",
        "onboardingCompleted": True,
        "interests": [INTERESTS[0], INTERESTS[1], INTERESTS[3]],
        "city": CITIES[0],
        "tagline": "Люблю народные промыслы и современное ремесло.",
        "about": "Собираю подборки по мастерским и общаюсь с теми, кто делает руками.",
        "avatarUrl": "",
        "contacts": [
            {"type": "telegram", "value": "@username"},
            {"type": "vk", "value": "https://vk.com/username"},
        ],
    }
}
ACCESS_TOKENS: dict[str, str] = {}
REFRESH_TOKENS: dict[str, str] = {}
USER_FAVORITES: dict[str, set[str]] = {DEFAULT_USER_EMAIL: {"evt_textile", "evt_wood"}}
USER_COMPANY_SEARCHES: dict[str, set[str]] = {DEFAULT_USER_EMAIL: {"evt_ceramics"}}
USER_LIKES: dict[str, set[str]] = {DEFAULT_USER_EMAIL: set()}
USER_SKIPS: dict[str, set[str]] = {DEFAULT_USER_EMAIL: set()}
USER_BLOCKS: dict[str, set[str]] = {DEFAULT_USER_EMAIL: set()}
USER_MUTUAL_INTERESTS: dict[str, set[str]] = {DEFAULT_USER_EMAIL: set()}
USER_REPORTS: list[dict[str, object]] = []
MASTER_APPLICATIONS: dict[str, dict[str, object]] = {}
MASTER_EVENTS: list[dict[str, object]] = []
MEDIA_ASSETS: dict[str, dict[str, object]] = {}
USER_NOTIFICATIONS: dict[str, list[dict[str, object]]] = {
    DEFAULT_USER_EMAIL: [
        {
            "id": "ntf_match",
            "title": "Новый взаимный интерес",
            "text": "Соня тоже хочет пойти на фестиваль текстиля.",
            "status": "unread",
            "createdAt": "2026-05-24T10:30:00+03:00",
            "relatedEventId": "evt_textile",
            "relatedUserId": "usr_sonya",
        },
        {
            "id": "ntf_event",
            "title": "Скоро событие",
            "text": "Мастер-класс по керамике начнется 1 июня в 12:00.",
            "status": "read",
            "createdAt": "2026-05-23T18:00:00+03:00",
            "relatedEventId": "evt_ceramics",
            "relatedUserId": None,
        },
    ]
}
