import os
from html import escape

from fastapi import APIRouter, HTTPException
from fastapi.responses import HTMLResponse

from artconnect.api.v1.helpers import find_event

router = APIRouter(prefix="/api/v1/articles", tags=["articles"])
WEB_BASE_URL = os.getenv("ARTCONNECT_WEB_BASE_URL", "").strip()


ARTICLE_DEFINITIONS: dict[str, dict[str, object]] = {
    "banner_weekend": {
        "title": "Топ мероприятий мая",
        "subtitle": (
            "Май — идеальное время, чтобы вдохновляться новыми идеями, "
            "знакомиться с интересными людьми и пробовать что-то новое своими руками."
        ),
        "intro": (
            "Мы собрали для вас самые интересные мастер-классы и творческие встречи "
            "этого месяца."
        ),
        "heroImage": (
            "https://images.unsplash.com/photo-1493106641515-6b5631de4bb9"
            "?auto=format&fit=crop&w=1400&q=80"
        ),
        "events": ["evt_ceramics", "evt_wood"],
    },
    "banner_markets": {
        "title": "Ярмарки и фестивали",
        "subtitle": (
            "Подборка событий для тех, кто любит локальные бренды, ремесло и атмосферные фестивали."
        ),
        "intro": (
            "Здесь собраны события, где легко найти подарки, познакомиться с авторами и "
            "провести выходной в красивом месте."
        ),
        "heroImage": (
            "https://images.unsplash.com/photo-1510414696678-2415ad8474aa"
            "?auto=format&fit=crop&w=1400&q=80"
        ),
        "events": ["evt_textile", "evt_lecture"],
    },
}


@router.get("/{article_id}", response_class=HTMLResponse)
async def get_article_page(article_id: str) -> HTMLResponse:
    article = ARTICLE_DEFINITIONS.get(article_id)
    if article is None:
        raise HTTPException(status_code=404, detail="Article not found")

    cards_html = "\n".join(
        _render_event_card(event_id, index)
        for index, event_id in enumerate(article["events"], start=1)
        if (event := find_event(event_id)) is not None
    )

    html = f"""<!DOCTYPE html>
<html lang="ru">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>{escape(str(article["title"]))}</title>
    <style>
      :root {{
        --ink: #1f2a44;
        --muted: #5b667f;
        --card: rgba(255, 255, 255, 0.92);
        --line: rgba(31, 42, 68, 0.08);
        --accent: #f0d6c1;
        --shadow: 0 14px 34px rgba(31, 42, 68, 0.10);
      }}
      * {{ box-sizing: border-box; }}
      body {{
        margin: 0;
        font-family: Inter, system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
        color: var(--ink);
        background:
          radial-gradient(circle at top right, rgba(246, 226, 205, 0.8), transparent 26%),
          radial-gradient(circle at bottom left, rgba(219, 231, 217, 0.7), transparent 20%),
          #fcf8f2;
      }}
      .page {{
        max-width: 920px;
        margin: 0 auto;
        padding: 28px 20px 40px;
      }}
      .hero {{
        display: grid;
        grid-template-columns: minmax(0, 1.12fr) minmax(240px, 0.88fr);
        gap: 24px;
        align-items: center;
        margin-bottom: 26px;
      }}
      .eyebrow {{
        display: inline-block;
        background: var(--accent);
        color: var(--ink);
        border-radius: 999px;
        padding: 8px 14px;
        font-size: 14px;
        font-weight: 700;
        margin-bottom: 18px;
      }}
      h1 {{
        margin: 0 0 18px;
        font-size: clamp(36px, 5vw, 58px);
        line-height: 1;
        letter-spacing: -0.04em;
      }}
      .lead {{
        font-size: 18px;
        line-height: 1.65;
        color: var(--muted);
        margin: 0 0 10px;
      }}
      .hero-image {{
        width: 100%;
        min-height: 360px;
        border-radius: 34px;
        background-image: linear-gradient(180deg, rgba(255,255,255,0.08), rgba(31,42,68,0.12)), url('{escape(str(article["heroImage"]))}');
        background-size: cover;
        background-position: center;
        box-shadow: var(--shadow);
      }}
      .section-title {{
        margin: 0 0 14px;
        font-size: 22px;
        letter-spacing: -0.02em;
      }}
      .cards {{
        display: grid;
        gap: 18px;
      }}
      .card {{
        display: grid;
        grid-template-columns: 240px minmax(0, 1fr);
        gap: 18px;
        background: var(--card);
        border: 1px solid var(--line);
        border-radius: 26px;
        padding: 16px;
        box-shadow: var(--shadow);
      }}
      .card-image {{
        width: 100%;
        min-height: 260px;
        border-radius: 20px;
        background-size: cover;
        background-position: center;
      }}
      .card-meta {{
        display: flex;
        flex-wrap: wrap;
        gap: 8px;
        margin-bottom: 10px;
      }}
      .pill {{
        display: inline-flex;
        align-items: center;
        border-radius: 999px;
        padding: 7px 12px;
        font-size: 13px;
        font-weight: 700;
        background: #f5e1d2;
      }}
      .card h2 {{
        margin: 0 0 10px;
        font-size: 30px;
        line-height: 1.1;
        letter-spacing: -0.03em;
      }}
      .details {{
        display: grid;
        gap: 10px;
        margin: 0 0 12px;
        color: var(--muted);
        font-size: 16px;
      }}
      .detail {{
        display: flex;
        gap: 10px;
        align-items: flex-start;
      }}
      .detail .icon {{
        width: 20px;
        flex: 0 0 20px;
        text-align: center;
      }}
      .price {{
        font-size: 20px;
        font-weight: 800;
        margin: 8px 0 16px;
      }}
      .foot {{
        display: flex;
        justify-content: space-between;
        align-items: center;
        gap: 12px;
      }}
      .avatars {{
        display: flex;
        align-items: center;
        gap: 10px;
        color: var(--muted);
        font-size: 14px;
      }}
      .avatar-stack {{
        display: flex;
      }}
      .avatar {{
        width: 28px;
        height: 28px;
        border-radius: 50%;
        border: 2px solid white;
        margin-left: -8px;
        background: linear-gradient(135deg, #b96f4f, #efd4bf);
      }}
      .button {{
        display: inline-flex;
        align-items: center;
        justify-content: center;
        border: 1.5px solid #2a3550;
        color: #2a3550;
        background: transparent;
        text-decoration: none;
        border-radius: 999px;
        padding: 12px 18px;
        font-weight: 700;
        font-size: 15px;
      }}
      @media (max-width: 820px) {{
        .hero, .card {{
          grid-template-columns: 1fr;
        }}
        .hero-image {{
          min-height: 280px;
        }}
        .card-image {{
          min-height: 220px;
        }}
        .card h2 {{
          font-size: 24px;
        }}
      }}
    </style>
  </head>
  <body>
    <main class="page">
      <section class="hero">
        <div>
          <span class="eyebrow">Art Connect</span>
          <h1>{escape(str(article["title"]))}</h1>
          <p class="lead">{escape(str(article["subtitle"]))}</p>
          <p class="lead">{escape(str(article["intro"]))}</p>
        </div>
        <div class="hero-image" aria-hidden="true"></div>
      </section>

      <section>
        <h2 class="section-title">Подборка событий</h2>
        <div class="cards">
          {cards_html}
        </div>
      </section>
    </main>
  </body>
</html>
"""
    return HTMLResponse(content=html)


def _render_event_card(event_id: str, index: int) -> str:
    event = find_event(event_id)
    if event is None:
        return ""

    event_url = _event_url(event_id)
    image_url = escape(str(event.get("imageUrl", "")))
    title = escape(str(event.get("title", "")))
    category = escape(str(event.get("category", {}).get("name", "Событие")))
    city = escape(str(event.get("city", {}).get("name", "")))
    address = escape(str(event.get("address", "")))
    start_at = escape(str(event.get("startAt", "")))
    description = escape(str(event.get("description", "")))
    price = event.get("price") or {}
    price_label = "Бесплатно"
    if isinstance(price, dict) and price.get("type") == "paid":
        amount = price.get("amountFrom")
        currency = price.get("currency", "RUB")
        currency_symbol = "₽" if currency == "RUB" else str(currency)
        price_label = f"от {amount} {currency_symbol}"

    return f"""
      <article class="card">
        <div class="card-image" style="background-image:url('{image_url}')"></div>
        <div>
          <div class="card-meta">
            <span class="pill">{category}</span>
          </div>
          <h2>{title}</h2>
          <div class="details">
            <div class="detail"><span class="icon">📅</span><span>{start_at}</span></div>
            <div class="detail"><span class="icon">📍</span><span>{address or city}</span></div>
            <div class="detail"><span class="icon">👥</span><span>{index * 16 + 16} интересуются</span></div>
          </div>
          <div class="price">{price_label}</div>
          <a class="button" href="{escape(event_url, quote=True)}" target="_top" rel="noopener noreferrer">Открыть мероприятие</a>
          <div class="foot">
            <div class="avatars">
              <div class="avatar-stack" aria-hidden="true">
                <span class="avatar"></span>
                <span class="avatar"></span>
                <span class="avatar"></span>
              </div>
              <span>{index * 16 + 16} интересуются</span>
            </div>
            <button class="button" type="button">Ищу компанию</button>
          </div>
          <p class="lead" style="font-size:16px;margin-top:16px">{description}</p>
        </div>
      </article>
    """


def _event_url(event_id: str) -> str:
    path = f"/?event={event_id}"
    if WEB_BASE_URL:
        return f"{WEB_BASE_URL.rstrip('/')}{path}"
    return path
