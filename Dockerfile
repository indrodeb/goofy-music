FROM node:20-bookworm AS build
RUN apt-get update && apt-get install -y unzip python3 make g++ && rm -rf /var/lib/apt/lists/*
WORKDIR /src
COPY GOOFY-MUSIC-backend.zip .
RUN unzip -q GOOFY-MUSIC-backend.zip && mv backend app
WORKDIR /src/app
RUN npm install --no-audit --no-fund && npm run build

FROM node:20-bookworm
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build /src/app/package*.json ./
RUN npm install --omit=dev --no-audit --no-fund
COPY --from=build /src/app/dist ./dist
COPY --from=build /src/app/migrations ./migrations
EXPOSE 4000
CMD ["node","dist/main.js"]
