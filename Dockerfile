FROM golang:1.27@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a as gobuilder
WORKDIR /app
COPY ./server .
RUN CGO_ENABLED=0 GOOS=linux go build -a -installsuffix cgo -o ./aws-secrets-manager-ui .;

FROM alpine:latest@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e
RUN apk --no-cache add ca-certificates
# Run as non-root user (numeric UID so Kubernetes can verify runAsNonRoot)
RUN addgroup -g 1000 -S app && adduser -u 1000 -S -G app -H -h /app app
WORKDIR /app
COPY --from=gobuilder --chown=1000:1000 /app/aws-secrets-manager-ui .
USER 1000:1000
EXPOSE 30301
ENV HOST 0.0.0.0
CMD ["./aws-secrets-manager-ui"]
