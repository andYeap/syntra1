# ── Stage 1: Build ────────────────────────────────────────────────────────────
FROM golang:1.23-alpine AS builder

WORKDIR /app

# Install dependencies dulu (manfaatkan layer cache Docker)
COPY go.mod go.sum ./
RUN go mod download

# Copy source lalu build binary
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o server ./main.go

# ── Stage 2: Runtime ──────────────────────────────────────────────────────────
FROM alpine:3.20

# Tambah ca-certificates untuk HTTPS (Google OAuth token validation)
RUN apk --no-cache add ca-certificates tzdata

WORKDIR /app

# Copy binary hasil build
COPY --from=builder /app/server .

# PORT bisa di-override oleh platform (Koyeb, Railway, Render, dll)
ENV PORT=8080

EXPOSE 8080

CMD ["./server"]
