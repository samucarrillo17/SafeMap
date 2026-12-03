# Etapa 1: Construcción (Build)
FROM node:24-alpine AS build
WORKDIR /app

# Copiar archivos de dependencias primero para aprovechar la caché de Docker
COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile

# Copiar el código fuente y compilar TypeScript
COPY . .
RUN yarn build

# Etapa 2: Producción (Runtime)
FROM node:24-alpine AS production
WORKDIR /app

ENV NODE_ENV=production

# Instalar solo dependencias de producción y limpiar caché de Yarn
COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile --production && yarn cache clean

# Copiar la carpeta compilada desde la etapa anterior con permisos para el usuario node
COPY --from=build --chown=node:node /app/dist ./dist

# Usar usuario no-root por seguridad (estándar en AWS ECS)
USER node

EXPOSE 3001

# Ajusta a "dist/main.js" si tu carpeta dist no crea subcarpeta src/
CMD ["node", "dist/src/main.js"]