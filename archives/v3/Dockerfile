#syntax=docker/dockerfile:1

# This Dockerfile uses the service folder as context.
# It requires a 'source' build context, with the files of the v3 tag.


# --
# Upstream images

FROM node:26-slim AS node_upstream
FROM nginx:1.31-alpine AS nginx_upstream


# --
# Prod build image

FROM node_upstream AS app_prod_build

# Create app directory
WORKDIR /app

# Set home directory for cache
ENV HOME=/tmp

# Install pnpm
RUN --mount=type=cache,id=npm,target=/root/.npm \
	npm install -g pnpm@12

# Copy source code
COPY --from=source --link /app/ ./

# Install dependencies
RUN --mount=type=cache,id=pnpm,target=/pnpm/store \
	pnpm install --frozen-lockfile

# Set runtime environment
ENV APP_ENV=prod
ENV NODE_ENV=production

# Set app environment variables
# : Deployment
ARG GITHUB_REPOSITORY_URL=''
ENV GITHUB_REPOSITORY_URL=${GITHUB_REPOSITORY_URL}
ARG SOURCE_COMMIT=''
ENV GITHUB_SHA=${SOURCE_COMMIT}
ENV VERSION_TAG='v3'

# Build standalone application, without a base prefix, in dist/ directory
RUN pnpm run build-only


# --
# Prod image

FROM nginx_upstream AS app_prod

# Set runtime environment
ENV APP_ENV=prod

# Copy nginx configuration
COPY --link ./nginx/default.conf.template /etc/nginx/templates/

# Copy app production built files
COPY --from=app_prod_build --link /app/dist/ /usr/share/nginx/html/

# Set environment variables
ARG NGINX_HOST='localhost'
ENV NGINX_HOST=${NGINX_HOST}

# Set exposed port
ARG PORT='8080'
ENV NGINX_PORT=${PORT}
EXPOSE ${PORT}
