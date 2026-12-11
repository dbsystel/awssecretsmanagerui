FROM golang:1.27@sha256:69a66737734b5ce5a8fd0d5f4a6f2cfa052d4c5771d9617947b0603680551deb as gobuilder
WORKDIR /app
COPY ./server .
RUN CGO_ENABLED=0 GOOS=linux go build -a -installsuffix cgo -o ./aws-secrets-manager-ui .;

FROM alpine:latest@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc
RUN apk --no-cache add ca-certificates
# Run as non-root user (numeric UID so Kubernetes can verify runAsNonRoot)
RUN addgroup -g 1000 -S app && adduser -u 1000 -S -G app -H -h /app app
WORKDIR /app
COPY --from=gobuilder --chown=1000:1000 /app/aws-secrets-manager-ui .
USER 1000:1000
EXPOSE 30301
ENV HOST 0.0.0.0
CMD ["./aws-secrets-manager-ui"]
