FROM golang:1.24
ARG ASYNQ_REF=v0.26.0
COPY qcskew.go /usr/local/go/src/time/qcskew.go
RUN sed -i 's/^func Now() Time {/func nowReal() Time {/' /usr/local/go/src/time/time.go
WORKDIR /src
COPY main.go .
RUN go mod init qc/asynqskew && go get github.com/hibiken/asynq@${ASYNQ_REF} && go mod tidy && go build -o /usr/local/bin/qa .
