# Use the small official Nginx image as the base image.
FROM nginx:alpine

# Copy the static website into Nginx's default web root.
COPY site/ /usr/share/nginx/html/

# Nginx listens on port 80 inside the container.
EXPOSE 80
