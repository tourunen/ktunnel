FROM golang:1.25-alpine as builder

ARG GOARCH=amd64

RUN apk update && \
    apk add upx

WORKDIR /build
COPY go.mod /build
COPY go.sum /build
RUN go mod download

COPY . /build
RUN CGO_ENABLED=0 GOOS=linux GOARCH=${GOARCH} go build -ldflags="-s -w" -o="ktunnel" && \
    upx ktunnel

FROM scratch
WORKDIR /ktunnel
COPY --from=builder /build/ktunnel ./
EXPOSE 28688
CMD ["./ktunnel", "server"]
