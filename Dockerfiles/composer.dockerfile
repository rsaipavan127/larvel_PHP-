FROM composer:latest
 

WORKDIR /var/www/html
 
#unsure if this is needed

 
ENTRYPOINT [ "composer", "--ignore-platform-reqs" ]