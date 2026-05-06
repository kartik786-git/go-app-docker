# go-app-docker

This repository contains a tiny Go web application packaged with Docker and a Docker Compose setup so new contributors can build, run, and extend it quickly.

## What this project is

- Minimal Go HTTP app (single-file) that demonstrates building a Go binary and running it in a container.
- Dockerfile to build the app image.
- `docker-compose.yml` to build and run the service conveniently.

## Prerequisites

Make sure you have the following installed on your machine:

- Go (1.20+ recommended) — for local development and builds.
- Docker Engine and Docker Compose — to build and run containers.

## Files and purpose

- `main.go`: the Go application source. Entrypoint for the app — contains the HTTP server and handlers.
- `go.mod`: Go module file. Declares the module path and dependencies.
- `Dockerfile`: builds a small container image containing the compiled Go binary.
- `docker-compose.yml`: orchestrates building the image and running the container locally; maps ports and sets any required service options.

Each file's role in more detail:

- `main.go`
  - Implements the HTTP server used by this demo app.
  - For a new contributor, open this file to see how endpoints, routing, and handlers are implemented.

- `go.mod`
  - Ensures reproducible builds and records module path and versions.
  - Use `go mod tidy` after adding imports to keep it clean.

- `Dockerfile`
  - Multi-stage build to produce a small final image: first stage builds the Go binary, second stage creates a minimal runtime image with the binary.
  - Typical steps: `FROM golang:1.20 AS builder` -> compile -> `FROM alpine` (or `scratch`) for final image.

- `docker-compose.yml`
  - Simplifies local development by building the image and starting the container with a single command.
  - Maps host ports to container ports and can define volumes, env vars, and other services if needed.

## Build and run

Recommended: use Docker Compose (builds image and runs service):

```bash
docker compose up --build
```

This command will:

- Build the Docker image defined in `Dockerfile`.
- Start the container and stream logs to your terminal.

To run the Go app locally without Docker (useful for fast iteration):

```bash
go run main.go
```

To build a local binary for testing:

```bash
go build -o bin/app ./
./bin/app
```

## Common issues & troubleshooting

- Docker Compose exits with code 1 during `docker compose up --build`:
  - Ensure Docker Desktop (or the Docker service) is running.
  - Check the container logs: `docker compose logs` or `docker compose up` output.
  - If the Go build fails, run `go build` locally to see the compiler errors.
  - Port conflicts: make sure the host port mapped in `docker-compose.yml` is not already in use.

- Build errors in Go:
  - Run `go mod tidy` to ensure dependencies are fetched and `go build` to see compiler messages.

- Permission or filesystem issues on Windows:
  - Use a terminal with appropriate permissions, or run Docker Desktop with elevated privileges when required.

## Developing and contributing

- Modify `main.go` to add endpoints or change behavior.
- After changes, iterate quickly with `go run main.go`.
- When you need to test the containerized behavior, use `docker compose up --build`.

Recommended workflow:

1. `git checkout -b feat/your-feature`
2. Make changes and run locally: `go run main.go`
3. Run tests (if added) and `go vet` / `golangci-lint` if you add linters.
4. Update `go.mod` and run `go mod tidy`.
5. Build container and smoke test: `docker compose up --build`.

## Next steps and ideas

- Add a README section describing the API endpoints and sample curl commands.
- Add automated tests and a CI workflow that builds the Docker image.
- Add environment variable configuration for ports and other runtime settings.

## License

This repository does not include a license file. Add a `LICENSE` file if you want to define usage terms.

---

If you want, I can:

- add example `curl` commands and sample responses,
- add healthcheck endpoint and description,
- or update `Dockerfile` to use `scratch` for the smallest image.

Feel free to tell me which of the above you'd like next.

## API Endpoints

This project exposes a small HTTP API for managing a list of books. The base app listens on port `8080` inside the container and is mapped to host port `8080` by `docker-compose.yml`.

- **Health check**
  - Path: `/health`
  - Method: `GET`
  - Description: Simple liveness check used by Docker Compose to ensure the app is running.
  - Example:

```bash
curl -i http://localhost:8080/health
# Expected response:
# HTTP/1.1 200 OK
# ok
```

- **List books**
  - Path: `/api/books`
  - Method: `GET`
  - Description: Returns all books stored in the MySQL database as JSON.
  - Response shape: array of `Book` objects

```json
[
  {"id":1,"title":"The Go Programming Language","author":"Alan A. A. Donovan"},
  {"id":2,"title":"Learning Go","author":"Jon Bodner"}
]
```

  - Example:

```bash
curl -s http://localhost:8080/api/books | jq
```

- **Create book**
  - Path: `/api/books`
  - Method: `POST`
  - Description: Creates a new book record. Expects JSON body with `title` and `author` fields. Returns the created book with assigned `id`.
  - Request example:

```bash
curl -X POST http://localhost:8080/api/books \
  -H "Content-Type: application/json" \
  -d '{"title":"My Book","author":"Me"}'
```

  - Response example:

```json
{"id":3,"title":"My Book","author":"Me"}
```

## Environment variables (`.env`)

The app reads its database credentials from environment variables. You can provide them with an `.env` file at the project root (the `docker-compose.yml` references `.env`). Example `.env` contents:

```env
DB_ROOT_PASSWORD=secretrootpassword
DB_NAME=booksdb
DB_USER=booksuser
DB_PASSWORD=bookspassword
```

- `DB_ROOT_PASSWORD`: MySQL root password (used by the `database` service).
- `DB_NAME`: database name the app will connect to (the compose file creates this database at startup).
- `DB_USER` / `DB_PASSWORD`: application database user and password.

The application uses `DB_HOST` (defaults to `database` inside the Compose network) to find the MySQL service. `docker-compose.yml` already sets `DB_HOST: database` for the `app` service.

## Ports and services (quick reference)

- `8080` — the Go app HTTP server (host mapped to container 8080 via Compose).
- `3356` — MySQL host port (mapped from container `3306` to avoid colliding with a local MySQL instance).
- `9000` — phpMyAdmin UI (mapped to container port 80): http://localhost:9000

