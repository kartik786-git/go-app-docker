FROM golang:1.26.2

WORKDIR /app

COPY go.mod ./


COPY . .

RUN go mod tidy
RUN go mod download

RUN CGO_ENABLED=0 GOOS=linux go build -o /docker-gs-ping ./main.go

CMD ["/docker-gs-ping"]