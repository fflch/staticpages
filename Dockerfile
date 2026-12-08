FROM nginx:1.27-alpine

# Remove a página padrão do nginx
RUN rm -rf /usr/share/nginx/html/*

COPY .docker/nginx.conf /etc/nginx/conf.d/default.conf

# Copia todas as subpastas de conteúdo estático (ver .dockerignore)
COPY . /usr/share/nginx/html/
RUN rm -rf /usr/share/nginx/html/.docker

EXPOSE 80
