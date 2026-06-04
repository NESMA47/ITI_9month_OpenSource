require "cgi"
require "time"

class HtmlDashboardHandler < Handler
  COLORS = {
    work: "#2563eb",
    study: "#7c3aed",
    exercise: "#16a34a",
    meal: "#f97316"
  }.freeze

  def initialize(path = "dashboard.html")
    @path = path
    @events = []
  end

  def handle(event)
    @events << event
    File.write(@path, render_dashboard)
  end

  private

  def render_dashboard
    <<~HTML
      <!DOCTYPE html>
      <html lang="en">
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>LifeTrack Dashboard</title>
        <style>
          :root {
            color-scheme: light;
            font-family: Inter, ui-sans-serif, system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
            background: #eef2f7;
            color: #172033;
          }

          * {
            box-sizing: border-box;
          }

          body {
            margin: 0;
            min-height: 100vh;
            background:
              radial-gradient(circle at top left, rgba(37, 99, 235, 0.16), transparent 34rem),
              linear-gradient(135deg, #f8fafc 0%, #edf2f7 46%, #e7edf5 100%);
          }

          main {
            width: min(1120px, calc(100% - 32px));
            margin: 0 auto;
            padding: 48px 0;
          }

          header {
            display: flex;
            justify-content: space-between;
            gap: 24px;
            align-items: end;
            margin-bottom: 28px;
          }

          h1 {
            margin: 0;
            font-size: clamp(2rem, 5vw, 4.5rem);
            line-height: 0.95;
            letter-spacing: 0;
          }

          .subtitle {
            margin: 14px 0 0;
            max-width: 620px;
            color: #526074;
            font-size: 1.05rem;
          }

          .count {
            min-width: 150px;
            padding: 18px 20px;
            border: 1px solid rgba(148, 163, 184, 0.32);
            border-radius: 8px;
            background: rgba(255, 255, 255, 0.72);
            box-shadow: 0 24px 70px rgba(15, 23, 42, 0.08);
            text-align: right;
          }

          .count strong {
            display: block;
            font-size: 2.4rem;
            line-height: 1;
          }

          .count span {
            color: #64748b;
            font-size: 0.88rem;
            text-transform: uppercase;
            letter-spacing: 0.08em;
          }

          .legend {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            margin-bottom: 28px;
          }

          .legend-item {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 8px 11px;
            border: 1px solid rgba(148, 163, 184, 0.32);
            border-radius: 999px;
            background: rgba(255, 255, 255, 0.72);
            color: #475569;
            font-size: 0.88rem;
            font-weight: 700;
          }

          .swatch {
            width: 10px;
            height: 10px;
            border-radius: 999px;
          }

          .timeline {
            display: grid;
            gap: 16px;
          }

          .event-card {
            position: relative;
            overflow: hidden;
            display: grid;
            grid-template-columns: minmax(0, 1fr) auto;
            gap: 18px;
            padding: 22px 24px;
            border: 1px solid rgba(148, 163, 184, 0.28);
            border-left: 7px solid var(--accent);
            border-radius: 8px;
            background: rgba(255, 255, 255, 0.86);
            box-shadow: 0 18px 48px rgba(15, 23, 42, 0.08);
          }

          .event-card::before {
            content: "";
            position: absolute;
            inset: 0;
            background: linear-gradient(90deg, color-mix(in srgb, var(--accent) 13%, transparent), transparent 58%);
            pointer-events: none;
          }

          .event-main,
          .duration {
            position: relative;
          }

          .event-type {
            display: inline-flex;
            align-items: center;
            padding: 6px 10px;
            border-radius: 999px;
            background: color-mix(in srgb, var(--accent) 14%, white);
            color: var(--accent);
            font-size: 0.78rem;
            font-weight: 800;
            letter-spacing: 0.08em;
          }

          .description {
            margin: 12px 0 8px;
            font-size: 1.22rem;
            font-weight: 800;
            color: #111827;
            overflow-wrap: anywhere;
          }

          time {
            color: #64748b;
            font-size: 0.95rem;
          }

          .duration {
            align-self: center;
            min-width: 118px;
            padding: 14px 16px;
            border-radius: 8px;
            background: #0f172a;
            color: #ffffff;
            text-align: center;
          }

          .duration strong {
            display: block;
            font-size: 1.6rem;
            line-height: 1;
          }

          .duration span {
            color: #cbd5e1;
            font-size: 0.76rem;
            text-transform: uppercase;
            letter-spacing: 0.08em;
          }

          @media (max-width: 700px) {
            main {
              width: min(100% - 24px, 1120px);
              padding: 28px 0;
            }

            header,
            .event-card {
              grid-template-columns: 1fr;
              display: grid;
            }

            .count {
              text-align: left;
            }

            .duration {
              justify-self: start;
            }
          }
        </style>
      </head>
      <body>
        <main>
          <header>
            <div>
              <h1>LifeTrack Dashboard</h1>
              <p class="subtitle">A live snapshot of every activity captured during this session, sorted with the newest event first.</p>
            </div>
            <div class="count">
              <strong>#{@events.length}</strong>
              <span>Tracked</span>
            </div>
          </header>

          <section class="legend" aria-label="Activity colors">
            #{legend_items}
          </section>

          <section class="timeline" aria-label="Tracked activities">
            #{event_cards}
          </section>
        </main>
      </body>
      </html>
    HTML
  end

  def legend_items
    COLORS.map do |type, color|
      <<~HTML
        <span class="legend-item">
          <span class="swatch" style="background: #{color};"></span>
          #{type.to_s.upcase}
        </span>
      HTML
    end.join
  end

  def event_cards
    @events.reverse.map do |event|
      type = event.type.to_sym
      color = COLORS.fetch(type, "#64748b")

      <<~HTML
        <article class="event-card" style="--accent: #{color};">
          <div class="event-main">
            <span class="event-type">#{escape(type.to_s.upcase)}</span>
            <p class="description">#{escape(event.description)}</p>
            <time datetime="#{escape(event.timestamp.iso8601)}">#{escape(event.timestamp.strftime("%B %d, %Y at %H:%M"))}</time>
          </div>
          <div class="duration">
            <strong>#{escape(event.duration.to_s)}</strong>
            <span>minutes</span>
          </div>
        </article>
      HTML
    end.join
  end

  def escape(value)
    CGI.escapeHTML(value.to_s)
  end
end
