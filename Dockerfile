FROM nginx:1.27-alpine

# Replace the default server config with a small static-site config.
COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY public/ /usr/share/nginx/html/

EXPOSE 80
