#syntax=docker/dockerfile:1

# This Dockerfile uses the service folder as context.


# --
# Upstream images

FROM ruby:3.2-alpine AS ruby_upstream
FROM nginx:1.29-alpine AS nginx_upstream


# --
# Prod build image

FROM ruby_upstream AS app_prod_build

# Create app directory
WORKDIR /app

# Set runtime environment
ENV APP_ENV=prod

# Install dependencies
RUN apk add --no-cache \
		build-base \
		&& \
	# Install Jekyll
	gem install jekyll -v '~> 3.10.0' && \
	gem install kramdown-parser-gfm -v '~> 1.1.0' && \
	# Clean up
	gem cleanup && \
	apk del --no-cache \
		build-base \
		&& \
	apk cache clean && \
	rm -rf /var/cache/apk/*

# Download v2 source code from GitHub, pinned to the last v2 commit
ARG V2_COMMIT='1b18b187a027f998a7923f5d0f0e8aab7d4607cb'
RUN wget -q -O app.tar.gz "https://github.com/matiboux/matiboux.me/archive/${V2_COMMIT}.tar.gz" && \
	tar -xzf app.tar.gz --strip-components=1 && \
	rm app.tar.gz

# Build standalone, without a base prefix
RUN sed -i '/^baseurl:/d' _config.yml && \
	printf '\nbaseurl: ""\n' >> _config.yml

# Build application
RUN jekyll build


# --
# Prod image

FROM nginx_upstream AS app_prod

# Set runtime environment
ENV APP_ENV=prod

# Copy nginx configuration
COPY --link ./nginx/default.conf.template /etc/nginx/templates/

# Copy app production built files
COPY --from=app_prod_build --link /app/_site/ /usr/share/nginx/html/

# Set environment variables
ARG NGINX_HOST='localhost'
ENV NGINX_HOST=${NGINX_HOST}

# Set exposed port
ARG PORT='8080'
ENV NGINX_PORT=${PORT}
EXPOSE ${PORT}
