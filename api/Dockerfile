FROM node:24-alpine
WORKDIR /app

# Primero los manifiestos: la capa de dependencias queda en caché
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

COPY . .

# Sin privilegios de root
USER node
EXPOSE 3000
CMD ["node", "src/server.js"]
