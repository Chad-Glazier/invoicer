#
# Build Client
#
FROM node:26 AS frontend

WORKDIR /app/web/frontend

COPY web/frontend/package*.json ./
RUN npm install

COPY web/frontend/ ./
RUN npm run build


#
# Build Server
#
FROM golang:1.26 AS backend

WORKDIR /app

COPY go.mod go.sum ./
RUN go mod download

COPY . .

# copy React build into Go static folder
COPY --from=frontend /app/web/frontend/dist ./web/dist

RUN CGO_ENABLED=0 GOOS=linux go build -o server ./cmd/server


#
# Runtime Image
#
FROM debian:bookworm-slim

WORKDIR /app

# only binary + static assets
COPY --from=backend /app/server .
COPY --from=backend /app/web/dist ./web/dist

# create data dirs
RUN mkdir -p /data/uploads

EXPOSE 8080

VOLUME ["/data"]

CMD ["./server"]
