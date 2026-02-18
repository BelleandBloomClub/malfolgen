# Malfolgen-Spiel im Docker-Container

Das Spiel wird als statische Website mit Nginx ausgeliefert und ist damit auf iPad, Handy und Desktop ueber eine URL nutzbar.

## Sicherheits-Setup

- Ausgeliefert werden nur Dateien aus `public/` (nicht das gesamte Repo).
- Nginx blockt sensible Pfade/Dateitypen wie `/.git`, `/.env`, `backups`, `logs`, `*.log`, `*.bak`, `*.sql`.
- Der Web-Container laeuft `read_only` mit `no-new-privileges`.

Wenn ihr lokal per Volume mounten wollt, dann nur:

```bash
- ./public:/usr/share/nginx/html:ro
```

## Lokal starten

```bash
docker compose up --build -d
```

Danach im Browser:

- `http://localhost:18082`
- Healthcheck: `http://localhost:18082/healthz`

Falls der Port belegt ist:

```bash
HOST_PORT=8081 docker compose up --build -d
```

Stoppen:

```bash
docker compose down
```

## Image bauen und pushen

```bash
docker build -t <registry>/<namespace>/malfolgen-game:1.0.0 .
docker push <registry>/<namespace>/malfolgen-game:1.0.0
```

## Server Deploy ohne Domain (nur Port)

Auf dem Server:

```bash
mkdir -p /opt/malfolgen
cd /opt/malfolgen
```

`docker-compose.server.yml` vom Repo in diesen Ordner kopieren und `.env` anlegen:

```bash
cat > .env <<'EOF'
IMAGE=<registry>/<namespace>/malfolgen-game:1.0.0
HOST_PORT=18082
EOF
```

Start:

```bash
docker compose --env-file .env -f docker-compose.server.yml up -d
```

Update auf neue Version:

```bash
docker compose --env-file .env -f docker-compose.server.yml pull
docker compose --env-file .env -f docker-compose.server.yml up -d
```

## Server Deploy mit HTTPS + Domain (Caddy)

Voraussetzungen:

- DNS `A`/`AAAA` zeigt auf den Server
- Ports `80` und `443` sind offen
- Keine andere App bindet auf `80`/`443`

Auf dem Server:

```bash
mkdir -p /opt/malfolgen/caddy
cd /opt/malfolgen
```

`docker-compose.https.yml` und `caddy/Caddyfile` vom Repo in diesen Ordner kopieren und `.env` anlegen:

```bash
cat > .env <<'EOF'
IMAGE=<registry>/<namespace>/malfolgen-game:1.0.0
DOMAIN=spiel.example.de
ACME_EMAIL=you@example.de
EOF
```

Start:

```bash
docker compose --env-file .env -f docker-compose.https.yml up -d
```

Check:

```bash
docker compose -f docker-compose.https.yml ps
curl -I https://spiel.example.de
```
