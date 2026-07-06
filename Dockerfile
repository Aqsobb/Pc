# ==========================================
# Tahap 1: Builder (Pabrik)
# ==========================================
FROM golang:alpine AS builder

# Install tool untuk kompilasi (Render butuh ini untuk mengeksekusi Makefile)
RUN apk add --no-cache make git

WORKDIR /app

# Nah, ini kuncinya: Langsung copy SEMUA file dari repo lu ke dalam container
COPY . .

# Paksa toolchain lokal agar tidak ada error versi saat build
ENV GOTOOLCHAIN=local

# Jalankan kompilasi dari source code lu sendiri
RUN make deps && make build

# ==========================================
# Tahap 2: Production (Toko - Super Ringan)
# ==========================================
FROM alpine:latest

# Cukup sertifikat SSL agar API OpenAI/Claude/Telegram lu nggak diblokir
RUN apk add --no-cache ca-certificates

WORKDIR /app

# Ambil binary hasil build dari Tahap 1
COPY --from=builder /app/picoclaw .

# Siapkan folder wajib untuk Secret File Render
RUN mkdir -p /root/.picoclaw

# Eksekusi bot lu
CMD ["./picoclaw", "gateway"]
