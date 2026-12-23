# Production image for the Eventora API (Dart Shelf).
#
# Runs as a Vercel Container Function (or any OCI host). The server listens
# on 0.0.0.0 and reads PORT from the environment.
FROM dart:stable AS build

# Resolve app dependencies.
WORKDIR /app
COPY pubspec.* ./
RUN dart pub get

# Copy app source code (except anything in .dockerignore) and AOT compile app.
COPY . .
RUN dart build cli --target bin/server.dart -o output

# Build minimal serving image from AOT-compiled `/server`
# and the pre-built AOT-runtime in the `/runtime/` directory of the base image.
FROM scratch
COPY --from=build /runtime/ /
COPY --from=build /app/output/bundle/ /app/

# Vercel Container Functions route HTTP traffic to port 80 by default and
# can override it with the PORT environment variable.
ENV PORT=80
EXPOSE 80

# Start server.
CMD ["/app/bin/server"]
