FROM node:22-alpine

WORKDIR /app

COPY package*.json ./

RUN npm ci --omit=dev

COPY index.js config.js ./

EXPOSE 8080

USER node

CMD ["node", "index.js"]