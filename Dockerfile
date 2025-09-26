# Build stage
FROM node:20-slim AS build
WORKDIR /app

# Update package lists and upgrade packages to reduce vulnerabilities
# Update package lists and install build tools for native dependencies
RUN apt-get update && apt-get upgrade -y && apt-get install -y python3 make g++ && apt-get clean && rm -rf /var/lib/apt/lists/*

COPY frontend/package*.json ./
RUN npm install || (echo '==== NPM DEBUG LOG ====' && cat /root/.npm/_logs/*-debug.log && exit 1)

# Copy the rest of the source code
COPY frontend/. .

# Build the app (adjust if your build command is different)
RUN npm run build

# Production stage with Nginx
FROM nginx:1.27.0-alpine

# Copy built files to Nginx html directory
COPY --from=build /app/dist /usr/share/nginx/html

# Copy custom Nginx config if you have one
COPY frontend/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]