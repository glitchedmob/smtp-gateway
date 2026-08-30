# Build the provider adapter binary.
FROM golang:1.27 AS builder
ARG TARGETOS
ARG TARGETARCH

WORKDIR /workspace
COPY go.mod go.mod
COPY go.sum go.sum
RUN go mod download

COPY . .
RUN CGO_ENABLED=0 GOOS=${TARGETOS:-linux} GOARCH=${TARGETARCH} \
    go build -trimpath -o provider-adapter ./cmd/provider-adapter

FROM gcr.io/distroless/static:nonroot
WORKDIR /
COPY --from=builder /workspace/provider-adapter .
USER 65532:65532
EXPOSE 8081
ENTRYPOINT ["/provider-adapter"]
