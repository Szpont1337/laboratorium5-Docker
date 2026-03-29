# PAwChO - Laboratorium 5

Wieloetapowy obraz Docker:
- Stage 1 (builder): Alpine 3.21 - generuje `index.html`
- Stage 2 (runtime): Nginx Alpine - serwuje strone + HEALTHCHECK

## Tresc pliku Dockerfile

```dockerfile
# STAGE 1 - Builder
FROM alpine:3.21 AS builder

ARG VERSION=0.1.0

RUN mkdir -p /app && cat > /app/index.html <<EOF
<!DOCTYPE html>
<html lang="pl">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lab5 - Serwer info</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f4f4f4;
            color: #222;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            margin: 0;
        }
        .container {
            background: #fff;
            border: 1px solid #ddd;
            border-radius: 8px;
            padding: 2rem;
            max-width: 450px;
            width: 90%;
        }
        h1 {
            font-size: 1.3rem;
            color: #333;
            margin-bottom: 1.5rem;
            border-bottom: 2px solid #4a90d9;
            padding-bottom: 0.5rem;
        }
        table { width: 100%; border-collapse: collapse; }
        td { padding: 0.6rem 0.4rem; border-bottom: 1px solid #eee; }
        td:first-child { font-weight: bold; color: #555; width: 40%; }
        td:last-child { font-family: 'Courier New', monospace; color: #4a90d9; }
        .ver {
            background: #e8f0fe; color: #1a56db;
            padding: 0.2rem 0.6rem; border-radius: 4px; font-size: 0.9rem;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>Informacje o serwerze</h1>
        <table>
            <tr><td>Adres IP</td><td>__IP__</td></tr>
            <tr><td>Hostname</td><td>__HOSTNAME__</td></tr>
            <tr><td>Wersja</td><td><span class="ver">v\${VERSION}</span></td></tr>
        </table>
    </div>
</body>
</html>
EOF

RUN cat /app/index.html

# STAGE 2 - Serwer HTTP
FROM nginx:alpine

LABEL maintainer="szpont@student.pollub.pl"
LABEL description="Lab5 PAwChO - wieloetapowy build"

COPY --from=builder /app/index.html /usr/share/nginx/html/index.html
COPY docker-entrypoint.sh /docker-entrypoint.sh
RUN chmod +x /docker-entrypoint.sh

EXPOSE 80

HEALTHCHECK --interval=15s --timeout=5s --start-period=5s --retries=3 \
    CMD wget -qO- http://127.0.0.1/ || exit 1

ENTRYPOINT ["/docker-entrypoint.sh"]
CMD ["nginx", "-g", "daemon off;"]
```

## Budowanie obrazu
```bash
docker build --build-arg VERSION=1.0.0 -t lab5-kolega:v1.0.0 .
```

Wynik:
```
#9 [builder 1/3] FROM docker.io/library/alpine:3.21
#10 [builder 2/3] RUN mkdir -p /app && cat > /app/index.html <<EOF
#11 [builder 3/3] RUN cat /app/index.html
#7 [stage-1 1/4] FROM docker.io/library/nginx:alpine
#12 [stage-1 2/4] COPY --from=builder /app/index.html /usr/share/nginx/html/index.html
#13 [stage-1 3/4] COPY docker-entrypoint.sh /docker-entrypoint.sh
#14 [stage-1 4/4] RUN chmod +x /docker-entrypoint.sh
#13 naming to docker.io/library/lab5-kolega:v1.0.0 done
```

## Uruchomienie serwera
```bash
docker run -d -p 8082:80 --name lab5-kolega lab5-kolega:v1.0.0
```

## Potwierdzenie dzialania kontenera
```bash
docker ps --filter name=lab5-kolega
```
```
CONTAINER ID   IMAGE                COMMAND                  CREATED          STATUS                    PORTS                                     NAMES
182a459df24e   lab5-kolega:v1.0.0   "/docker-entrypoint.…"   21 seconds ago   Up 20 seconds (healthy)   0.0.0.0:8082->80/tcp, [::]:8082->80/tcp   lab5-kolega
```

## Weryfikacja aplikacji
```bash
curl http://localhost:8082
```
- IP serwera: `172.17.0.3`
- Hostname: `182a459df24e`
- Wersja: `v1.0.0`

## Zrzut ekranu
![Aplikacja](screenshot.png)
