# Imagen de desarrollo de la PWA para el docker-compose local (007).
# No se despliega: producción usa el build de Vercel (006, vercel.json).
FROM node:22-alpine

WORKDIR /srv
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .

EXPOSE 5173
CMD ["npm", "run", "dev", "--", "--host", "0.0.0.0", "--port", "5173"]
