# Etapa 1: Build
FROM node:23-slim AS builder

# Activa corepack y pnpm
RUN corepack enable && corepack prepare pnpm@latest --activate

WORKDIR /app

# Copia archivos necesarios para instalar dependencias
COPY package.json pnpm-lock.yaml* .npmrc* ./

# Instala dependencias de desarrollo
RUN pnpm install --frozen-lockfile

# Copia el resto de los archivos del proyecto
COPY . .

# Compila la aplicación
RUN pnpm build

# Etapa 2: Producción
FROM node:23-slim AS production

# Activa corepack y pnpm
RUN corepack enable && corepack prepare pnpm@latest --activate

WORKDIR /app

# Copia solo los archivos necesarios desde la etapa de build
COPY --from=builder /app/package.json /app/pnpm-lock.yaml ./
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public
COPY --from=builder /app/next.config.ts ./
COPY --from=builder /app/node_modules ./node_modules

# Solo instala dependencias de producción
RUN pnpm install --prod --frozen-lockfile

# Establece entorno de producción
ENV NODE_ENV=production
ENV PORT=5181

EXPOSE 5181

CMD ["pnpm", "start"]