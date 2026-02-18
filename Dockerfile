FROM nginx:1.27-alpine

# Replace the default server config with a small static-site config.
COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY index.html /usr/share/nginx/html/index.html

EXPOSE 80

