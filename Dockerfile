FROM denoland/deno:ubuntu-2.5.6 AS builder

EXPOSE 8000
WORKDIR /app

RUN apt-get update && apt-get install -y make zip

ADD ["deno.json","deno.lock", "."]

RUN deno install

# These steps will be re-run upon each file change in your working directory:
ADD [".", "/app"]

# Build fresh
RUN deno task build

RUN chown -R deno:deno /app /deno-dir

# Prefer not to run as root.
USER deno

# Compile the main app so that it doesn't need to be compiled each startup/entry.
RUN deno cache --reload main.ts

#####
# Create actual image for production
FROM denoland/deno:distroless AS production

WORKDIR /app
EXPOSE 8000


COPY --from=builder /deno-dir /deno-dir
COPY --from=builder /app /app

CMD ["run", "--allow-all", "main.ts"]
