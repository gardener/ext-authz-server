# SPDX-FileCopyrightText: Contributors to the Gardener project
#
# SPDX-License-Identifier: Apache-2.0

############# builder
FROM --platform=$BUILDPLATFORM golang:1.27.5@sha256:37686fa81fa4501a1e0256f921bdf0a0bb0a6792a177a3f48800dad698666a3c AS builder

WORKDIR /build

# Copy go mod and sum files
COPY go.mod go.sum ./
# Download all dependencies. Dependencies will be cached if the go.mod and go.sum files are not changed
RUN go mod download

COPY . .
ARG TARGETARCH
RUN make release ARCH=$TARGETARCH

############# ext-authz-server
FROM gcr.io/distroless/static-debian13:nonroot@sha256:8ce6dd87e9823c5b48dcfb2c8604714ccb351ce59607327bcc4957448da279b5 AS ext-authz-server

COPY --from=builder /build/ext-authz-server /ext-authz-server
ENTRYPOINT ["/ext-authz-server"]
