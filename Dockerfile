FROM golang:1.27@sha256:6c84d962396dfb090cedb41e7ec9e9f979888641bb159a317a2bcb11c4f99bd5 as gobuilder
WORKDIR /app
COPY ./server .
RUN CGO_ENABLED=0 GOOS=linux go build -a -installsuffix cgo -o ./aws-secrets-manager-ui .;

FROM alpine:latest@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf
RUN apk --no-cache add ca-certificates
# Run as non-root user (numeric UID so Kubernetes can verify runAsNonRoot)
RUN addgroup -g 1000 -S app && adduser -u 1000 -S -G app -H -h /app app
WORKDIR /app
COPY --from=gobuilder --chown=1000:1000 /app/aws-secrets-manager-ui .
USER 1000:1000
EXPOSE 30301
ENV HOST 0.0.0.0
CMD ["./aws-secrets-manager-ui"]
