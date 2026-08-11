"""Major League Standings - division and wild card standings for Tidbyt."""

load("http.star", "http")
load("render.star", "render")
load("time.star", "time")

DEFAULT_TIMEZONE = "America/Vancouver"
DEFAULT_DIVISION = "al_east"
DEFAULT_ROTATION_SPEED = "5"
MLB_STANDINGS_URL = "https://statsapi.mlb.com/api/v1/standings"
MLB_LOGO_BASE = "https://www.mlbstatic.com/team-logos/team-cap-on-dark"
ESPN_LOGO_BASE = "https://a.espncdn.com/i/teamlogos/mlb/500"
LOGO_SIZE = 8
HEADER_COLOR = "#FFD700"
TEXT_COLOR = "#FFFFFF"
ROW_HEIGHT = 8
HEADER_HEIGHT = 8
TEAMS_PER_PAGE = 3
PAGE_COUNT = 2
CACHE_TTL = 300

AL_EAST = 201
AL_CENTRAL = 202
AL_WEST = 200
NL_EAST = 204
NL_CENTRAL = 205
NL_WEST = 203
AL_LEAGUE_ID = 103
NL_LEAGUE_ID = 104

DIVISIONS = {
    "al_east": {
        "division_id": AL_EAST,
        "league_id": AL_LEAGUE_ID,
        "label": "AL EAST",
        "wildcard": False,
    },
    "al_central": {
        "division_id": AL_CENTRAL,
        "league_id": AL_LEAGUE_ID,
        "label": "AL CENT",
        "wildcard": False,
    },
    "al_west": {
        "division_id": AL_WEST,
        "league_id": AL_LEAGUE_ID,
        "label": "AL WEST",
        "wildcard": False,
    },
    "nl_east": {
        "division_id": NL_EAST,
        "league_id": NL_LEAGUE_ID,
        "label": "NL EAST",
        "wildcard": False,
    },
    "nl_central": {
        "division_id": NL_CENTRAL,
        "league_id": NL_LEAGUE_ID,
        "label": "NL CENT",
        "wildcard": False,
    },
    "nl_west": {
        "division_id": NL_WEST,
        "league_id": NL_LEAGUE_ID,
        "label": "NL WEST",
        "wildcard": False,
    },
    "al_wildcard": {
        "league_id": AL_LEAGUE_ID,
        "label": "AL WILD",
        "wildcard": True,
    },
    "nl_wildcard": {
        "league_id": NL_LEAGUE_ID,
        "label": "NL WILD",
        "wildcard": True,
    },
}

# Primary color, background accent, logo letter
TEAM_STYLES = {
    "ARI": ("#A71930", "#000000", "A"),
    "ATL": ("#CE1141", "#13274F", "A"),
    "BAL": ("#DF4601", "#000000", "O"),
    "BOS": ("#BD3039", "#0C2340", "B"),
    "CHC": ("#0E3386", "#CC3433", "C"),
    "CWS": ("#27251F", "#C4CED4", "C"),
    "CIN": ("#C6011F", "#000000", "C"),
    "CLE": ("#00385D", "#E50022", "C"),
    "COL": ("#33006F", "#C4CED4", "C"),
    "DET": ("#0C2340", "#FA4616", "D"),
    "HOU": ("#002D62", "#EB6E1F", "H"),
    "KC": ("#004687", "#BD9B60", "K"),
    "LAA": ("#BA0021", "#003263", "A"),
    "LAD": ("#005A9C", "#EF3E42", "L"),
    "MIA": ("#00A3E0", "#EF3340", "M"),
    "MIL": ("#12284B", "#FFC52F", "M"),
    "MIN": ("#002B5C", "#D31145", "M"),
    "NYM": ("#002D72", "#FF5910", "N"),
    "NYY": ("#003087", "#E4002C", "N"),
    "ATH": ("#003831", "#EFB21E", "A"),
    "OAK": ("#003831", "#EFB21E", "A"),
    "PHI": ("#E81828", "#002D72", "P"),
    "PIT": ("#FDB827", "#27251F", "P"),
    "SD": ("#2F241D", "#FFC425", "S"),
    "SF": ("#FD5A1E", "#27251F", "S"),
    "SEA": ("#0C2C56", "#005C5C", "S"),
    "STL": ("#C41E3A", "#0C2340", "S"),
    "TB": ("#092C5C", "#8FBCE6", "T"),
    "TEX": ("#003278", "#C0111F", "T"),
    "TOR": ("#134A8E", "#1D2D5C", "T"),
    "WSH": ("#AB0003", "#14225A", "W"),
}

def main(config):
    division_key = _normalize_division(config.get("division") or DEFAULT_DIVISION)
    rotation_speed = config.get("rotation_speed") or DEFAULT_ROTATION_SPEED
    timezone = config.get("timezone") or DEFAULT_TIMEZONE

    division_config = DIVISIONS.get(division_key)
    if not division_config:
        return _render_setup("Unknown division")

    season = _current_season(timezone)
    teams = _fetch_standings(division_config, season)
    if len(teams) == 0:
        return _render_idle("No standings")

    label = division_config["label"]
    pages = _build_pages(teams, label)
    if len(pages) == 0:
        return _render_idle("No standings")

    return render.Root(
        delay = int(rotation_speed) * 1000,
        show_full_animation = True,
        child = render.Animation(children = pages),
    )

def _normalize_division(value):
    key = str(value).lower().replace("-", "_").replace(" ", "_")
    aliases = {
        "al_e": "al_east",
        "al_c": "al_central",
        "al_w": "al_west",
        "nl_e": "nl_east",
        "nl_c": "nl_central",
        "nl_w": "nl_west",
        "al_wc": "al_wildcard",
        "nl_wc": "nl_wildcard",
        "al_wild_card": "al_wildcard",
        "nl_wild_card": "nl_wildcard",
    }
    return aliases.get(key, key)

def _current_season(timezone):
    return time.now().in_location(timezone).format("2006")

def _fetch_standings(division_config, season):
    league_id = division_config["league_id"]
    is_wildcard = division_config.get("wildcard", False)

    if is_wildcard:
        query_params = {
            "leagueId": str(league_id),
            "season": season,
            "standingsTypes": "wildCard",
            "hydrate": "team",
            "fields": "records,teamRecords,team,id,abbreviation,fileCode,teamCode,wins,losses,wildCardGamesBack,wildCardRank",
        }
    else:
        query_params = {
            "leagueId": str(league_id),
            "season": season,
            "standingsTypes": "regularSeason",
            "hydrate": "team,division",
            "fields": "records,division,teamRecords,team,id,abbreviation,fileCode,teamCode,wins,losses,divisionGamesBack,divisionRank",
        }

    response = http.get(MLB_STANDINGS_URL, params = query_params, ttl_seconds = CACHE_TTL)
    if response.status_code != 200:
        fail("Standings request failed: " + str(response.status_code))

    records = response.json().get("records", [])
    if len(records) == 0:
        return []

    if is_wildcard:
        team_records = records[0].get("teamRecords", [])
        team_records = team_records[:TEAMS_PER_PAGE * PAGE_COUNT]
        return [_team_from_record(team, True) for team in team_records]

    division_id = division_config["division_id"]
    for record in records:
        division = record.get("division", {})
        if division.get("id") == division_id:
            team_records = record.get("teamRecords", [])
            team_records = sorted(
                team_records,
                key = lambda team: int(team.get("divisionRank") or 99),
            )
            return [_team_from_record(team, False) for team in team_records]

    return []

def _team_from_record(team_record, is_wildcard):
    team = team_record.get("team", {})
    abbr = team.get("abbreviation") or "???"
    wins = team_record.get("wins", 0) or 0
    losses = team_record.get("losses", 0) or 0

    if is_wildcard:
        games_back = team_record.get("wildCardGamesBack", "")
    else:
        games_back = team_record.get("divisionGamesBack", "")

    return {
        "abbr": abbr,
        "id": team.get("id"),
        "file_code": team.get("fileCode") or team.get("teamCode") or "",
        "record": str(int(wins)) + "-" + str(int(losses)),
        "games_back": _format_games_back(games_back),
    }

def _format_games_back(value):
    if value == None:
        return "-"

    text = str(value).strip()
    if text in ["-", "0", "0.0"]:
        return "-"

    if text.startswith("+"):
        text = text[1:]

    if text.endswith(".0"):
        text = text[:-2]

    if text == "0":
        return "-"

    return text

def _build_pages(teams, label):
    pages = []

    for page_index in range(PAGE_COUNT):
        start = page_index * TEAMS_PER_PAGE
        page_teams = teams[start:start + TEAMS_PER_PAGE]
        if len(page_teams) == 0 and page_index > 0:
            continue

        pages.append(_render_page(page_teams, label))

    return pages

def _render_page(teams, label):
    rows = [_render_header(label)]
    for index in range(TEAMS_PER_PAGE):
        if index < len(teams):
            rows.append(_render_team_row(teams[index]))
        else:
            rows.append(_render_empty_row())

    return render.Column(
        expanded = True,
        children = rows,
    )

def _render_team_row(team):
    abbr = team.get("abbr", "???")
    _, _, letter = _team_style(abbr)
    logo = _fetch_logo(team)
    row_color = "#000000"

    if logo:
        logo_child = render.Image(src = logo, width = LOGO_SIZE, height = LOGO_SIZE)
    else:
        logo_child = render.Text(letter, color = TEXT_COLOR, font = "tom-thumb")

    return render.Box(
        width = 64,
        height = ROW_HEIGHT,
        color = row_color,
        child = render.Row(
            expanded = True,
            main_align = "start",
            cross_align = "center",
            children = [
                render.Box(
                    width = 22,
                    child = render.Row(
                        cross_align = "center",
                        children = [
                            render.Box(width = 1),
                            render.Box(width = LOGO_SIZE, height = LOGO_SIZE, child = logo_child),
                            render.Box(width = 1),
                            render.Text(abbr, color = TEXT_COLOR, font = "tom-thumb"),
                        ],
                    ),
                ),
                render.Box(
                    width = 26,
                    child = render.Row(
                        expanded = True,
                        main_align = "center",
                        cross_align = "center",
                        children = [
                            render.Text(team.get("record", ""), color = TEXT_COLOR, font = "tom-thumb"),
                        ],
                    ),
                ),
                render.Box(
                    width = 16,
                    child = render.Row(
                        expanded = True,
                        main_align = "end",
                        cross_align = "center",
                        children = [
                            render.Text(
                                team.get("games_back", "-"),
                                color = TEXT_COLOR,
                                font = "tom-thumb",
                            ),
                            render.Box(width = 1),
                        ],
                    ),
                ),
            ],
        ),
    )

def _render_empty_row():
    return render.Box(
        width = 64,
        height = ROW_HEIGHT,
        color = "#000000",
    )

def _team_style(abbr):
    style = TEAM_STYLES.get(abbr)
    if style:
        return style
    return ("#334155", "#111827", abbr[:1] if abbr else "?")

def _fetch_logo(team_info):
    team_id = team_info.get("id")
    file_code = team_info.get("file_code")

    if team_id:
        url = MLB_LOGO_BASE + "/" + str(team_id) + ".svg"
        response = http.get(url, ttl_seconds = 86400)
        if response.status_code == 200:
            body = response.body()
            if body:
                return body

    if file_code:
        url = ESPN_LOGO_BASE + "/" + str(file_code).lower() + ".png"
        response = http.get(url, ttl_seconds = 86400)
        if response.status_code == 200:
            body = response.body()
            if body:
                return body

    return None

def _render_header(label):
    return render.Box(
        width = 64,
        height = HEADER_HEIGHT,
        color = "#000000",
        child = render.Row(
            expanded = True,
            main_align = "center",
            cross_align = "center",
            children = [
                render.Text(label, color = HEADER_COLOR, font = "tom-thumb"),
            ],
        ),
    )

def _render_setup(message):
    return render.Root(
        child = render.Box(
            color = "#000000",
            child = render.Column(
                expanded = True,
                main_align = "center",
                cross_align = "center",
                children = [
                    render.Text("MLB STANDINGS", color = "#FFFFFF", font = "5x8"),
                    render.Text(message, color = "#94A3B8", font = "tom-thumb"),
                ],
            ),
        ),
    )

def _render_idle(message):
    return render.Root(
        child = render.Box(
            color = "#000000",
            child = render.Column(
                expanded = True,
                main_align = "center",
                cross_align = "center",
                children = [
                    render.Text("MLB STANDINGS", color = "#334155", font = "5x8"),
                    render.Text(message, color = "#475569", font = "tom-thumb"),
                ],
            ),
        ),
    )
