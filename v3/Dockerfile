#syntax=docker/dockerfile:1

# This Dockerfile uses the service folder as context.


# --
# Upstream images

FROM alpine:3.25 AS alpine_upstream
FROM node:26-slim AS node_upstream
FROM nginx:1.31-alpine AS nginx_upstream


# --
# Source stage

FROM alpine_upstream AS source

# Create app directory
WORKDIR /src

# Download v3 source code from GitHub, pinned to the last v3 commit
ARG V3_COMMIT='4eab937df4525b4e5eab986a8a978baad6eecbd6'
RUN wget -q -O app.tar.gz "https://github.com/matiboux/matiboux.me/archive/${V3_COMMIT}.tar.gz" && \
	tar -xzf app.tar.gz --strip-components=1 && \
	rm app.tar.gz

# Fix the locale picker and post links, which would repeat the base path
RUN sed -i 's#getUrlWithoutLocale(pathname)#getUrlWithoutLocale(pathname.replace(/^\\/v3/, ""))#' \
		./app/src/i18n/getLocaleUrlList.ts && \
	sed -i 's#_url(post\.url)#_url(post.url.replace(/^\\/v3/, ""))#' \
		./app/src/pages/posts.astro && \
	grep -q 'pathname\.replace' ./app/src/i18n/getLocaleUrlList.ts && \
	grep -q 'post\.url\.replace' ./app/src/pages/posts.astro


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
COPY --from=source --link /src/app/ ./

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
ARG V3_COMMIT='4eab937df4525b4e5eab986a8a978baad6eecbd6'
ENV GITHUB_SHA=${V3_COMMIT}
# : Astro
ARG ASTRO_SITE_URL=''
ENV ASTRO_SITE_URL=${ASTRO_SITE_URL}
ENV ASTRO_BASE_PATH='/v3'

# Build application in dist/ directory
RUN pnpm run build-only


# --
# Prod image

FROM nginx_upstream AS app_prod

# Set runtime environment
ENV APP_ENV=prod

# Copy nginx configuration
COPY --link ./nginx/default.conf.template /etc/nginx/templates/

# Copy app production built files
COPY --from=app_prod_build --link /app/dist/ /usr/share/nginx/html/v3/

# Set environment variables
ARG NGINX_HOST='localhost'
ENV NGINX_HOST=${NGINX_HOST}

# Set exposed port
ARG PORT='8080'
ENV NGINX_PORT=${PORT}
EXPOSE ${PORT}
